{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _605, thread float4& gl_FragCoord)\n{\n    float2 _7063;\n    if (_605.fa_retro_b.z > 0.5)\n    {\n        _7063 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7063 = uv;\n    }\n    return _7063;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1669 = _605.fa_cl_info.x < 0.0;\n    bool _1676;\n    if (!_1669)\n    {\n        _1676 = _605.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1676 = _1669;\n    }\n    bool _1684;\n    if (!_1676)\n    {\n        _1684 = _605.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1684 = _1676;\n    }\n    bool _1691;\n    if (!_1684)\n    {\n        _1691 = _605.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1691 = _1684;\n    }\n    bool _1698;\n    if (!_1691)\n    {\n        _1698 = _605.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1698 = _1691;\n    }\n    if (_1698)\n    {\n        return float4(0.0);\n    }\n    float4 _1708 = float4(world_pos, 1.0);\n    float _1714 = dot(_605.fa_cl_vpw, _1708);\n    if (!(_1714 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1736 = float2(dot(_605.fa_cl_vpx, _1708), dot(_605.fa_cl_vpy, _1708)) / float2(_1714);\n    int _1740 = int(_605.fa_cl_grid.x);\n    int _1744 = int(_605.fa_cl_grid.y);\n    int param = (int(_605.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_605.fa_cl_fwd.xyz, world_pos) + _605.fa_cl_fwd.w, _605.fa_cl_grid.w) / _605.fa_cl_grid.w) * _605.fa_cl_grid.z)), 0, int(_605.fa_cl_info.y) - 1) * _1744) + clamp(int(floor(((_1736.y * 0.5) + 0.5) * _605.fa_cl_grid.y)), 0, _1744 - 1)) * _1740)) + clamp(int(floor(((_1736.x * 0.5) + 0.5) * _605.fa_cl_grid.x)), 0, _1740 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1820 = fa_cluster_texel(param, _605, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1820.x), int(_1820.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6158 = dot(_605.fa_ct_fwd.xyz, world_pos) + _605.fa_ct_fwd.w;\n    float _6161 = fwidth(_6158);\n    bool _6164 = _605.fa_ct_b.y > 0.5;\n    bool _6171;\n    if (!_6164)\n    {\n        _6171 = _605.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6171 = _6164;\n    }\n    if (_6171)\n    {\n        fa_rt_slope = fast::min(1.5 * _6161, 0.100000001490116119384765625 * _6158);\n    }\n    fa_cl_ndir = int(_605.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6186 = fa_cluster_lookup(param, _605, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6186.x;\n    fa_cl_local = _6186.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _6640;\n    if (info.x < 0.0)\n    {\n        _6640 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6640 = info.x;\n    }\n    int _6651 = int(_6640);\n    int param = _6651 + (level0 >> 1);\n    float4 _6658 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _6663;\n    if ((level0 & 1) == 0)\n    {\n        _6663 = _6658.xy;\n    }\n    else\n    {\n        _6663 = _6658.zw;\n    }\n    float2 _6681 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _6684 = fract(uv);\n    float2 _6698 = fast::min(floor((_6684 * _6681) * float2(0.0078125)), ceil(_6681 * float2(0.0078125)) - float2(1.0));\n    int _6714 = (int(_6663.x) + (int(_6698.y) * int(_6663.y))) + int(_6698.x);\n    int param_1 = (_6651 + 8) + (_6714 >> 2);\n    float4 _6722 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _6725 = _6714 & 3;\n    float _6729;\n    if (_6725 == 0)\n    {\n        _6729 = _6722.x;\n    }\n    else\n    {\n        float _6737;\n        if (_6725 == 1)\n        {\n            _6737 = _6722.y;\n        }\n        else\n        {\n            float _6745;\n            if (_6725 == 2)\n            {\n                _6745 = _6722.z;\n            }\n            else\n            {\n                _6745 = _6722.w;\n            }\n            _6737 = _6745;\n        }\n        _6729 = _6737;\n    }\n    float _6759 = fast::max(_6729 - 1.0, 0.0);\n    float _6764 = floor(_6759 * 0.000244140625);\n    float _6769 = _6759 - (_6764 * 4096.0);\n    float _6773 = floor(_6769 * 0.015625);\n    float2 _6789 = fast::max(floor(info.yz * exp2(-_6764)), float2(1.0));\n    return float4((((float2(_6769 - (_6773 * 64.0), _6773) * 136.0) + float2(4.0)) + fast::clamp((_6684 * _6789) - (fast::min(floor(_6698 * exp2(float(level0) - _6764)), ceil(_6789 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _6789 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _6842 = dx * info.yz;\n    float2 _6847 = dy * info.yz;\n    float _6851 = dot(_6842, _6842);\n    float _6855 = dot(_6847, _6847);\n    float _6876 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6885 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_6851, _6855), fast::max(_6851, _6855) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _6876);\n    float _6888 = floor(_6885);\n    weight = _6885 - _6888;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6888);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_6888 + 1.0, _6876));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _6915 = dx * tap.zw;\n    float2 _6920 = dy * tap.zw;\n    float _6928 = fast::max(length(_6915), length(_6920)) * side;\n    float _6932;\n    if (_6928 > 4.0)\n    {\n        _6932 = 4.0 / _6928;\n    }\n    else\n    {\n        _6932 = 1.0;\n    }\n    return float4(_6915 * _6932, _6920 * _6932);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _6974 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _6980 = fast::min(_6974, float2(128.0) - _6974);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_6980.x, _6980.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _7047 = fa_linear_to_srgb(param);\n        c = _7047;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _7055 = fa_srgb_to_linear(param_1);\n            c = _7055;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _513;\n    if (bool(i.front_facing))\n    {\n        _513 = i.world_normal;\n    }\n    else\n    {\n        _513 = -i.world_normal;\n    }\n    float3 _537 = fast::normalize(i.world_tangent.xyz - (_513 * dot(_513, i.world_tangent.xyz)));\n    float3 _564 = fast::normalize(((_537 * m.x) + ((cross(_513, _537) * i.world_tangent.w) * m.y)) + (_513 * m.z));\n    float3 _567;\n    if (bool(i.front_facing))\n    {\n        _567 = _564;\n    }\n    else\n    {\n        _567 = -_564;\n    }\n    return _567;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _7191 = dfdx(i.uv);\n    float2 _7195 = dfdy(i.uv);\n    float4 base_t;\n    if (_605.fa_vt[0].z > 0.5)\n    {\n        float4 param = _605.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _7191;\n        float2 param_3 = _7195;\n        float param_4 = _605.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _7191;\n        float2 param_9 = _7195;\n        float4 param_10 = param_5;\n        float param_11 = _605.fa_vt[0].w;\n        float4 _7235 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _7191;\n        float2 param_13 = _7195;\n        float4 param_14 = param_6;\n        float param_15 = _605.fa_vt[0].w;\n        float4 _7246 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_7235.xy, _7235.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_7246.xy, _7246.zw)), float4(param_7));\n        if (_605.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _605.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_605.fa_env_horizon.w));\n    }\n    float param_19 = _605.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7305 = fa_tex_fix(param_21, param_22);\n    float4 _11783 = base_t;\n    _11783.x = _7305.x;\n    _11783.y = _7305.y;\n    _11783.z = _7305.z;\n    base_t = _11783;\n    float4 _7319 = (_11783 * _605.fa_base_color) * i.vertex_color;\n    float3 _11506 = i.world_normal;\n    float2 _11529 = float2(0.0);\n    if (_605.fa_maps.z > 0.5)\n    {\n        float2 _7339 = dfdx(i.uv);\n        float2 _7343 = dfdy(i.uv);\n        float4 normal_t;\n        if (_605.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _605.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7339;\n            float2 param_26 = _7343;\n            float param_27 = _605.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _7339;\n            float2 param_32 = _7343;\n            float4 param_33 = param_28;\n            float param_34 = _605.fa_vt[1].w;\n            float4 _7382 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7339;\n            float2 param_36 = _7343;\n            float4 param_37 = param_29;\n            float param_38 = _605.fa_vt[1].w;\n            float4 _7393 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_7382.xy, _7382.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_7393.xy, _7393.zw)), float4(param_30));\n            if (_605.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _605.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_605.fa_env_horizon.w));\n        }\n        float param_42 = _605.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7452 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7452 * 2.0) - float3(1.0);\n        bool _7459 = _605.fa_layers_f.w > 0.5;\n        bool _7466;\n        if (_7459)\n        {\n            _7466 = _605.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _7466 = _7459;\n        }\n        if (_7466)\n        {\n            _11529 = m.xy;\n        }\n        else\n        {\n            float3 _7475 = m;\n            float2 _7477 = _7475.xy * _605.fa_maps.x;\n            float3 _11792 = _7475;\n            _11792.x = _7477.x;\n            _11792.y = _7477.y;\n            m = _11792;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _11792;\n            _11506 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7491 = dfdx(i.uv);\n    float2 _7495 = dfdy(i.uv);\n    float4 mrt;\n    if (_605.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _605.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7491;\n        float2 param_51 = _7495;\n        float param_52 = _605.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _7491;\n        float2 param_57 = _7495;\n        float4 param_58 = param_53;\n        float param_59 = _605.fa_vt[2].w;\n        float4 _7534 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7491;\n        float2 param_61 = _7495;\n        float4 param_62 = param_54;\n        float param_63 = _605.fa_vt[2].w;\n        float4 _7545 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_7534.xy, _7534.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_7545.xy, _7545.zw)), float4(param_55));\n        if (_605.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _605.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_605.fa_env_horizon.w));\n    }\n    float param_67 = _605.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7603 = fa_tex_fix(param_69, param_70);\n    float4 _11796 = mrt;\n    _11796.x = _7603.x;\n    _11796.y = _7603.y;\n    _11796.z = _7603.z;\n    mrt = _11796;\n    float2 _7627 = dfdx(i.uv);\n    float2 _7631 = dfdy(i.uv);\n    float4 occ_t;\n    if (_605.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _605.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7627;\n        float2 param_74 = _7631;\n        float param_75 = _605.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _7627;\n        float2 param_80 = _7631;\n        float4 param_81 = param_76;\n        float param_82 = _605.fa_vt[3].w;\n        float4 _7670 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7627;\n        float2 param_84 = _7631;\n        float4 param_85 = param_77;\n        float param_86 = _605.fa_vt[3].w;\n        float4 _7681 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_7670.xy, _7670.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_7681.xy, _7681.zw)), float4(param_78));\n        if (_605.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _605.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_605.fa_env_horizon.w));\n    }\n    float param_90 = _605.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7740 = fa_tex_fix(param_92, param_93);\n    float2 _7752 = dfdx(i.uv);\n    float2 _7756 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_605.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _605.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7752;\n        float2 param_97 = _7756;\n        float param_98 = _605.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _7752;\n        float2 param_103 = _7756;\n        float4 param_104 = param_99;\n        float param_105 = _605.fa_vt[4].w;\n        float4 _7795 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7752;\n        float2 param_107 = _7756;\n        float4 param_108 = param_100;\n        float param_109 = _605.fa_vt[4].w;\n        float4 _7806 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_7795.xy, _7795.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_7806.xy, _7806.zw)), float4(param_101));\n        if (_605.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _605.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_605.fa_env_horizon.w));\n    }\n    if (_605.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _605.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7876 = fa_tex_fix(param_115, param_116);\n    float _11511 = _605.fa_layers_a.x;\n    float _11512 = _605.fa_layers_a.y;\n    float _11515 = _605.fa_layers_a.z;\n    float _11514 = _605.fa_layers_b.w;\n    float _11517 = _605.fa_layers_c.x;\n    if (_605.fa_layers_c.z > 0.5)\n    {\n        if (mod(_605.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11511 *= _7740.y;\n            _11512 *= _7740.z;\n            _11514 *= occ_t.w;\n        }\n        if (_605.fa_layers_c.z > 1.5)\n        {\n            _11515 *= mrt.x;\n            _11517 *= mrt.w;\n        }\n    }\n    return Surface{ _7319.xyz, _7319.w, _11506, fast::clamp(_605.fa_pbr.x * _7603.z, 0.0, 1.0), fast::clamp(_605.fa_pbr.y * _7603.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_605.fa_maps.y * (_7740.x - 1.0)), _605.fa_emissive.xyz + (_605.fa_model_emissive.xyz * _7876), _11511, _11512, _605.fa_layers_b.xyz, _11514, _11515, _605.fa_layers_a.w, _11517, _605.fa_layers_c.y, _605.fa_layers_d.xyz, _605.fa_tr_a.x, _605.fa_tr_a.y, _605.fa_tr_b.xyz, _605.fa_tr_a.z, _605.fa_layers_e.x, _605.fa_layers_e.y, _605.fa_layers_e.z, _605.fa_layers_f.xyz, _605.fa_layers_e.w, _11529 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, constant fa_mesh_fs_params& _605, texture2d<float> shadeTex, sampler shadeTex_smp, texture2d<float> matcapTex, sampler matcapTex_smp, texture2d<float> rimTex, sampler rimTex_smp)\n{\n    float3 _6385 = fast::normalize(s.normal);\n    float3 _6398 = fast::normalize(float3(i.view_dir.z, 0.0, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = shadeTex.sample(shadeTex_smp, i.uv, bias(_605.fa_env_horizon.w)).xyz;\n    toonMatcap = matcapTex.sample(matcapTex_smp, ((float2(dot(_6398, _6385), -dot(cross(i.view_dir, _6398), _6385)) * 0.49500000476837158203125) + float2(0.5)), bias(_605.fa_env_horizon.w)).xyz;\n    toonRim = rimTex.sample(rimTex_smp, i.uv, bias(_605.fa_env_horizon.w)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _9967 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _9972;\n    if ((level0 & 1) == 0)\n    {\n        _9972 = _9967.xy;\n    }\n    else\n    {\n        _9972 = _9967.zw;\n    }\n    float2 _9990 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10004 = fast::min(floor((uv * _9990) * float2(0.0078125)), ceil(_9990 * float2(0.0078125)) - float2(1.0));\n    int _10020 = (int(_9972.x) + (int(_10004.y) * int(_9972.y))) + int(_10004.x);\n    int param_1 = (base_levels + 8) + (_10020 >> 2);\n    float4 _10028 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _10031 = _10020 & 3;\n    float _10035;\n    if (_10031 == 0)\n    {\n        _10035 = _10028.x;\n    }\n    else\n    {\n        float _10043;\n        if (_10031 == 1)\n        {\n            _10043 = _10028.y;\n        }\n        else\n        {\n            float _10051;\n            if (_10031 == 2)\n            {\n                _10051 = _10028.z;\n            }\n            else\n            {\n                _10051 = _10028.w;\n            }\n            _10043 = _10051;\n        }\n        _10035 = _10043;\n    }\n    float _10065 = fast::max(_10035 - 1.0, 0.0);\n    float _10069 = floor(_10065 * 0.000244140625);\n    float _10074 = _10065 - (_10069 * 4096.0);\n    float _10078 = floor(_10074 * 0.015625);\n    float2 _10094 = fast::max(floor(g0.yz * exp2(-_10069)), float2(1.0));\n    return float4(((float2(_10074 - (_10078 * 64.0), _10078) * 136.0) + float2(4.0)) + fast::clamp((uv * _10094) - (fast::min(floor(_10004 * exp2(float(level0) - _10069)), ceil(_10094 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _10094);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _10141 = int(_605.fa_retro_b.w + 0.5);\n    int param = _10141 - 1;\n    float4 _10146 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = _10141;\n    float4 _10151 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _10141 + 1;\n    float4 _10156 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = _10141 + 2;\n    float4 _10161 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    int param_4 = _10141 + 3;\n    float4 _10166 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _10141 + 4;\n    float4 _10171 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    float4 _10177 = float4(world, 1.0);\n    float _10184 = dot(_10151, _10177);\n    float3 _10191 = dfdx(world);\n    float3 _10194 = dfdy(world);\n    float2 _10199 = _10166.xy;\n    float2 _10202 = (float3(dot(_10146, _10177), _10184, dot(_10156, _10177)).xz * _10199) + float2(0.5);\n    bool _10206 = any(_10202 < float2(0.0));\n    bool _10213;\n    if (!_10206)\n    {\n        _10213 = any(_10202 > float2(1.0));\n    }\n    else\n    {\n        _10213 = _10206;\n    }\n    if (_10213)\n    {\n        return;\n    }\n    float3 _10219 = _10146.xyz;\n    float3 _10223 = _10156.xyz;\n    float2 _10231 = _10161.yz;\n    float2 _10232 = (float2(dot(_10219, _10191), dot(_10223, _10191)) * _10199) * _10231;\n    float2 _10248 = (float2(dot(_10219, _10194), dot(_10223, _10194)) * _10199) * _10231;\n    float _10252 = dot(_10232, _10232);\n    float _10256 = dot(_10248, _10248);\n    float4 param_6 = _10161;\n    int param_7 = int(_10161.x + 0.5);\n    float2 param_8 = _10202;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10252, _10256), fast::max(_10252, _10256) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10166.z - 1.0));\n    float4 _10289 = fa_ground_page(param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp);\n    float2 _10294 = _10289.xy - float2(0.5);\n    float2 _10297 = floor(_10294);\n    int2 _10298 = int2(_10297);\n    float2 _10309 = _10294 - _10297;\n    float4 _10316 = fa_emissive_tex.read(uint2(_10298), 0);\n    float4 _10324 = fa_emissive_tex.read(uint2((_10298 + int2(1, 0))), 0);\n    float4 _10332 = fa_emissive_tex.read(uint2((_10298 + int2(0, 1))), 0);\n    float4 _10340 = fa_emissive_tex.read(uint2((_10298 + int2(1))), 0);\n    int2 _10347 = _10298 + int2(int(_10161.w + 0.5), 0);\n    float4 _10349 = fa_emissive_tex.read(uint2(_10347), 0);\n    float4 _10359 = fa_emissive_tex.read(uint2((_10347 + int2(1, 0))), 0);\n    float4 _10369 = fa_emissive_tex.read(uint2((_10347 + int2(0, 1))), 0);\n    float4 _10379 = fa_emissive_tex.read(uint2((_10347 + int2(1))), 0);\n    float _10390 = ((_10316.w * 65280.0) + (_10349.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10399 = ((_10324.w * 65280.0) + (_10359.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10408 = ((_10332.w * 65280.0) + (_10369.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10417 = ((_10340.w * 65280.0) + (_10379.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10424 = _10309.x;\n    float _10432 = _10309.y;\n    float _10435 = _10171.y;\n    float _10450 = 1.0 - smoothstep(0.0, _605.fa_leaf_b.w, (_10184 - (_10171.x + (mix(mix(_10390, _10399, _10424), mix(_10408, _10417, _10424), _10432) * _10435))) * _10171.z);\n    if (_10450 <= 0.0)\n    {\n        return;\n    }\n    float4 _10461 = float4(_10424);\n    float4 _10471 = float4(_10432);\n    float4 _10472 = mix(mix(_10316, _10324, _10461), mix(_10332, _10340, _10461), _10471);\n    float4 _10489 = mix(mix(_10349, _10359, _10461), mix(_10369, _10379, _10461), _10471);\n    float2 _10499 = float2(1.0) / fast::max(_10199 * _10289.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _10537 = (_10489.xy * 2.0) - float2(1.0);\n    float3 _10557 = (fast::normalize(float3(-((mix(_10399 - _10390, _10417 - _10408, _10432) * _10435) / _10499.x), 1.0, -((mix(_10408 - _10390, _10417 - _10399, _10424) * _10435) / _10499.y))) * sqrt(fast::max(1.0 - dot(_10537, _10537), 0.0))) + float3(_10537.x, 0.0, _10537.y);\n    float3 _10582;\n    if (_10166.w > 0.5)\n    {\n        float3 param_10 = _10472.xyz;\n        float param_11 = 1.0;\n        float3 _10589 = fa_tex_fix(param_10, param_11);\n        _10582 = _10589;\n    }\n    else\n    {\n        _10582 = _10472.xyz;\n    }\n    float3 _10595 = float3(_10450);\n    s.albedo = mix(s.albedo, _10582, _10595);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_10219 * _10557.x) + (_10151.xyz * _10557.y)) + (_10223 * _10557.z)), _10595));\n    s.roughness = mix(s.roughness, _10489.z, _10450);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1893 = rect.zw - rect.xy;\n    float2 _1897 = _1893 * atlas;\n    float2 _1901 = ddx * _1897;\n    float2 _1905 = ddy * _1897;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1893)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1901, _1901), dot(_1905, _1905)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1938 = _605.fa_counts.y < 0.5;\n    bool _1945;\n    if (!_1938)\n    {\n        _1945 = _605.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1945 = _1938;\n    }\n    if (_1945)\n    {\n        return;\n    }\n    float3 _1951 = dfdx(world_pos);\n    float3 _1954 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1958 = fa_cluster_texel(param, _605, fa_light_tex, fa_shadow_smp);\n    int _1962 = int(_1958.w);\n    if (_1962 < 1)\n    {\n        return;\n    }\n    int _1972 = int(_605.fa_counts.y + 0.5);\n    int param_1 = _1972;\n    float4 _1976 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1979 = _1976.yz;\n    int _1983 = int(_1976.w);\n    int param_2 = _1972 + 1;\n    float4 _1988 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1989 = _1988.x;\n    int _1995 = int(_605.fa_counts.w + 0.5) - 1;\n    int _1999 = int(_1958.z);\n    float3 _2264;\n    for (int k = 0; k < _1962; k++)\n    {\n        int _2012 = _1999 + k;\n        int param_3 = _1983 + (_2012 >> 2);\n        int _2029 = (_1972 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2012 & 3]) * 7);\n        int param_4 = _2029 + 6;\n        float4 _2034 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2034.w + 0.5) >> _1995) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2029;\n        float4 _2049 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2029 + 1;\n        float4 _2054 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2029 + 2;\n        float4 _2059 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2062 = _2049.xyz;\n        float _2067 = dot(_2062, world_pos) + _2049.w;\n        float3 _2069 = _2054.xyz;\n        float _2074 = dot(_2069, world_pos) + _2054.w;\n        float3 _2076 = _2059.xyz;\n        float _2081 = dot(_2076, world_pos) + _2059.w;\n        bool _2086 = abs(_2067) > 0.5;\n        bool _2094;\n        if (!_2086)\n        {\n            _2094 = abs(_2074) > 0.5;\n        }\n        else\n        {\n            _2094 = _2086;\n        }\n        bool _2102;\n        if (!_2094)\n        {\n            _2102 = abs(_2081) > 0.5;\n        }\n        else\n        {\n            _2102 = _2094;\n        }\n        if (_2102)\n        {\n            continue;\n        }\n        float _2117 = fast::clamp(dot(geo_normal, fast::normalize(_2076)) * _2034.z, 0.0, 1.0);\n        if (_2117 <= 0.0)\n        {\n            continue;\n        }\n        float _2137 = (fast::clamp((0.5 - abs(_2081)) * 10.0, 0.0, 1.0) * _2117) * _2034.x;\n        float2 _2145 = float2(_2067 + 0.5, 0.5 - _2074);\n        float2 _2155 = float2(dot(_2062, _1951), dot(_2069, _1951));\n        float2 _2165 = float2(dot(_2062, _1954), dot(_2069, _1954));\n        int param_8 = _2029 + 5;\n        float4 _2170 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2029 + 3;\n        float4 _2175 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2029 + 4;\n        float4 _2180 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2170.xyz;\n        bool _2190 = _2175.z > _2175.x;\n        if (_2190)\n        {\n            float4 param_11 = _2175;\n            float2 param_12 = _2145;\n            float2 param_13 = _1979;\n            float2 param_14 = _2155;\n            float2 param_15 = _2165;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1989 > 0.5) && (_1989 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2216 = fa_dc_to_linear(param_16);\n                float4 _11607 = tx;\n                _11607.x = _2216.x;\n                _11607.y = _2216.y;\n                _11607.z = _2216.z;\n                tx = _11607;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2137 * tex_a) * _2170.w, 0.0, 1.0)));\n        if (_2180.z > _2180.x)\n        {\n            float4 param_17 = _2180;\n            float2 param_18 = _2145;\n            float2 param_19 = _1979;\n            float2 param_20 = _2155;\n            float2 param_21 = _2165;\n            float4 _2260 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1989 > 1.5)\n            {\n                float3 param_22 = _2260.xyz;\n                float3 _2270 = fa_dc_to_srgb(param_22);\n                _2264 = _2270;\n            }\n            else\n            {\n                _2264 = _2260.xyz;\n            }\n            float3 _2279 = (_2264 * 2.0) - float3(1.0);\n            float2 _2284 = _2279.xy * _2034.y;\n            float3 _2306 = (fast::normalize(_2062) * _2284.x) + (fast::normalize(_2069) * _2284.y);\n            float3 _2309 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2309, fast::normalize((_2309 * fast::max(_2279.z, 0.0500000007450580596923828125)) + (_2306 - (_2309 * dot(_2309, _2306)))), float3(fast::clamp(_2137 * (_2190 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8210 = ix < org.x;\n    bool _8219;\n    if (!_8210)\n    {\n        _8219 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8219 = _8210;\n    }\n    bool _8227;\n    if (!_8219)\n    {\n        _8227 = iz < org.y;\n    }\n    else\n    {\n        _8227 = _8219;\n    }\n    bool _8236;\n    if (!_8227)\n    {\n        _8236 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8236 = _8227;\n    }\n    if (_8236)\n    {\n        return 0.0;\n    }\n    int _8246 = ((ix & 31) * 32) + (iz & 31);\n    int _8251 = base + (_8246 >> 2);\n    float4 _8262 = fa_light_tex.read(uint2(int2(_8251 & 1023, _8251 >> 10)), 0);\n    int _8265 = _8246 & 3;\n    float _8269;\n    if (_8265 == 0)\n    {\n        _8269 = _8262.x;\n    }\n    else\n    {\n        float _8277;\n        if (_8265 == 1)\n        {\n            _8277 = _8262.y;\n        }\n        else\n        {\n            float _8285;\n            if (_8265 == 2)\n            {\n                _8285 = _8262.z;\n            }\n            else\n            {\n                _8285 = _8262.w;\n            }\n            _8277 = _8285;\n        }\n        _8269 = _8277;\n    }\n    return float(y < (_8269 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_605.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8315 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8320 = _8315.xz - float2(0.5);\n    float2 _8323 = floor(_8320);\n    float2 _8327 = _8320 - _8323;\n    int _8331 = int(_8323.x);\n    int _8335 = int(_8323.y);\n    int _8339 = int(_605.fa_weather3.x);\n    int2 _8347 = int2(int(_605.fa_weather3.y), int(_605.fa_weather3.z));\n    int param = _8331;\n    int param_1 = _8335;\n    float _8355 = _8315.y;\n    float param_2 = _8355;\n    int param_3 = _8339;\n    int2 param_4 = _8347;\n    int _8363 = _8331 + 1;\n    int param_5 = _8363;\n    int param_6 = _8335;\n    float param_7 = _8355;\n    int param_8 = _8339;\n    int2 param_9 = _8347;\n    int _8377 = _8335 + 1;\n    int param_10 = _8331;\n    int param_11 = _8377;\n    float param_12 = _8355;\n    int param_13 = _8339;\n    int2 param_14 = _8347;\n    int param_15 = _8363;\n    int param_16 = _8377;\n    float param_17 = _8355;\n    int param_18 = _8339;\n    int2 param_19 = _8347;\n    float _8407 = _8327.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _8407), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _8407), _8327.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _605)\n{\n    return _605.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _7997 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8007 = _7997 + float3(dot(_7997, _7997.yzx + float3(33.3300018310546875)));\n    return fract((_8007.x + _8007.y) * _8007.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8021 = floor(p);\n    float2 _8024 = fract(p);\n    float2 _8032 = (_8024 * _8024) * (float2(3.0) - (_8024 * 2.0));\n    float2 _8037 = mod(_8021, float2(period));\n    float2 _8044 = mod(_8021 + float2(1.0), float2(period));\n    float2 param = _8037;\n    float2 param_1 = float2(_8044.x, _8037.y);\n    float _8056 = _8032.x;\n    float2 param_2 = float2(_8037.x, _8044.y);\n    float2 param_3 = _8044;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8056), mix(fa_hash21(param_2), fa_hash21(param_3), _8056), _8032.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _605)\n{\n    float _8099 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8099 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8107 = xz * 3.0;\n    float2 _8113 = mod(floor(_8107), float2(3840.0));\n    float2 param = _8113 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8131 = fract(_8107) - float2(0.5);\n    float2 param_1 = _8113 + float2(3.0);\n    float2 param_2 = _8113 + float2(29.0);\n    float2 _8149 = _8131 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8113 + float2(17.0);\n    float _8161 = fract((_605.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8164 = length(_8149);\n    float _8169 = _8164 - (_8161 * 0.3499999940395355224609375);\n    return (_8149 / float2(fast::max(_8164, 9.9999997473787516355514526367188e-05))) * ((sin(_8169 * 70.0) * (((1.0 - _8161) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8169)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8131.x), abs(_8131.y))))) * _8099);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _8423 = fast::clamp(_605.fa_weather.x, 0.0, 1.0);\n    float wet = _8423;\n    float _8427 = fast::clamp(_605.fa_weather.y, 0.0, 1.0);\n    float snow = _8427;\n    float _8431 = fast::clamp(_605.fa_weather.w, 0.0, 1.0);\n    float pud = _8431;\n    if (((_8423 <= 0.0) && (_8427 <= 0.0)) && (_8431 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8449 = 1.0 - fa_shelter(param, _605, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _8451 = wet;\n    float _8452 = _8451 * _8449;\n    wet = _8452;\n    float _8454 = snow;\n    float _8455 = _8454 * _8449;\n    snow = _8455;\n    float _8457 = pud;\n    float _8458 = _8457 * _8449;\n    pud = _8458;\n    if (((_8452 <= 0.0) && (_8455 <= 0.0)) && (_8458 <= 0.0))\n    {\n        return;\n    }\n    float3 _8473 = s.normal;\n    float _8477 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8473).y);\n    float _8480 = s.metallic;\n    float _8482 = 1.0 - fast::clamp(_8480, 0.0, 1.0);\n    float _8486 = 1.0 - _8477;\n    float _8487 = wet * _8486;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8487) * _8482));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8487);\n    float _8510 = (0.300000011920928955078125 * _8487) * _8482;\n    if (_8510 > s.clearcoat)\n    {\n        s.clearcoat = _8510;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8523;\n    if (pud > 0.0)\n    {\n        _8523 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8523 = 0.0;\n    }\n    if (_8523 > 0.0)\n    {\n        float2 _8541 = fa_world_pos.xz + fa_weather_origin(_605);\n        float2 param_1 = _8541 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_8541 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8575 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8523) * _8486;\n        if (_8575 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_8575));\n            float _8590 = fast::clamp(_605.fa_weather2.x, 0.0, 1.0);\n            if (_8590 > 0.0)\n            {\n                float2 param_5 = _8541;\n                float param_6 = _8590;\n                float param_7 = fa_footprint;\n                float2 _8602 = fa_ripples(param_5, param_6, param_7, _605);\n                n += (float3(_8602.x, 0.0, _8602.y) * _8575);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8575));\n            s.metallic *= (1.0 - _8575);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8575);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8575);\n            s.clearcoat = fast::max(s.clearcoat, _8575);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_605.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8477 * 0.949999988079071044921875));\n    s.metallic *= _8486;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8477);\n    s.clearcoat *= _8486;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8691 = float(3 << rootLevel);\n    float span = _8691;\n    float3 _8697 = floor(rel / float3(_8691));\n    bool _8700 = any(_8697 < float3(0.0));\n    bool _8708;\n    if (!_8700)\n    {\n        _8708 = any(_8697 >= dims);\n    }\n    else\n    {\n        _8708 = _8700;\n    }\n    if (_8708)\n    {\n        return 0;\n    }\n    int _8728 = int((_8697.x + (dims.x * (_8697.y + (dims.y * _8697.z)))) + 0.5);\n    int param = base + (_8728 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_8728 & 3]);\n    float3 org = _8697 * span;\n    int _8746 = rootLevel + 2;\n    for (int k = 0; (k < _8746) && (code > 0); k++)\n    {\n        float _8759 = span;\n        float _8760 = _8759 * 0.5;\n        span = _8760;\n        float3 _8762 = org;\n        float3 _8767 = step(_8762 + float3(_8760), rel);\n        org = _8762 + (_8767 * _8760);\n        int _8785 = int(((_8767.x + (2.0 * _8767.y)) + (4.0 * _8767.z)) + 0.5);\n        int param_1 = (base + code) + (_8785 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_8785 & 3]);\n    }\n    int _8802;\n    if (code < 0)\n    {\n        _8802 = -code;\n    }\n    else\n    {\n        _8802 = 0;\n    }\n    return _8802;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5568 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5571 = _5568.x;\n    float _5573 = _5568.z;\n    float2 e = float2(_5571, _5573);\n    if (_5568.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5573)) * ((_5571 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5571)) * ((_5573 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _8817 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _8825 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _8833 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _8837 = fast::max(_8817.w, 9.9999997473787516355514526367188e-05);\n    float3 _8845 = (fa_world_pos - _8817.xyz) / float3(_8837);\n    int _8852 = region + int(_8833.x + 0.5);\n    int param_3 = _8852;\n    float3 param_4 = _8845;\n    float3 param_5 = _8825.xyz;\n    int param_6 = int(_8825.w + 0.5);\n    int _8866 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_8866 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _8881 = _8845 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _8885 = _8852 + _8866;\n    int param_7 = _8885;\n    float4 _8887 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _8891 = _8887.x < 0.0;\n    int _8894;\n    if (_8891)\n    {\n        _8894 = min(int(_8887.y + 0.5), 8);\n    }\n    else\n    {\n        _8894 = 1;\n    }\n    float _8908 = 0.3257350027561187744140625 * n.y;\n    float _8912 = 0.3257350027561187744140625 * n.z;\n    float _8916 = 0.3257350027561187744140625 * n.x;\n    float _8923 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8930 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8939 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8946 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8959 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8969 = 8 + int(_8833.w);\n    int _8981;\n    float _9138;\n    float _9151;\n    float _9165;\n    for (int i = 0; i < _8894; i++)\n    {\n        if (_8891)\n        {\n            int param_8 = (_8885 + 1) + (i / 4);\n            _8981 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _8981 = _8866;\n        }\n        float4 brick = _8887;\n        if (_8891)\n        {\n            int param_9 = _8852 + _8981;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _9014 = int(brick.x + 0.5);\n        int _9017 = _9014 & 15;\n        float _9021 = float(1 << _9017);\n        bool _9024 = !_8891;\n        bool _9030;\n        if (_9024)\n        {\n            _9030 = (_9014 & 16) != 0;\n        }\n        else\n        {\n            _9030 = _9024;\n        }\n        bool _9034 = (_9014 & 32) != 0;\n        float3 spot = _8845;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_8891)\n        {\n            float3 _9043 = spot;\n            float3 _9052 = fast::clamp(_9043, brick.yzw, brick.yzw + float3(3.0 * _9021));\n            float _9059 = 1.0 - (length(_9043 - _9052) / _9021);\n            within = _9059;\n            spot = _9052;\n            if (!(_9059 > 0.0))\n            {\n                continue;\n            }\n            float _9069 = 1.0 - within;\n            pull = within / fast::max(_9069 * _9069, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _8837 * _9021;\n            info.x = float(_9017);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _9096 = (spot - brick.yzw) / float3(_9021);\n        float3 _9099 = floor(_9096);\n        float3 _9101 = fast::clamp(_9099, float3(0.0), float3(2.0));\n        float3 _9106 = fast::clamp(_9096 - _9101, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _8969; k++)\n        {\n            float _9124 = float(k & 1);\n            float _9128 = float((k >> 1) & 1);\n            float _9132 = float((k >> 2) & 1);\n            if (_9124 > 0.5)\n            {\n                _9138 = _9106.x;\n            }\n            else\n            {\n                _9138 = 1.0 - _9106.x;\n            }\n            if (_9128 > 0.5)\n            {\n                _9151 = _9106.y;\n            }\n            else\n            {\n                _9151 = 1.0 - _9106.y;\n            }\n            if (_9132 > 0.5)\n            {\n                _9165 = _9106.z;\n            }\n            else\n            {\n                _9165 = 1.0 - _9106.z;\n            }\n            float w = (_9138 * _9151) * _9165;\n            float3 _9179 = _9101 + float3(_9124, _9128, _9132);\n            int _9192 = int(((_9179.x + (4.0 * _9179.y)) + (16.0 * _9179.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8852 + _8981) + 1) + (_9192 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _9212 = int(blocks[_9192 & 3]);\n            if (_9212 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9212 < 0))\n            {\n                continue;\n            }\n            float2 _9240 = float2(float(_9212 % 102) * 10.0, 1024.0 + (float(_9212 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_9034)\n            {\n                float2 param_11 = _9240 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _9266 = ((_8881 - (brick.yzw + (_9179 * _9021))) * _8837) - moved;\n            float _9269 = length(_9266);\n            if (_9269 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _9278 = _9266 / float3(_9269);\n                float _9285 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9278, n)) * 0.5);\n                w *= (_9285 * _9285);\n                if (!_9030)\n                {\n                    float3 param_12 = _9278;\n                    float2 param_13 = (_9240 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _9307 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _9314 = fast::min(_9269 / _8833.y, 1.0);\n                    float _9317 = _9307.x;\n                    if (_9314 > _9317)\n                    {\n                        float _9330 = fast::max(_9307.y - (_9317 * _9317), 0.0);\n                        float _9335 = _9314 - _9317;\n                        float _9344 = _9330 / fast::max(_9330 + (_9335 * _9335), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9344 * _9344) * _9344);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _9240 + float2(0.5, 10.5);\n            float4 _9365 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _9240 + float2(1.5, 10.5);\n            float4 _9371 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _9240 + float2(2.5, 10.5);\n            float4 _9377 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _9240 + float2(3.5, 10.5);\n            float4 _9383 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _9240 + float2(4.5, 10.5);\n            float4 _9389 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _9240 + float2(5.5, 10.5);\n            float4 _9396 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _9240 + float2(6.5, 10.5);\n            here += ((((((((((_9365.xyz * 0.2820948064327239990234375) + (float3(_9365.w, _9371.xy) * _8908)) + (float3(_9371.zw, _9377.x) * _8912)) + (_9377.yzw * _8916)) + (_9383.xyz * _8923)) + (float3(_9383.w, _9389.xy) * _8930)) + (float3(_9389.zw, _9396.x) * _8939)) + (_9396.yzw * _8946)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _8959)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9489 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9489 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9489 / total));\n        weights += _9489;\n        if (_9024 || (_9489 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9099, float3(1.0)), 2.0);\n        }\n        if (_8891 && (_9489 > strongest))\n        {\n            strongest = _9489;\n            spacing = _8837 * _9021;\n            info.x = float(_9017);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _8833.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _9563 = !moving;\n    bool _9570;\n    if (_9563)\n    {\n        _9570 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9570 = _9563;\n    }\n    if (_9570)\n    {\n        return;\n    }\n    float4 _9575 = slot;\n    float _9577 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9575;\n    spacing = _9577;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _9586 = left * layer.w;\n    bool _9589 = !(left > 0.001000000047497451305389404296875);\n    bool _9596;\n    if (!_9589)\n    {\n        _9596 = !(_9586 > 0.0);\n    }\n    else\n    {\n        _9596 = _9589;\n    }\n    if (_9596)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9586);\n    left -= _9586;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _9614 = int(_605.fa_pv.x + 0.5);\n    int _9619 = int(_605.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _9619) && (i < 8); i++)\n    {\n        int param = _9614;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _9662 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _9662;\n        if (!(_9662.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9619 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_param_color(thread const float3& c, constant fa_mesh_fs_params& _605)\n{\n    float3 _579 = fast::max(c, float3(0.0));\n    return select(c, mix(powr((_579 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _579 * float3(0.077399380505084991455078125), step(_579, float3(0.040449999272823333740234375))), bool3(_605.fa_retro.z > 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(thread int& fa_cl_ndir, thread int& fa_cl_local)\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_no_light()\n{\n    return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, 0 };\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_605.fa_cl_info.x) + int(_605.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _605, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _605)\n{\n    return li * ((_605.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6088;\n    if (fa_lm.z > 0.5)\n    {\n        _6088 = 0.0;\n    }\n    else\n    {\n        _6088 = (1.0 - fast::clamp(_605.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6104 = _605.fa_gi_px.y > 0.5;\n    if ((_6088 >= 1.0) && (!_6104))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _605) + 3;\n    float4 _6119 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _6134;\n    if (_6104)\n    {\n        _6134 = (int(_6119.y + 0.5) & (int(_605.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6134 = _6104;\n    }\n    if (_6134)\n    {\n        return 0.0;\n    }\n    bool _6139 = _6088 < 1.0;\n    bool _6145;\n    if (_6139)\n    {\n        _6145 = _6119.w > 0.5;\n    }\n    else\n    {\n        _6145 = _6139;\n    }\n    return _6145 ? _6088 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _898 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _911 = (c - (ru * hx)) - p;\n        float3 _917 = ru * (2.0 * hx);\n        float _923 = fast::max(dot(_917, _917), 9.9999999392252902907785028219223e-09);\n        float _927 = dot(_911, _917);\n        float t = fast::clamp((-_927) / _923, 0.0, 1.0);\n        if (_898)\n        {\n            float _942 = dot(r, _917);\n            float _948 = _923 - (_942 * _942);\n            if (abs(_948) > (9.9999997473787516355514526367188e-06 * _923))\n            {\n                t = fast::clamp(((dot(r, _911) * _942) - _927) / _948, 0.0, 1.0);\n            }\n        }\n        return (p + _911) + (_917 * t);\n    }\n    float3 q = p;\n    float _980 = dot(r, axis);\n    bool _988;\n    if (_898)\n    {\n        _988 = abs(_980) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _988 = _898;\n    }\n    if (_988)\n    {\n        float _998 = dot(c - p, axis) / _980;\n        if (_998 > 0.0)\n        {\n            q = p + (r * _998);\n        }\n    }\n    float3 _1011 = q - c;\n    float2 xy = float2(dot(_1011, ru), dot(_1011, uu));\n    if (shape > 0.5)\n    {\n        float _1026 = length(xy);\n        if (_1026 > hx)\n        {\n            xy *= (hx / _1026);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _818 = dot(d, right);\n    float _822 = dot(d, up);\n    float _833;\n    if (((_818 * _818) + (_822 * _822)) > 1.0000000133514319600180897396058e-10)\n    {\n        _833 = precise::atan2(_822, _818) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _833 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_833 - floor(_833)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _621 = abs(d);\n    float _623 = _621.x;\n    float _625 = _621.y;\n    bool _626 = _623 >= _625;\n    bool _634;\n    if (_626)\n    {\n        _634 = _623 >= _621.z;\n    }\n    else\n    {\n        _634 = _626;\n    }\n    int _635;\n    if (_634)\n    {\n        _635 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _648;\n        if (_625 >= _621.z)\n        {\n            _648 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _648 = (d.z > 0.0) ? 4 : 5;\n        }\n        _635 = _648;\n    }\n    return _635;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1064 = fa_light_base(param, _605);\n    bool _1068 = _605.fa_ambient.w > 4.5;\n    int param_1 = _1064;\n    float4 _1072 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1064 + 1;\n    float4 _1077 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1080 = _1077.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1090 = _1068 && (_1080 > 2.5);\n    fa_light_is_area = _1090;\n    bool _1092 = _1080 < 0.5;\n    float3 l;\n    if (_1092)\n    {\n        l = fast::normalize(_1072.xyz);\n        if (_1068)\n        {\n            int param_3 = _1064 + 6;\n            float4 _1106 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1106.z > 0.5)\n            {\n                int param_4 = _1064 + 4;\n                float4 _1116 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1064 + 5;\n                float4 _1121 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1106.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1116.xyz) * _1116.w, (-dot(world_pos, _1121.xyz)) * _1121.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1151 = _1072.xyz;\n        float3 _1153 = _1151 - world_pos;\n        float3 to_light = _1153;\n        float _1156 = length(_1153);\n        float reach = _1156;\n        bool front = true;\n        if (_1090)\n        {\n            int param_8 = _1064 + 7;\n            reach = fast::max(_1156 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1064 + 4;\n            float4 _1180 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1064 + 5;\n            float4 _1185 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1064 + 6;\n            float4 _1190 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1191 = _1190.w;\n            int param_12 = _1064 + 2;\n            float3 _1198 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1200 = _1191 > 1.5;\n            bool _1208;\n            if (!_1200)\n            {\n                _1208 = dot(_1198, to_light) < 0.0;\n            }\n            else\n            {\n                _1208 = _1200;\n            }\n            front = _1208;\n            float3 r = float3(0.0);\n            bool _1214 = _605.fa_stereo_px.x > 0.0;\n            bool _1225;\n            if (_1214)\n            {\n                _1225 = gl_FragCoord.x >= _605.fa_stereo_px.x;\n            }\n            else\n            {\n                _1225 = _1214;\n            }\n            float4 _1226;\n            if (_1225)\n            {\n                _1226 = _605.fa_camera_pos_r;\n            }\n            else\n            {\n                _1226 = _605.fa_camera_pos;\n            }\n            float3 _1239 = _1226.xyz - world_pos;\n            bool _1243 = dot(n, n) > 0.5;\n            bool _1251;\n            if (_1243)\n            {\n                _1251 = dot(_1239, _1239) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1251 = _1243;\n            }\n            if (_1251)\n            {\n                r = reflect(-fast::normalize(_1239), fast::normalize(n));\n            }\n            float3 param_13 = _1151;\n            float3 param_14 = _1198;\n            float3 param_15 = _1180.xyz;\n            float3 param_16 = _1185.xyz;\n            float param_17 = _1180.w;\n            float param_18 = _1185.w;\n            float param_19 = _1191;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1287 = length(to_light);\n        dist = _1287;\n        l = to_light / float3(fast::max(_1287, 9.9999997473787516355514526367188e-05));\n        float _1301 = reach / fast::max(_1072.w, 0.001000000047497451305389404296875);\n        float _1307 = fast::clamp(1.0 - (_1301 * _1301), 0.0, 1.0);\n        float _1309;\n        if (front)\n        {\n            _1309 = _1307 * _1307;\n        }\n        else\n        {\n            _1309 = 0.0;\n        }\n        atten = _1309;\n        bool _1320 = _1080 < 2.5;\n        if ((_1080 > 1.5) && _1320)\n        {\n            int param_22 = _1064 + 2;\n            float4 _1328 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1338 = _1328.w;\n            int param_23 = _1064 + 3;\n            float4 _1343 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1344 = _1343.x;\n            float cos_inner = _1344;\n            if (_1344 > 1.5)\n            {\n                cos_inner = mix(_1338, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1338, cos_inner, dot(-l, fast::normalize(_1328.xyz)));\n        }\n        if (_1068 && (_1080 < 1.5))\n        {\n            int param_24 = _1064 + 6;\n            float4 _1368 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1368.z > 0.5)\n            {\n                float3 _1376 = -to_light;\n                int param_25 = _1064 + 4;\n                int param_26 = _1064 + 5;\n                float3 _1390 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1394 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1403 = float3(dot(_1376, _1390), dot(_1376, _1394), dot(_1376, cross(_1390, _1394)));\n                float3 param_27 = _1403;\n                int _1407 = fa_cube_face(param_27);\n                int param_28 = _1407;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1434 = float2(dot(_1403, cross(param_29, param_30)), dot(_1403, param_30)) / float2(fast::max(dot(_1403, param_29), 9.9999997473787516355514526367188e-05));\n                int _1438 = _1407 / 3;\n                float2 param_31 = _1368.xy + (float2(float(_1407 - (_1438 * 3)), float(_1438)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1434.x), 0.5 - (0.5 * _1434.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1064 + 7;\n            float4 _1468 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1468.z > 0.5)\n            {\n                int param_34 = _1064 + 2;\n                int param_35 = _1064 + 4;\n                int param_36 = _1064 + 5;\n                float2 param_37 = _1468.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1068 && _1320)\n            {\n                int param_42 = _1064 + 6;\n                float4 _1515 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1064 + 7;\n                float4 _1520 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1523 = _1515.z > 0.5;\n                bool _1530;\n                if (!_1523)\n                {\n                    _1530 = _1520.z > 0.5;\n                }\n                else\n                {\n                    _1530 = _1523;\n                }\n                if (_1530)\n                {\n                    int param_44 = _1064 + 2;\n                    float4 _1537 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1541 = fast::normalize(_1537.xyz);\n                    int param_45 = _1064 + 4;\n                    float4 _1546 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1064 + 5;\n                    float4 _1551 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1523)\n                    {\n                        float3 _1559 = -to_light;\n                        float _1566 = _1537.w;\n                        float _1582 = 0.5 / fast::max(dot(_1559, _1541) * (sqrt(fast::max(1.0 - (_1566 * _1566), 0.0)) / fast::max(_1566, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1515.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1559, _1546.xyz) * _1582), 0.5 - (dot(_1559, _1551.xyz) * _1582));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1520.z > 0.5)\n                    {\n                        float2 param_49 = _1520.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1541;\n                        float3 param_52 = _1546.xyz;\n                        float3 param_53 = _1551.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11453 = _1077.xyz * atten;\n    if (_1068)\n    {\n        _11453 *= fa_light_tint;\n    }\n    int _1651;\n    if (_1092)\n    {\n        _1651 = 0;\n    }\n    else\n    {\n        _1651 = ((_1080 > 1.5) && (_1080 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11453, atten, 1.0, dist, _1651 };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_unshadowed(thread const int& n, thread const SurfaceInput& i, thread float& fa_pv_cover, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _6215 = n < 0;\n    bool _6222;\n    if (!_6215)\n    {\n        _6222 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _6222 = _6215;\n    }\n    if (_6222)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _6230 = fa_cl_light(param, _605, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    int param_1 = _6230;\n    float _6234 = fa_baked_keep(param_1, fa_pv_cover, _605, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6234 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _6230;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _6250 = fa_light_sample_n(param_2, param_3, param_4, _605, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    return LightSample{ _6250.direction, _6250.color * _6234, _6250.attenuation * _6234, _6250.shadow, _6250._distance, _6250.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5038 = clamp(p, int2(0), size - int2(1));\n    float4 _5045 = fa_screen_tex.read(uint2(_5038), 0);\n    bool _5048 = _5045.w > 0.5;\n    bool _5058;\n    if (_5048)\n    {\n        _5058 = abs(d - _5045.x) <= tol;\n    }\n    else\n    {\n        _5058 = _5048;\n    }\n    if (_5058)\n    {\n        best = fast::min(best, mod(floor(_5045.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5038;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2400)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3235 = int(face.y + 0.5);\n    int _3246 = 32 >> _3235;\n    int _3249 = 32 >> ((want < _3235) ? _3235 : want);\n    int n = _3249;\n    float2 _3261 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3273 = int2(fast::clamp(floor(_3261 * float(_3249)), float2(0.0), float2(float(_3249 - 1))));\n    int2 page = _3273;\n    int _3291 = (((((_3246 * _3246) - (_3249 * _3249)) * 4) / 3) + (_3273.y * _3249)) + _3273.x;\n    int param = int(face.x + 0.5) + (_3291 >> 2);\n    float4 _3301 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3304 = _3291 & 3;\n    float _3308;\n    if (_3304 == 0)\n    {\n        _3308 = _3301.x;\n    }\n    else\n    {\n        float _3316;\n        if (_3304 == 1)\n        {\n            _3316 = _3301.y;\n        }\n        else\n        {\n            float _3324;\n            if (_3304 == 2)\n            {\n                _3324 = _3301.z;\n            }\n            else\n            {\n                _3324 = _3301.w;\n            }\n            _3316 = _3324;\n        }\n        _3308 = _3316;\n    }\n    if (_3308 < 0.5)\n    {\n        return -1;\n    }\n    int _3343 = int(_3308 + 0.5);\n    int _3347 = (_3343 >> 14) & 15;\n    int _3349 = 32 >> _3347;\n    n = _3349;\n    float _3352 = float(_3349);\n    page = int2(fast::clamp(floor(_3261 * _3352), float2(0.0), float2(float(_3349 - 1))));\n    int _3364 = (_3343 & 16383) - 1;\n    int _3369 = int(_2400.fa_vsm_az.w + 0.5);\n    float _3380 = ((2.0 * face.z) * q.z) / (_3352 * 128.0);\n    float _3385;\n    if (biases.y > 0.0)\n    {\n        _3385 = biases.y;\n    }\n    else\n    {\n        _3385 = 1.5 * _3380;\n    }\n    float3 _3399 = q + (dq * _3385);\n    float _3407 = _3399.z;\n    int _3427 = _3364 / _3369;\n    float2 _3437 = float2(float(_3364 - (_3427 * _3369)), float(_3427)) * 136.0;\n    uv = ((_3437 + float2(4.0)) + fast::clamp(((((_3399.xy / float2((2.0 * face.z) * fast::max(_3407, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2400.fa_vsm_atlas.xy;\n    rect = float4((_3437 + float2(0.5)) / _2400.fa_vsm_atlas.xy, (_3437 + float2(135.5)) / _2400.fa_vsm_atlas.xy);\n    float _3467;\n    if (biases.x > 0.0)\n    {\n        _3467 = biases.x;\n    }\n    else\n    {\n        _3467 = 1.5 * _3380;\n    }\n    z = float4(_3407 - (_3467 * (1.0 + (0.5 * biases.z))), _3380, (_3380 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3343 >> 18);\n    return _3347;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2447 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2451;\n    if (conv.x < 0.5)\n    {\n        _2451 = _2447;\n    }\n    else\n    {\n        _2451 = (conv.y * conv.z) / (conv.z - (_2447 * (conv.z - conv.y)));\n    }\n    return _2451;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _605, thread float4& gl_FragCoord)\n{\n    float _2349;\n    if (gl_FragCoord.x >= _605.fa_stereo_px.x)\n    {\n        _2349 = _605.fa_stereo_px.x;\n    }\n    else\n    {\n        _2349 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2349, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _605, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2400, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2497 = fa_shadow_noise(_605, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2503 = float2(cos(_2497), sin(_2497));\n    float2 dir = _2503;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2512;\n        if (k < 0.0)\n        {\n            _2512 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2512 = k;\n        }\n        float _2535 = fast::clamp((_2512 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2553 = sqrt((float(i) + 0.5) * 0.0625) * _2535;\n            float2 param_3 = uv + (dir * (_2400.fa_shadow_bias.zw * _2553));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2567 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2567 < (zr - (_2553 * plane)))\n            {\n                sum += _2567;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2595 = sum / cnt;\n        float _2605;\n        if (k < 0.0)\n        {\n            _2605 = (-k) / fast::max(_2595, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2605 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2595, 0.0) * unit) * _2605) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2503;\n    }\n    float lit = 0.0;\n    int _2639 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2639; i_1++)\n    {\n        float _2658 = sqrt((float(i_1) + 0.5) / float(_2639)) * radius;\n        float2 param_7 = uv + (dir * (_2400.fa_shadow_bias.zw * _2658));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2658 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2639);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2400, texture2d<float> fa_shadow_tex)\n{\n    bool _3501 = _605.fa_pbr.z < 0.5;\n    bool _3508;\n    if (!_3501)\n    {\n        _3508 = _2400.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3508 = _3501;\n    }\n    if (_3508)\n    {\n        return 1.0;\n    }\n    int param = (int(_2400.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3521 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3522 = _3521.x;\n    if (_3522 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3531 = int(_3522 + 0.5);\n    int param_1 = _3531;\n    float4 _3535 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3531 + 1;\n    float4 _3540 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3543 = _3535.y;\n    if (_3543 > 0.0)\n    {\n        float _3560 = 1.0 - smoothstep(0.75 * _3543, _3543, length(world - _2400.fa_shadow_eye.xyz));\n        fade = _3560;\n        if (_3560 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3568 = _3535.x;\n    bool _3569 = _3568 > 2.5;\n    int face = 0;\n    bool _3573 = _3568 > 3.5;\n    bool _3585;\n    if (!_3573)\n    {\n        bool _3578 = !_3569;\n        bool _3584;\n        if (_3578)\n        {\n            _3584 = _3568 > 1.5;\n        }\n        else\n        {\n            _3584 = _3578;\n        }\n        _3585 = _3584;\n    }\n    else\n    {\n        _3585 = _3573;\n    }\n    if (_3585)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3599 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3605 = sqrt(1.0 - (_3599 * _3599));\n    int _3610 = int(_3535.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3569)\n    {\n        int param_4 = _3531 + 2;\n        float4 _3629 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3531 + 3) + face;\n        float4 _3636 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3636.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3647 = world - lpos;\n        float3 axis;\n        if (_3573)\n        {\n            int param_6 = face;\n            float3 param_7 = _3647;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3605;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3531 + 4;\n            float3 _3677 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3531 + 5;\n            float3 _3683 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3531 + 6;\n            float3 _3689 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3647, _3677), dot(_3647, _3683), dot(_3647, _3689));\n            float3 _3709 = float3(dot(n, _3677), dot(n, _3683), dot(n, _3689));\n            axis = _3709;\n            dq = _3709 * _3605;\n        }\n        planes = _3629.xy;\n        bool _3719 = q.z < _3629.x;\n        bool _3728;\n        if (!_3719)\n        {\n            _3728 = q.z > planes.y;\n        }\n        else\n        {\n            _3728 = _3719;\n        }\n        bool _3741;\n        if (!_3728)\n        {\n            _3741 = abs(q.x) > (_3629.w * q.z);\n        }\n        else\n        {\n            _3741 = _3728;\n        }\n        bool _3754;\n        if (!_3741)\n        {\n            _3754 = abs(q.y) > (_3629.w * q.z);\n        }\n        else\n        {\n            _3754 = _3741;\n        }\n        if (_3754)\n        {\n            return 1.0;\n        }\n        float _3761 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3540.xy, fast::min(sqrt(1.0 - (_3761 * _3761)) / fast::max(abs(dot(n, _3647)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3636.xy, _3629.w, 0.0);\n        int _3834 = clamp(int(floor(log2(fast::max(fast::max((_2400.fa_vsm_sel.x * dot(world - _2400.fa_shadow_eye.xyz, _2400.fa_shadow_fwd.xyz)) + _2400.fa_vsm_sel.y, 0.0) / fast::max(_3629.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3540.z)), int(_3636.z + 0.5), 5);\n        own = _3834;\n        bool _3839 = (_3610 == 2) && (_3834 < 5);\n        wide = _3839;\n        tries = _3839 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3848 = (_3531 + 2) + (face * 6);\n        int param_15 = _3848;\n        int param_16 = _3848 + 1;\n        int param_17 = _3848 + 3;\n        float4 _3862 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3848 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3848 + 5;\n        float4 _3871 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _3883 = _3871.x * fast::max(dot(_3862, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3900 = fast::clamp(dot(n, _3862.xyz), -1.0, 1.0);\n        float _3919 = fast::min(sqrt(1.0 - (_3900 * _3900)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3862, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3922 = _3540.y;\n        float _3924;\n        if (_3922 > 0.0)\n        {\n            _3924 = _3922;\n        }\n        else\n        {\n            _3924 = 1.5 * _3883;\n        }\n        float4 _3944 = float4(world + (n * (_3924 * _3605)), 1.0);\n        float _3948 = dot(_3862, _3944);\n        if (_3948 < _3871.y)\n        {\n            return 1.0;\n        }\n        float2 _3965 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _3944), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _3944)) / float2(_3948);\n        uv = _3965;\n        bool _3970 = _3965.x < rect.x;\n        bool _3979;\n        if (!_3970)\n        {\n            _3979 = uv.x > rect.z;\n        }\n        else\n        {\n            _3979 = _3970;\n        }\n        bool _3988;\n        if (!_3979)\n        {\n            _3988 = uv.y < rect.y;\n        }\n        else\n        {\n            _3988 = _3979;\n        }\n        bool _3997;\n        if (!_3988)\n        {\n            _3997 = uv.y > rect.w;\n        }\n        else\n        {\n            _3997 = _3988;\n        }\n        if (_3997)\n        {\n            return 1.0;\n        }\n        float _4003 = _3540.x;\n        float _4005;\n        if (_4003 > 0.0)\n        {\n            _4005 = _4003;\n        }\n        else\n        {\n            _4005 = 1.5 * _3883;\n        }\n        z = float4(_3948 - (_4005 * (1.0 + (0.5 * _3919))), _3883, (_3883 * fast::min(_3919, 3.0)) * 0.5, 0.0);\n        planes = _3871.yz;\n    }\n    float s = -1.0;\n    int _4045;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4077;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3569)\n        {\n            if (wide)\n            {\n                _4045 = min((own + 2), 5);\n            }\n            else\n            {\n                _4045 = own;\n            }\n            int param_20 = _4045;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4066 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2400);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4066;\n            if (_4066 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4077 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4077 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3610;\n        float param_37 = _3535.w;\n        float param_38 = _4077;\n        float _4120 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _605, fa_shadow_smp, gl_FragCoord, _2400, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4120 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4120;\n        if (_3569)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4140;\n    if (s < 0.0)\n    {\n        _4140 = 1.0;\n    }\n    else\n    {\n        _4140 = mix(1.0, s, fade);\n    }\n    return _4140;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2400, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5078 = _605.fa_ct_b.w > 0.5;\n    bool _5084;\n    if (_5078)\n    {\n        _5084 = _605.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5084 = _5078;\n    }\n    bool _5090;\n    if (_5084)\n    {\n        _5090 = _2400.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5090 = _5084;\n    }\n    if (_5090)\n    {\n        int param = (int(_2400.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5102 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5103 = _5102.z;\n        if (_5103 > 0.5)\n        {\n            traced = true;\n            float _5116 = dot(_605.fa_ct_fwd.xyz, world) + _605.fa_ct_fwd.w;\n            float _5122 = ((0.00200000009499490261077880859375 * _5116) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5128 = float4(world, 1.0);\n            float _5133 = dot(_605.fa_ct_vpw, _5128);\n            if (_5133 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5150 = float2(dot(_605.fa_ct_vpx, _5128), dot(_605.fa_ct_vpy, _5128)) / float2(_5133);\n                float _5155 = (_5150.x * 0.5) + 0.5;\n                float _5159;\n                if (_605.fa_ct_a.y > 0.5)\n                {\n                    _5159 = (_5150.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5159 = 0.5 - (_5150.y * 0.5);\n                }\n                bool _5175 = _5155 >= 0.0;\n                bool _5181;\n                if (_5175)\n                {\n                    _5181 = _5155 < 1.0;\n                }\n                else\n                {\n                    _5181 = _5175;\n                }\n                bool _5187;\n                if (_5181)\n                {\n                    _5187 = _5159 >= 0.0;\n                }\n                else\n                {\n                    _5187 = _5181;\n                }\n                bool _5193;\n                if (_5187)\n                {\n                    _5193 = _5159 < 1.0;\n                }\n                else\n                {\n                    _5193 = _5187;\n                }\n                if (_5193)\n                {\n                    int2 _5200 = int2(_605.fa_ct_a.zw);\n                    int2 _5211 = clamp(int2(float2(_5155, _5159) * _605.fa_ct_a.zw), int2(0), _5200 - int2(1));\n                    bool _5214 = _5103 < 1.5;\n                    float _5215;\n                    if (_5214)\n                    {\n                        _5215 = 1.0;\n                    }\n                    else\n                    {\n                        _5215 = (_5103 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5229 = fa_screen_tex.read(uint2(_5211), 0);\n                    bool _5232 = _5229.w > 0.5;\n                    bool _5242;\n                    if (_5232)\n                    {\n                        _5242 = abs(_5116 - _5229.x) <= _5122;\n                    }\n                    else\n                    {\n                        _5242 = _5232;\n                    }\n                    if (_5242)\n                    {\n                        best = mod(floor(_5229.z / _5215), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5211;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5211 + int2(-1);\n                        int2 param_2 = _5200;\n                        float param_3 = _5116;\n                        float param_4 = _5122;\n                        float param_5 = _5215;\n                        float param_6 = best;\n                        float _5267 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5267;\n                        int2 param_7 = _5211 + int2(0, -1);\n                        int2 param_8 = _5200;\n                        float param_9 = _5116;\n                        float param_10 = _5122;\n                        float param_11 = _5215;\n                        float param_12 = _5267;\n                        float _5282 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5282;\n                        int2 param_13 = _5211 + int2(1, -1);\n                        int2 param_14 = _5200;\n                        float param_15 = _5116;\n                        float param_16 = _5122;\n                        float param_17 = _5215;\n                        float param_18 = _5282;\n                        float _5297 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5297;\n                        int2 param_19 = _5211 + int2(-1, 0);\n                        int2 param_20 = _5200;\n                        float param_21 = _5116;\n                        float param_22 = _5122;\n                        float param_23 = _5215;\n                        float param_24 = _5297;\n                        float _5312 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5312;\n                        int2 param_25 = _5211 + int2(1, 0);\n                        int2 param_26 = _5200;\n                        float param_27 = _5116;\n                        float param_28 = _5122;\n                        float param_29 = _5215;\n                        float param_30 = _5312;\n                        float _5327 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5327;\n                        int2 param_31 = _5211 + int2(-1, 1);\n                        int2 param_32 = _5200;\n                        float param_33 = _5116;\n                        float param_34 = _5122;\n                        float param_35 = _5215;\n                        float param_36 = _5327;\n                        float _5342 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5342;\n                        int2 param_37 = _5211 + int2(0, 1);\n                        int2 param_38 = _5200;\n                        float param_39 = _5116;\n                        float param_40 = _5122;\n                        float param_41 = _5215;\n                        float param_42 = _5342;\n                        float _5357 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5357;\n                        int2 param_43 = _5211 + int2(1);\n                        int2 param_44 = _5200;\n                        float param_45 = _5116;\n                        float param_46 = _5122;\n                        float param_47 = _5215;\n                        float param_48 = _5357;\n                        float _5372 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5372;\n                    }\n                    if ((_605.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5391 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5200.x, 0))), 0);\n                        float _5395;\n                        if (_5214)\n                        {\n                            _5395 = _5391.y;\n                        }\n                        else\n                        {\n                            float _5403;\n                            if (_5103 < 2.5)\n                            {\n                                _5403 = _5391.z;\n                            }\n                            else\n                            {\n                                _5403 = _5391.w;\n                            }\n                            _5395 = _5403;\n                        }\n                        if (_5395 < 16777214.0)\n                        {\n                            float param_49 = _5395;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5422 = !traced;\n    bool _5429;\n    if (!_5422)\n    {\n        _5429 = _605.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5429 = _5422;\n    }\n    if (_5429)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5442 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _605, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2400, fa_shadow_tex);\n        m = _5442;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2400)\n{\n    float _2388;\n    if (i == 0)\n    {\n        _2388 = _2400.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2406;\n        if (i == 1)\n        {\n            _2406 = _2400.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2414;\n            if (i == 2)\n            {\n                _2414 = _2400.fa_shadow_split.z;\n            }\n            else\n            {\n                _2414 = _2400.fa_shadow_split.w;\n            }\n            _2406 = _2414;\n        }\n        _2388 = _2406;\n    }\n    return _2388;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2400)\n{\n    float _2704 = fast::max(_2400.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2709 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2715 = sqrt(1.0 - (_2709 * _2709));\n    float _2723 = fast::min(_2715 / fast::max(_2709, 0.20000000298023223876953125), 4.0);\n    float _2728;\n    if (_2400.fa_shadow_bias.y > 0.0)\n    {\n        _2728 = _2400.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2728 = 1.5 * _2400.fa_shadow_info[ci].x;\n    }\n    float4 _2753 = _2400.fa_shadow_mat[ci] * float4(world + (n * (_2728 * _2715)), 1.0);\n    rect = _2400.fa_shadow_rect[ci];\n    uv = _2753.xy;\n    z = float4(0.0);\n    float _2761 = _2753.x;\n    bool _2764 = _2761 < rect.x;\n    bool _2773;\n    if (!_2764)\n    {\n        _2773 = _2761 > rect.z;\n    }\n    else\n    {\n        _2773 = _2764;\n    }\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2753.y < rect.y;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    bool _2791;\n    if (!_2782)\n    {\n        _2791 = _2753.y > rect.w;\n    }\n    else\n    {\n        _2791 = _2782;\n    }\n    bool _2798;\n    if (!_2791)\n    {\n        _2798 = _2753.z > 1.0;\n    }\n    else\n    {\n        _2798 = _2791;\n    }\n    if (_2798)\n    {\n        return false;\n    }\n    float _2807;\n    if (_2400.fa_shadow_bias.x > 0.0)\n    {\n        _2807 = _2400.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2807 = 1.5 * _2400.fa_shadow_info[ci].x;\n    }\n    z = float4(_2753.z - ((_2807 * (1.0 + (0.5 * _2723))) / _2704), _2400.fa_shadow_info[ci].x, _2704, ((_2400.fa_shadow_info[ci].x * fast::min(_2723, 3.0)) * 0.5) / _2704);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2400)\n{\n    int param = (int(_2400.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2400)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _2857 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2400);\n    int _2860 = entry & 3;\n    float _2863;\n    if (_2860 == 0)\n    {\n        _2863 = _2857.x;\n    }\n    else\n    {\n        float _2871;\n        if (_2860 == 1)\n        {\n            _2871 = _2857.y;\n        }\n        else\n        {\n            float _2879;\n            if (_2860 == 2)\n            {\n                _2879 = _2857.z;\n            }\n            else\n            {\n                _2879 = _2857.w;\n            }\n            _2871 = _2879;\n        }\n        _2863 = _2871;\n    }\n    return _2863;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2400)\n{\n    float _2906 = 0.125 * exp2(float(level0));\n    float _2912 = exp2(float(got - level0));\n    float _2935 = _2906 * _2912;\n    return float4(_2400.fa_vsm_win[got].xy + (floor((page + floor(((_2400.fa_vsm_win[level0].xy - _2400.fa_vsm_win[got].xy) / float2(_2906)) + float2(0.5))) / float2(_2912)) * _2935), _2935, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2400)\n{\n    float _2954 = 0.125 * exp2(float(level0));\n    float2 _2963 = floor((at - _2400.fa_vsm_win[level0].xy) / float2(_2954));\n    float _2965 = _2963.x;\n    bool _2966 = _2965 < 0.0;\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2963.y < 0.0;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    bool _2980;\n    if (!_2973)\n    {\n        _2980 = _2965 >= 64.0;\n    }\n    else\n    {\n        _2980 = _2973;\n    }\n    bool _2987;\n    if (!_2980)\n    {\n        _2987 = _2963.y >= 64.0;\n    }\n    else\n    {\n        _2987 = _2980;\n    }\n    if (_2987)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3003 = (int2(_2400.fa_vsm_win[level0].zw + float2(0.5)) + int2(_2963)) & int2(63);\n    int param = level0;\n    int param_1 = (_3003.y * 64) + _3003.x;\n    float _3015 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2400);\n    if (_3015 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3027 = (int(_3015 + 0.5) >> 14) & 15;\n    if (_3027 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3027;\n        float2 param_4 = _2963;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2400).xyz, _3015);\n    }\n    return float4(_2400.fa_vsm_win[level0].xy + (_2963 * _2954), _2954, _3015);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2400)\n{\n    int _3064 = int(found.w + 0.5);\n    int _3072 = (_3064 & 16383) - 1;\n    int _3078 = int(_2400.fa_vsm_az.w + 0.5);\n    float _3082 = found.z * 0.0078125;\n    float _3087;\n    if (_2400.fa_shadow_bias.y > 0.0)\n    {\n        _3087 = _2400.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3087 = found.z * 0.01171875;\n    }\n    float _3100 = _3087 * b.z;\n    int _3126 = _3072 / _3078;\n    float2 _3137 = float2(float(_3072 - (_3126 * _3078)), float(_3126)) * 136.0;\n    uv = ((_3137 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3100)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2400.fa_vsm_atlas.xy;\n    rect = float4((_3137 + float2(0.5)) / _2400.fa_vsm_atlas.xy, (_3137 + float2(135.5)) / _2400.fa_vsm_atlas.xy);\n    float _3171 = fast::max(_2400.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3176;\n    if (_2400.fa_shadow_bias.x > 0.0)\n    {\n        _3176 = _2400.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3176 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3100)) - _2400.fa_vsm_ax.w) * _2400.fa_vsm_ay.w, 0.0, 1.0) - ((_3176 * (1.0 + (0.5 * b.w))) / _3171), _3082, _3171, ((_3082 * fast::min(b.w, 3.0)) * 0.5) / _3171);\n    fa_vsm_fresh = float(_3064 >> 18);\n    return (_3064 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2400, texture2d<float> fa_shadow_tex)\n{\n    if (_605.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4160 = int(_2400.fa_shadow_cfg.x + 0.5);\n    if (_4160 < 1)\n    {\n        return 1.0;\n    }\n    bool _4169 = _2400.fa_shadow_lcfg.y > 0.5;\n    float _4179 = dot(world - _2400.fa_shadow_eye.xyz, _2400.fa_shadow_fwd.xyz);\n    float _4182;\n    if (_4169)\n    {\n        _4182 = _2400.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4160 - 1;\n        _4182 = fa_shadow_split_at(param, _2400);\n    }\n    if (_4179 > _4182)\n    {\n        return 1.0;\n    }\n    int _4204 = int(_2400.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4169)\n    {\n        int _4221 = int(_2400.fa_vsm_sel.w + 0.5);\n        float _4236 = log2(fast::max(((_2400.fa_vsm_sel.x * _4179) + _2400.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2400.fa_vsm_sel.z;\n        int _4241 = clamp(int(floor(_4236)), 0, _4221);\n        own = _4241;\n        if (((_2400.fa_shadow_cfg.y > 0.0) && (_4236 > 0.0)) && (_4241 < _4221))\n        {\n            t = fast::clamp((fract(_4236) - (1.0 - _2400.fa_shadow_cfg.y)) / _2400.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4266 = (_4204 == 2) && (own < _4221);\n        wide = _4266;\n        int _4268;\n        if (_4266)\n        {\n            _4268 = min((own + 2), _4221);\n        }\n        else\n        {\n            _4268 = own;\n        }\n        m = _4268;\n        end = _4221 + 1;\n        tries = _4221 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4284 = _4160 > 1;\n        bool _4291;\n        if (_4284)\n        {\n            _4291 = _4179 > _2400.fa_shadow_split.x;\n        }\n        else\n        {\n            _4291 = _4284;\n        }\n        if (_4291)\n        {\n            m = 1;\n        }\n        bool _4295 = _4160 > 2;\n        bool _4302;\n        if (_4295)\n        {\n            _4302 = _4179 > _2400.fa_shadow_split.y;\n        }\n        else\n        {\n            _4302 = _4295;\n        }\n        if (_4302)\n        {\n            m = 2;\n        }\n        bool _4306 = _4160 > 3;\n        bool _4313;\n        if (_4306)\n        {\n            _4313 = _4179 > _2400.fa_shadow_split.z;\n        }\n        else\n        {\n            _4313 = _4306;\n        }\n        if (_4313)\n        {\n            m = 3;\n        }\n        int _4317 = min(_4160, 4);\n        end = _4317;\n        tries = _4317;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4169)\n    {\n        pa = float4(dot(world, _2400.fa_vsm_ax.xyz), dot(world, _2400.fa_vsm_ay.xyz), dot(n, _2400.fa_vsm_ax.xyz), dot(n, _2400.fa_vsm_ay.xyz));\n        float _4353 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4359 = sqrt(1.0 - (_4353 * _4353));\n        pb = float4(dot(world, _2400.fa_vsm_az.xyz), dot(n, _2400.fa_vsm_az.xyz), _4359, fast::min(_4359 / fast::max(_4353, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4452;\n    int _4523;\n    float _4551;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4169)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4406 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2400);\n            float _4408 = _4406.w;\n            bool _4409 = _4408 >= 0.0;\n            has = _4409;\n            none = (_4408 > (-1.5)) && (!_4409);\n            if (_4409)\n            {\n                float4 param_3 = _4406;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4429 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2400);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4429;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4445 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2400);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4445;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4452 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4452 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4204;\n            float param_25 = _2400.fa_shadow_cfg.w;\n            float param_26 = _4452;\n            float _4494 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _605, fa_shadow_smp, gl_FragCoord, _2400, fa_shadow_tex);\n            v = _4494;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4523 = end;\n            }\n            else\n            {\n                _4523 = m + 1;\n            }\n            m = _4523;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4169)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2400.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4551 = fa_shadow_split_at(param_27, _2400);\n                }\n                else\n                {\n                    _4551 = _2400.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4570 = _2400.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2400) - _4551, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4179 - (fa_shadow_split_at(param_29, _2400) - _4570)) / _4570, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4169)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4169)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4619 = fast::max(_2400.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2400.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4179 - (_2400.fa_shadow_split.x - _4619)) / _4619, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4640;\n        if ((found + 1) < _4160)\n        {\n            _4640 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4640 = 1.0;\n        }\n        s = mix(s, _4640, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2400, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _4829 = _605.fa_ct_b.y > 0.5;\n    bool _4835;\n    if (_4829)\n    {\n        _4835 = _605.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4835 = _4829;\n    }\n    if (_4835)\n    {\n        float _4849 = dot(_605.fa_ct_fwd.xyz, fa_world_pos) + _605.fa_ct_fwd.w;\n        float4 _4857 = float4(fa_world_pos, 1.0);\n        float _4863 = dot(_605.fa_ct_vpw, _4857);\n        if (_4863 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4882 = float2(dot(_605.fa_ct_vpx, _4857), dot(_605.fa_ct_vpy, _4857)) / float2(_4863);\n            float _4887 = (_4882.x * 0.5) + 0.5;\n            float _4891;\n            if (_605.fa_ct_a.y > 0.5)\n            {\n                _4891 = (_4882.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4891 = 0.5 - (_4882.y * 0.5);\n            }\n            bool _4907 = _4887 >= 0.0;\n            bool _4913;\n            if (_4907)\n            {\n                _4913 = _4887 < 1.0;\n            }\n            else\n            {\n                _4913 = _4907;\n            }\n            bool _4919;\n            if (_4913)\n            {\n                _4919 = _4891 >= 0.0;\n            }\n            else\n            {\n                _4919 = _4913;\n            }\n            bool _4925;\n            if (_4919)\n            {\n                _4925 = _4891 < 1.0;\n            }\n            else\n            {\n                _4925 = _4919;\n            }\n            if (_4925)\n            {\n                int2 _4941 = clamp(int2(float2(_4887, _4891) * _605.fa_ct_a.zw), int2(0), int2(_605.fa_ct_a.zw) - int2(1));\n                float4 _4949 = fa_screen_tex.read(uint2(_4941), 0);\n                bool _4952 = _4949.w > 0.5;\n                bool _4968;\n                if (_4952)\n                {\n                    _4968 = abs(_4849 - _4949.x) <= (((0.00200000009499490261077880859375 * _4849) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4968 = _4952;\n                }\n                if (_4968)\n                {\n                    rt_hit = true;\n                    rt_vis = _4949.y;\n                    if (_605.fa_ct_b.y > 1.5)\n                    {\n                        float4 _4988 = fa_screen_tex.read(uint2((_4941 + int2(int(_605.fa_ct_a.z), 0))), 0);\n                        float _4989 = _4988.x;\n                        if (_4989 < 16777214.0)\n                        {\n                            float param = _4989;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5002 = _605.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5002)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5015 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _605, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2400, fa_shadow_tex);\n        sun = _5015;\n    }\n    if (rt_hit)\n    {\n        float _5020;\n        if (_5002)\n        {\n            _5020 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5020 = rt_vis;\n        }\n        return _5020;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2400, texture2d<float> fa_screen_tex)\n{\n    bool _5814 = _605.fa_ct_a.x < 0.5;\n    bool _5821;\n    if (!_5814)\n    {\n        _5821 = _2400.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5821 = _5814;\n    }\n    if (_5821)\n    {\n        return 1.0;\n    }\n    int param = (int(_2400.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5834 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5835 = _5834.y;\n    float len = _5835;\n    if (_5835 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5845 = _605.fa_stereo_px.x > 0.0;\n    bool _5853;\n    if (_5845)\n    {\n        _5853 = gl_FragCoord.x >= _605.fa_stereo_px.x;\n    }\n    else\n    {\n        _5853 = _5845;\n    }\n    float4 _5854;\n    if (_5853)\n    {\n        _5854 = _605.fa_camera_pos_r;\n    }\n    else\n    {\n        _5854 = _605.fa_camera_pos;\n    }\n    float _5865 = length(world - _5854.xyz);\n    float _5874 = 1.0 - smoothstep(0.5 * _605.fa_ct_b.x, _605.fa_ct_b.x, _5865);\n    if (_5874 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5880 = len;\n    float _5883 = fast::min(_5880, 0.89999997615814208984375 * dist);\n    len = _5883;\n    float _5889 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5865);\n    float _5894 = _5889 + (0.5 * _5883);\n    float3 _5900 = world + (gn * _5889);\n    float _5902 = fa_shadow_noise(_605, gl_FragCoord);\n    float occ = 0.0;\n    float _5963;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5917 = (float(k) + _5902) * 0.083333335816860198974609375;\n        float3 _5925 = _5900 + (l * (_5917 * len));\n        float4 _5931 = float4(_5925, 1.0);\n        float _5936 = dot(_605.fa_ct_vpw, _5931);\n        if (_5936 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5954 = float2(dot(_605.fa_ct_vpx, _5931), dot(_605.fa_ct_vpy, _5931)) / float2(_5936);\n        float _5958 = _5954.x * 0.5;\n        float _5959 = _5958 + 0.5;\n        if (_605.fa_ct_a.y > 0.5)\n        {\n            _5963 = (_5954.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5963 = 0.5 - (_5954.y * 0.5);\n        }\n        bool _5979 = _5959 < 0.0;\n        bool _5986;\n        if (!_5979)\n        {\n            _5986 = _5959 >= 1.0;\n        }\n        else\n        {\n            _5986 = _5979;\n        }\n        bool _5993;\n        if (!_5986)\n        {\n            _5993 = _5963 < 0.0;\n        }\n        else\n        {\n            _5993 = _5986;\n        }\n        bool _6000;\n        if (!_5993)\n        {\n            _6000 = _5963 >= 1.0;\n        }\n        else\n        {\n            _6000 = _5993;\n        }\n        if (_6000)\n        {\n            break;\n        }\n        float4 _6024 = fa_screen_tex.read(uint2(clamp(int2(float2(_5959, _5963) * _605.fa_ct_a.zw), int2(0), int2(_605.fa_ct_a.zw) - int2(1))), 0);\n        if (_6024.w < 0.5)\n        {\n            continue;\n        }\n        float _6042 = (dot(_605.fa_ct_fwd.xyz, _5925) + _605.fa_ct_fwd.w) - _6024.x;\n        if ((_6042 > _5889) && (_6042 < _5894))\n        {\n            occ = fast::max(occ, (1.0 - (_5917 * _5917)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5959, 0.5 - _5958), fast::min(_5963, 1.0 - _5963))));\n        }\n    }\n    return 1.0 - (occ * _5874);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_shadow(thread const int& n, thread const SurfaceInput& i, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2400, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _6265 = n < 0;\n    bool _6272;\n    if (!_6265)\n    {\n        _6272 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _6272 = _6265;\n    }\n    if (_6272)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _6279 = fa_cl_light(param, _605, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _6294 = fast::normalize(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz);\n        l = _6294;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _6294;\n        float _6300 = fa_shadow_factor(param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, _605, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2400, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        sh = _6300 * dot(fa_rt_tint, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n    }\n    else\n    {\n        if (_6279 < fa_cl_ndir)\n        {\n            int param_4 = _6279;\n            int param_5 = fa_light_base(param_4, _605);\n            l = fast::normalize(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp).xyz);\n        }\n        else\n        {\n            int param_6 = _6279;\n            int param_7 = fa_light_base(param_6, _605);\n            float3 _6329 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp).xyz;\n            float3 _6334 = _6329 - i.world_pos;\n            float _6336 = length(_6334);\n            dist = _6336;\n            float3 _6341 = _6334 / float3(fast::max(_6336, 9.9999997473787516355514526367188e-05));\n            l = _6341;\n            int param_8 = _6279;\n            float3 param_9 = _6329;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _6341;\n            float _6354 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _605, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2400, fa_shadow_tex, fa_screen_tex);\n            sh = _6354 * dot(fa_rt_tint, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n        }\n    }\n    if (_605.fa_ct_a.x > 0.5)\n    {\n        int param_13 = _6279;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17, _605, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2400, fa_screen_tex);\n    }\n    return sh;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _605, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_605.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5548 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5548;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _605)\n{\n    return 1.0 + (3.0 * fast::clamp(_605.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _605, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5664 = (1.0 - _605.fa_rpa_tile.w) - _605.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _5669 = _605.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_5664 > 0.0005000000237487256526947021484375)\n    {\n        if (_5669)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _605.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _605, fa_env_smp, fa_probe_atlas) * _5664;\n            }\n        }\n        else\n        {\n            amb = _605.fa_ambient.xyz * _5664;\n        }\n    }\n    bool _5720 = _605.fa_rpa_tile.w > 0.0;\n    if (_5720)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _605.fa_rpa_tile.xy;\n            float param_4 = _605.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _605, fa_env_smp, fa_probe_atlas) * _605.fa_rpa_tile.w);\n        }\n    }\n    bool _5751 = _605.fa_rpb_tile.w > 0.0;\n    if (_5751)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _605.fa_rpb_tile.xy;\n            float param_7 = _605.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _605, fa_env_smp, fa_probe_atlas) * _605.fa_rpb_tile.w);\n        }\n    }\n    if ((_5669 || _5720) || _5751)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_605);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lighting(thread const SurfaceInput& i, thread const Surface& s, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, constant fa_mesh_fs_params& _605, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2400, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, texture2d<float> fa_probe_atlas, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local, constant fa_material& _6458)\n{\n    float3 _6451 = fast::normalize(s.normal);\n    float3 param = _6458.shadeColor.xyz;\n    float3 _6472 = (fa_param_color(param, _605) * toonShade) * mix(float3(1.0), s.albedo, float3(_6458.shadeFromBase));\n    float _6477 = fast::clamp(_6458.shadingToony, 0.0, 0.999000012874603271484375);\n    float3 lit = float3(0.0);\n    float3 direct = float3(0.0);\n    int _6481 = fa_light_count(fa_cl_ndir, fa_cl_local);\n    float3 _6533;\n    for (int k = 0; k < _6481; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6496 = fa_light_unshadowed(param_1, param_2, fa_pv_cover, _605, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _6512 = fast::clamp((((dot(_6451, _6496.direction) + _6458.shadingShift) + 1.0) - _6477) / (2.0 - (2.0 * _6477)), 0.0, 1.0);\n        float band = _6512;\n        if (_6512 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6521 = fa_light_shadow(param_3, param_4, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _605, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2400, fa_shadow_tex, fa_world_pos, fa_screen_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n            band *= _6521;\n        }\n        direct += (_6496.color * band);\n        if (_6496.type == 0)\n        {\n            _6533 = mix(_6472, s.albedo, float3(band));\n        }\n        else\n        {\n            _6533 = s.albedo * band;\n        }\n        lit += (_6533 * _6496.color);\n    }\n    float3 param_5 = _6451;\n    float3 param_6 = float3(0.0, 1.0, 0.0);\n    float3 param_7 = float3(0.0, -1.0, 0.0);\n    float3 _6573 = mix(fa_ambient_light(param_5, _605, fa_env_smp, fa_probe_atlas), (fa_ambient_light(param_6, _605, fa_env_smp, fa_probe_atlas) + fa_ambient_light(param_7, _605, fa_env_smp, fa_probe_atlas)) * 0.5, float3(_6458.ambientFlat)) * s.occlusion;\n    float3 param_8 = _6458.matcapColor.xyz;\n    float3 param_9 = _6458.rimColor.xyz;\n    return (lit + (_6573 * s.albedo)) + (((fa_param_color(param_8, _605) * toonMatcap) + (fa_param_color(param_9, _605) * powr(fast::clamp((1.0 - dot(_6451, i.view_dir)) + _6458.rimLift, 0.0, 1.0), fast::max(_6458.rimPower, 0.001000000047497451305389404296875)))) * (toonRim * mix(float3(1.0), direct + _6573, float3(_6458.rimLighting))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2400)\n{\n    if (_2400.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2400.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4684 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4687;\n            if (_4684 == 0)\n            {\n                _4687 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4695;\n                if (_4684 == 1)\n                {\n                    _4695 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4703;\n                    if (_4684 == 2)\n                    {\n                        _4703 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4711;\n                        if (_4684 == 3)\n                        {\n                            _4711 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4711 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4684 == 4));\n                        }\n                        _4703 = _4711;\n                    }\n                    _4695 = _4703;\n                }\n                _4687 = _4695;\n            }\n            paint = mix(_4687, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4742 = int(_2400.fa_shadow_cfg.x + 0.5);\n    float _4752 = dot(world - _2400.fa_shadow_eye.xyz, _2400.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4755 = _4742 > 0;\n    bool _4764;\n    if (_4755)\n    {\n        int param = _4742 - 1;\n        _4764 = _4752 <= fa_shadow_split_at(param, _2400);\n    }\n    else\n    {\n        _4764 = _4755;\n    }\n    if (_4764)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4768 = _4742 > 1;\n        bool _4775;\n        if (_4768)\n        {\n            _4775 = _4752 > _2400.fa_shadow_split.x;\n        }\n        else\n        {\n            _4775 = _4768;\n        }\n        if (_4775)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4779 = _4742 > 2;\n        bool _4786;\n        if (_4779)\n        {\n            _4786 = _4752 > _2400.fa_shadow_split.y;\n        }\n        else\n        {\n            _4786 = _4779;\n        }\n        if (_4786)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4790 = _4742 > 3;\n        bool _4797;\n        if (_4790)\n        {\n            _4797 = _4752 > _2400.fa_shadow_split.z;\n        }\n        else\n        {\n            _4797 = _4790;\n        }\n        if (_4797)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _605)\n{\n    if (_605.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _9911 = int(fa_pv_info.x + 0.5);\n    float3 _9915;\n    if (_9911 == 0)\n    {\n        _9915 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _9922;\n        if (_9911 == 1)\n        {\n            _9922 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _9922 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_9911 == 2));\n        }\n        _9915 = _9922;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _9915 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _7079 = int2(frag) & int2(3);\n    int _7082 = _7079.x;\n    int _7085 = _7079.y;\n    int _7086 = _7085 & 1;\n    int _7099 = _7085 >> 1;\n    return (float((4 * ((2 * ((_7082 & 1) ^ _7086)) + _7086)) + ((2 * ((_7082 >> 1) ^ _7099)) + _7099)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _605, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _7121 = _605.fa_retro.z > 0.5;\n    if (_7121)\n    {\n        float3 param = c;\n        float3 _7126 = fa_linear_to_srgb(param);\n        c = _7126;\n    }\n    float _7131 = exp2(_605.fa_retro.x) - 1.0;\n    float _7136;\n    if (_605.fa_retro.y > 0.5)\n    {\n        float _7146;\n        if (gl_FragCoord.x >= _605.fa_stereo_px.x)\n        {\n            _7146 = _605.fa_stereo_px.x;\n        }\n        else\n        {\n            _7146 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7146, 0.0);\n        _7136 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7136 = 0.5;\n    }\n    c = floor((c * _7131) + float3(_7136)) / float3(_7131);\n    if (_7121)\n    {\n        float3 param_2 = c;\n        float3 _7176 = fa_srgb_to_linear(param_2);\n        c = _7176;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _605 [[buffer(1)]], constant fa_material& _6458 [[buffer(5)]], constant fa_shadows& _2400 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> matcapTex [[texture(6)]], texture2d<float> rimTex [[texture(7)]], texture2d<float> shadeTex [[texture(8)]], texture2d<float> fa_probe_atlas [[texture(9)]], texture2d<float> fa_light_tex [[texture(10)]], texture2d<float> fa_light_atlas [[texture(11)]], texture2d<float> fa_decal_tex [[texture(12)]], texture2d<float> fa_screen_tex [[texture(13)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler matcapTex_smp [[sampler(2)]], sampler rimTex_smp [[sampler(3)]], sampler shadeTex_smp [[sampler(4)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11183 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11183 = -_11183;\n    }\n    float2 param = in.fa_uv;\n    float2 _10642 = fa_retro_uv(param, _605, gl_FragCoord);\n    float4 _11186 = in.fa_vertex_color;\n    bool _10650 = in.fa_vertex_color.w < (-0.5);\n    if (_10650)\n    {\n        _11186 = float4(1.0);\n    }\n    bool _10657 = _605.fa_stereo_px.x > 0.0;\n    bool _10665;\n    if (_10657)\n    {\n        _10665 = gl_FragCoord.x >= _605.fa_stereo_px.x;\n    }\n    else\n    {\n        _10665 = _10657;\n    }\n    float4 _10666;\n    if (_10665)\n    {\n        _10666 = _605.fa_camera_pos_r;\n    }\n    else\n    {\n        _10666 = _605.fa_camera_pos;\n    }\n    float3 _10678 = fast::normalize(_10666.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _605, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11183, in.fa_world_tangent, _10642, _11186, _10678, short(gl_FrontFacing) };\n    Surface _10686 = fa_standard_surface(param_2, _605, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11214 = _10686.albedo;\n    float _11215 = _10686.alpha;\n    float3 _11216 = _10686.normal;\n    float _11217 = _10686.metallic;\n    float _11218 = _10686.roughness;\n    float _11219 = _10686.occlusion;\n    float3 _11220 = _10686.emission;\n    float _11221 = _10686.clearcoat;\n    float _11222 = _10686.clearcoat_roughness;\n    float3 _11223 = _10686.sheen_color;\n    float _11224 = _10686.sheen_roughness;\n    float _11225 = _10686.anisotropy;\n    float _11226 = _10686.anisotropy_rotation;\n    float _11227 = _10686.specular;\n    float _11228 = _10686.ior;\n    float3 _11229 = _10686.specular_color;\n    float _11230 = _10686.transmission;\n    float _11231 = _10686.thickness;\n    float3 _11232 = _10686.attenuation_color;\n    float _11233 = _10686.attenuation_distance;\n    float _11234 = _10686.hair;\n    float _11235 = _10686.hair_shift;\n    float _11236 = _10686.hair_secondary_shift;\n    float3 _11237 = _10686.hair_secondary_color;\n    float _11238 = _10686.hair_wrap;\n    float2 _11239 = _10686.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11183, in.fa_world_tangent, _10642, _11186, _10678, short(gl_FrontFacing) };\n    Surface param_4 = _10686;\n    surface(param_3, param_4, toonShade, toonMatcap, toonRim, _605, shadeTex, shadeTex_smp, matcapTex, matcapTex_smp, rimTex, rimTex_smp);\n    _11214 = param_4.albedo;\n    _11215 = param_4.alpha;\n    _11216 = param_4.normal;\n    _11217 = param_4.metallic;\n    _11218 = param_4.roughness;\n    _11219 = param_4.occlusion;\n    _11220 = param_4.emission;\n    _11221 = param_4.clearcoat;\n    _11222 = param_4.clearcoat_roughness;\n    _11223 = param_4.sheen_color;\n    _11224 = param_4.sheen_roughness;\n    _11225 = param_4.anisotropy;\n    _11226 = param_4.anisotropy_rotation;\n    _11227 = param_4.specular;\n    _11228 = param_4.ior;\n    _11229 = param_4.specular_color;\n    _11230 = param_4.transmission;\n    _11231 = param_4.thickness;\n    _11232 = param_4.attenuation_color;\n    _11233 = param_4.attenuation_distance;\n    _11234 = param_4.hair;\n    _11235 = param_4.hair_shift;\n    _11236 = param_4.hair_secondary_shift;\n    _11237 = param_4.hair_secondary_color;\n    _11238 = param_4.hair_wrap;\n    _11239 = param_4.hair_flow;\n    if (_605.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _11214, _11215, _11216, _11217, _11218, _11219, _11220, _11221, _11222, _11223, _11224, _11225, _11226, _11227, _11228, _11229, _11230, _11231, _11232, _11233, _11234, _11235, _11236, _11237, _11238, _11239 };\n        fa_ground_blend(param_5, param_6, _605, fa_light_tex, fa_shadow_smp, fa_smp, fa_emissive_tex);\n        _11214 = param_6.albedo;\n        _11215 = param_6.alpha;\n        _11216 = param_6.normal;\n        _11217 = param_6.metallic;\n        _11218 = param_6.roughness;\n        _11219 = param_6.occlusion;\n        _11220 = param_6.emission;\n        _11221 = param_6.clearcoat;\n        _11222 = param_6.clearcoat_roughness;\n        _11223 = param_6.sheen_color;\n        _11224 = param_6.sheen_roughness;\n        _11225 = param_6.anisotropy;\n        _11226 = param_6.anisotropy_rotation;\n        _11227 = param_6.specular;\n        _11228 = param_6.ior;\n        _11229 = param_6.specular_color;\n        _11230 = param_6.transmission;\n        _11231 = param_6.thickness;\n        _11232 = param_6.attenuation_color;\n        _11233 = param_6.attenuation_distance;\n        _11234 = param_6.hair;\n        _11235 = param_6.hair_shift;\n        _11236 = param_6.hair_secondary_shift;\n        _11237 = param_6.hair_secondary_color;\n        _11238 = param_6.hair_wrap;\n        _11239 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _11183;\n    float3 param_9 = _11214;\n    float3 param_10 = _11216;\n    fa_apply_decals(param_7, param_8, param_9, param_10, _605, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11214 = param_9;\n    _11216 = param_10;\n    if (_605.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _11214, _11215, _11216, _11217, _11218, _11219, _11220, _11221, _11222, _11223, _11224, _11225, _11226, _11227, _11228, _11229, _11230, _11231, _11232, _11233, _11234, _11235, _11236, _11237, _11238, _11239 };\n        float3 param_12 = _11183;\n        fa_apply_weather(param_11, param_12, fa_footprint, _605, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11214 = param_11.albedo;\n        _11215 = param_11.alpha;\n        _11216 = param_11.normal;\n        _11217 = param_11.metallic;\n        _11218 = param_11.roughness;\n        _11219 = param_11.occlusion;\n        _11220 = param_11.emission;\n        _11221 = param_11.clearcoat;\n        _11222 = param_11.clearcoat_roughness;\n        _11223 = param_11.sheen_color;\n        _11224 = param_11.sheen_roughness;\n        _11225 = param_11.anisotropy;\n        _11226 = param_11.anisotropy_rotation;\n        _11227 = param_11.specular;\n        _11228 = param_11.ior;\n        _11229 = param_11.specular_color;\n        _11230 = param_11.transmission;\n        _11231 = param_11.thickness;\n        _11232 = param_11.attenuation_color;\n        _11233 = param_11.attenuation_distance;\n        _11234 = param_11.hair;\n        _11235 = param_11.hair_shift;\n        _11236 = param_11.hair_secondary_shift;\n        _11237 = param_11.hair_secondary_color;\n        _11238 = param_11.hair_wrap;\n        _11239 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_10650)\n    {\n        float3 _10742;\n        if (_605.fa_retro.z > 0.5)\n        {\n            float3 param_13 = in.fa_vertex_color.xyz;\n            float3 _10748 = fa_srgb_to_linear(param_13);\n            _10742 = _10748;\n        }\n        else\n        {\n            _10742 = in.fa_vertex_color.xyz;\n        }\n        result = _10742;\n    }\n    else\n    {\n        if (_605.fa_emissive.w > 0.5)\n        {\n            result = _11214;\n        }\n        else\n        {\n            float3 _10767 = _11216;\n            float3 _10768 = fast::normalize(_10767);\n            bool _10774 = _605.fa_pv.y > 0.5;\n            bool _10780;\n            if (_10774)\n            {\n                _10780 = in.fa_lm.z <= 0.5;\n            }\n            else\n            {\n                _10780 = _10774;\n            }\n            if (_10780)\n            {\n                float3 param_14 = _10768;\n                float3 param_15 = _10678;\n                fa_pv_apply(param_14, param_15, fa_pv_light, fa_pv_cover, fa_pv_info, _605, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n            }\n            _11216 = _10768;\n            SurfaceInput param_16 = SurfaceInput{ in.fa_world_pos, _11183, in.fa_world_tangent, _10642, _11186, _10678, short(gl_FrontFacing) };\n            Surface param_17 = Surface{ _11214, _11215, _10768, _11217, _11218, _11219, _11220, _11221, _11222, _11223, _11224, _11225, _11226, _11227, _11228, _11229, _11230, _11231, _11232, _11233, _11234, _11235, _11236, _11237, _11238, _11239 };\n            float3 _10795 = lighting(param_16, param_17, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, toonShade, toonMatcap, toonRim, _605, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2400, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, fa_probe_atlas, in.fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local, _6458);\n            result = _10795;\n        }\n    }\n    if (!_10650)\n    {\n        result += _11220;\n    }\n    float3 param_18 = result;\n    float3 param_19 = in.fa_world_pos;\n    float3 _10810 = fa_shadow_debug(param_18, param_19, fa_vsm_level, fa_vsm_fresh, _2400);\n    result = _10810;\n    float3 param_20 = _10810;\n    result = fa_pv_debug(param_20, fa_pv_cover, fa_pv_info, _605);\n    bool _10816 = _605.fa_fog.w > 0.0;\n    bool _10823;\n    if (!_10816)\n    {\n        _10823 = _605.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10823 = _10816;\n    }\n    if (_10823)\n    {\n        bool _10839;\n        if (_10657)\n        {\n            _10839 = gl_FragCoord.x >= _605.fa_stereo_px.x;\n        }\n        else\n        {\n            _10839 = _10657;\n        }\n        float4 _10840;\n        if (_10839)\n        {\n            _10840 = _605.fa_camera_pos_r;\n        }\n        else\n        {\n            _10840 = _605.fa_camera_pos;\n        }\n        float3 _10850 = in.fa_world_pos - _10840.xyz;\n        float _10856 = dot(_10850, _605.fa_fog_c.xyz);\n        bool _10860 = _605.fa_fog_c.w > 0.5;\n        float _10861;\n        if (_10860)\n        {\n            _10861 = _10856;\n        }\n        else\n        {\n            _10861 = length(_10850);\n        }\n        float _10873 = _10861 - _605.fa_fog_b.x;\n        if (_10873 > 0.0)\n        {\n            float _10882 = _605.fa_fog.w * _10873;\n            float tau = _10882 * _10882;\n            if (_605.fa_fog_b.y > 0.0)\n            {\n                float _10898;\n                if (_10860)\n                {\n                    _10898 = in.fa_world_pos.y - (_605.fa_fog_c.y * _10856);\n                }\n                else\n                {\n                    bool _10918;\n                    if (_10657)\n                    {\n                        _10918 = gl_FragCoord.x >= _605.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10918 = _10657;\n                    }\n                    float4 _10919;\n                    if (_10918)\n                    {\n                        _10919 = _605.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10919 = _605.fa_camera_pos;\n                    }\n                    _10898 = _10919.y;\n                }\n                float _10938 = mix(_10898, in.fa_world_pos.y, fast::clamp(_605.fa_fog_b.x / _10861, 0.0, 1.0));\n                float _10942 = in.fa_world_pos.y - _10938;\n                float _10947 = _10938 - _605.fa_fog_b.z;\n                float _10952 = in.fa_world_pos.y - _605.fa_fog_b.z;\n                bool _10955 = _10947 <= 0.0;\n                bool _10956 = !_10955;\n                bool _10962;\n                if (_10956)\n                {\n                    _10962 = _605.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10962 = _10955;\n                }\n                float _10963;\n                if (_10962)\n                {\n                    _10963 = _605.fa_fog_b.y;\n                }\n                else\n                {\n                    _10963 = _605.fa_fog_b.y * exp(-fast::min(_605.fa_fog_b.w * _10947, 80.0));\n                }\n                bool _10990;\n                if (_10956)\n                {\n                    _10990 = _605.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10990 = _10955;\n                }\n                float _10991;\n                if (_10990)\n                {\n                    _10991 = _605.fa_fog_b.y * _10947;\n                }\n                else\n                {\n                    _10991 = (_605.fa_fog_b.y * (1.0 - exp(-fast::min(_605.fa_fog_b.w * _10947, 80.0)))) / _605.fa_fog_b.w;\n                }\n                bool _11016 = _10952 <= 0.0;\n                bool _11023;\n                if (!_11016)\n                {\n                    _11023 = _605.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11023 = _11016;\n                }\n                float _11024;\n                if (_11023)\n                {\n                    _11024 = _605.fa_fog_b.y * _10952;\n                }\n                else\n                {\n                    _11024 = (_605.fa_fog_b.y * (1.0 - exp(-fast::min(_605.fa_fog_b.w * _10952, 80.0)))) / _605.fa_fog_b.w;\n                }\n                float _11051;\n                if (abs(_10942) < 0.001000000047497451305389404296875)\n                {\n                    _11051 = _10963;\n                }\n                else\n                {\n                    _11051 = (_11024 - _10991) / _10942;\n                }\n                tau += (_10873 * fast::max(_11051, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_605.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10861 - _605.fa_retro_b.x) / fast::max(_605.fa_retro_b.y - _605.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _605.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_605.fa_retro.x > 0.0)\n    {\n        float3 param_21 = result;\n        float3 _11121 = fa_retro_depth(param_21, _605, gl_FragCoord);\n        result = _11121;\n    }\n    out.fa_frag_color = float4(result, _11215);\n    return out;\n}\n\n",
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
            "inst_name": "_605",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2400",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6458",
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
            "inst_name": "_605",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2400",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6458",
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
            "inst_name": "_605",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2400",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6458",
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
            "inst_name": "_605",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2400",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6458",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _234, thread float4& gl_FragCoord)\n{\n    float2 _732;\n    if (_234.fa_retro_b.z > 0.5)\n    {\n        _732 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _732 = uv;\n    }\n    return _732;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _284;\n    if (info.x < 0.0)\n    {\n        _284 = (-1.0) - info.x;\n    }\n    else\n    {\n        _284 = info.x;\n    }\n    int _295 = int(_284);\n    int param = _295 + (level0 >> 1);\n    float4 _302 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _307;\n    if ((level0 & 1) == 0)\n    {\n        _307 = _302.xy;\n    }\n    else\n    {\n        _307 = _302.zw;\n    }\n    float2 _326 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _329 = fract(uv);\n    float2 _344 = fast::min(floor((_329 * _326) * float2(0.0078125)), ceil(_326 * float2(0.0078125)) - float2(1.0));\n    int _360 = (int(_307.x) + (int(_344.y) * int(_307.y))) + int(_344.x);\n    int param_1 = (_295 + 8) + (_360 >> 2);\n    float4 _369 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _372 = _360 & 3;\n    float _376;\n    if (_372 == 0)\n    {\n        _376 = _369.x;\n    }\n    else\n    {\n        float _384;\n        if (_372 == 1)\n        {\n            _384 = _369.y;\n        }\n        else\n        {\n            float _392;\n            if (_372 == 2)\n            {\n                _392 = _369.z;\n            }\n            else\n            {\n                _392 = _369.w;\n            }\n            _384 = _392;\n        }\n        _376 = _384;\n    }\n    float _406 = fast::max(_376 - 1.0, 0.0);\n    float _411 = floor(_406 * 0.000244140625);\n    float _416 = _406 - (_411 * 4096.0);\n    float _421 = floor(_416 * 0.015625);\n    float2 _437 = fast::max(floor(info.yz * exp2(-_411)), float2(1.0));\n    return float4((((float2(_416 - (_421 * 64.0), _421) * 136.0) + float2(4.0)) + fast::clamp((_329 * _437) - (fast::min(floor(_344 * exp2(float(level0) - _411)), ceil(_437 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _437 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _494 = dx * info.yz;\n    float2 _499 = dy * info.yz;\n    float _503 = dot(_494, _494);\n    float _507 = dot(_499, _499);\n    float _529 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _539 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_503, _507), fast::max(_503, _507) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _529);\n    float _542 = floor(_539);\n    weight = _539 - _542;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_542);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_542 + 1.0, _529));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _569 = dx * tap.zw;\n    float2 _574 = dy * tap.zw;\n    float _582 = fast::max(length(_569), length(_574)) * side;\n    float _586;\n    if (_582 > 4.0)\n    {\n        _586 = 4.0 / _582;\n    }\n    else\n    {\n        _586 = 1.0;\n    }\n    return float4(_569 * _586, _574 * _586);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _628 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _634 = fast::min(_628, float2(128.0) - _628);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_634.x, _634.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _716 = fa_linear_to_srgb(param);\n        c = _716;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _724 = fa_srgb_to_linear(param_1);\n            c = _724;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _113;\n    if (bool(i.front_facing))\n    {\n        _113 = i.world_normal;\n    }\n    else\n    {\n        _113 = -i.world_normal;\n    }\n    float3 _137 = fast::normalize(i.world_tangent.xyz - (_113 * dot(_113, i.world_tangent.xyz)));\n    float3 _165 = fast::normalize(((_137 * m.x) + ((cross(_113, _137) * i.world_tangent.w) * m.y)) + (_113 * m.z));\n    float3 _168;\n    if (bool(i.front_facing))\n    {\n        _168 = _165;\n    }\n    else\n    {\n        _168 = -_165;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _234, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _759 = dfdx(i.uv);\n    float2 _763 = dfdy(i.uv);\n    float4 base_t;\n    if (_234.fa_vt[0].z > 0.5)\n    {\n        float4 param = _234.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _759;\n        float2 param_3 = _763;\n        float param_4 = _234.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _759;\n        float2 param_9 = _763;\n        float4 param_10 = param_5;\n        float param_11 = _234.fa_vt[0].w;\n        float4 _804 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _759;\n        float2 param_13 = _763;\n        float4 param_14 = param_6;\n        float param_15 = _234.fa_vt[0].w;\n        float4 _815 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_804.xy, _804.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_815.xy, _815.zw)), float4(param_7));\n        if (_234.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _234.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n    }\n    float param_19 = _234.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _874 = fa_tex_fix(param_21, param_22);\n    float4 _2034 = base_t;\n    _2034.x = _874.x;\n    _2034.y = _874.y;\n    _2034.z = _874.z;\n    base_t = _2034;\n    float4 _889 = (_2034 * _234.fa_base_color) * i.vertex_color;\n    float3 _1964 = i.world_normal;\n    float2 _1987 = float2(0.0);\n    if (_234.fa_maps.z > 0.5)\n    {\n        float2 _911 = dfdx(i.uv);\n        float2 _915 = dfdy(i.uv);\n        float4 normal_t;\n        if (_234.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _234.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _911;\n            float2 param_26 = _915;\n            float param_27 = _234.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _911;\n            float2 param_32 = _915;\n            float4 param_33 = param_28;\n            float param_34 = _234.fa_vt[1].w;\n            float4 _954 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _911;\n            float2 param_36 = _915;\n            float4 param_37 = param_29;\n            float param_38 = _234.fa_vt[1].w;\n            float4 _965 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_954.xy, _954.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_965.xy, _965.zw)), float4(param_30));\n            if (_234.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _234.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n        }\n        float param_42 = _234.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _1024 = fa_tex_fix(param_44, param_45);\n        float3 m = (_1024 * 2.0) - float3(1.0);\n        bool _1031 = _234.fa_layers_f.w > 0.5;\n        bool _1038;\n        if (_1031)\n        {\n            _1038 = _234.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _1038 = _1031;\n        }\n        if (_1038)\n        {\n            _1987 = m.xy;\n        }\n        else\n        {\n            float3 _1047 = m;\n            float2 _1049 = _1047.xy * _234.fa_maps.x;\n            float3 _2043 = _1047;\n            _2043.x = _1049.x;\n            _2043.y = _1049.y;\n            m = _2043;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _2043;\n            _1964 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1063 = dfdx(i.uv);\n    float2 _1067 = dfdy(i.uv);\n    float4 mrt;\n    if (_234.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _234.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1063;\n        float2 param_51 = _1067;\n        float param_52 = _234.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1063;\n        float2 param_57 = _1067;\n        float4 param_58 = param_53;\n        float param_59 = _234.fa_vt[2].w;\n        float4 _1106 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1063;\n        float2 param_61 = _1067;\n        float4 param_62 = param_54;\n        float param_63 = _234.fa_vt[2].w;\n        float4 _1117 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1106.xy, _1106.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1117.xy, _1117.zw)), float4(param_55));\n        if (_234.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _234.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n    }\n    float param_67 = _234.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1175 = fa_tex_fix(param_69, param_70);\n    float4 _2047 = mrt;\n    _2047.x = _1175.x;\n    _2047.y = _1175.y;\n    _2047.z = _1175.z;\n    mrt = _2047;\n    float2 _1200 = dfdx(i.uv);\n    float2 _1204 = dfdy(i.uv);\n    float4 occ_t;\n    if (_234.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _234.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1200;\n        float2 param_74 = _1204;\n        float param_75 = _234.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1200;\n        float2 param_80 = _1204;\n        float4 param_81 = param_76;\n        float param_82 = _234.fa_vt[3].w;\n        float4 _1243 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1200;\n        float2 param_84 = _1204;\n        float4 param_85 = param_77;\n        float param_86 = _234.fa_vt[3].w;\n        float4 _1254 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1243.xy, _1243.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1254.xy, _1254.zw)), float4(param_78));\n        if (_234.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _234.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n    }\n    float param_90 = _234.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1314 = fa_tex_fix(param_92, param_93);\n    float2 _1326 = dfdx(i.uv);\n    float2 _1330 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_234.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _234.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1326;\n        float2 param_97 = _1330;\n        float param_98 = _234.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1326;\n        float2 param_103 = _1330;\n        float4 param_104 = param_99;\n        float param_105 = _234.fa_vt[4].w;\n        float4 _1369 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1326;\n        float2 param_107 = _1330;\n        float4 param_108 = param_100;\n        float param_109 = _234.fa_vt[4].w;\n        float4 _1380 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1369.xy, _1369.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1380.xy, _1380.zw)), float4(param_101));\n        if (_234.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _234.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n    }\n    if (_234.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _234.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1450 = fa_tex_fix(param_115, param_116);\n    float _1969 = _234.fa_layers_a.x;\n    float _1970 = _234.fa_layers_a.y;\n    float _1973 = _234.fa_layers_a.z;\n    float _1972 = _234.fa_layers_b.w;\n    float _1975 = _234.fa_layers_c.x;\n    if (_234.fa_layers_c.z > 0.5)\n    {\n        if (mod(_234.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1969 *= _1314.y;\n            _1970 *= _1314.z;\n            _1972 *= occ_t.w;\n        }\n        if (_234.fa_layers_c.z > 1.5)\n        {\n            _1973 *= mrt.x;\n            _1975 *= mrt.w;\n        }\n    }\n    return Surface{ _889.xyz, _889.w, _1964, fast::clamp(_234.fa_pbr.x * _1175.z, 0.0, 1.0), fast::clamp(_234.fa_pbr.y * _1175.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_234.fa_maps.y * (_1314.x - 1.0)), _234.fa_emissive.xyz + (_234.fa_model_emissive.xyz * _1450), _1969, _1970, _234.fa_layers_b.xyz, _1972, _1973, _234.fa_layers_a.w, _1975, _234.fa_layers_c.y, _234.fa_layers_d.xyz, _234.fa_tr_a.x, _234.fa_tr_a.y, _234.fa_tr_b.xyz, _234.fa_tr_a.z, _234.fa_layers_e.x, _234.fa_layers_e.y, _234.fa_layers_e.z, _234.fa_layers_f.xyz, _234.fa_layers_e.w, _1987 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, texture2d<float> shadeTex, sampler shadeTex_smp, constant fa_mesh_fs_params& _234, texture2d<float> matcapTex, sampler matcapTex_smp, texture2d<float> rimTex, sampler rimTex_smp)\n{\n    float3 _181 = fast::normalize(s.normal);\n    float3 _196 = fast::normalize(float3(i.view_dir.z, 0.0, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = shadeTex.sample(shadeTex_smp, i.uv, bias(_234.fa_env_horizon.w)).xyz;\n    toonMatcap = matcapTex.sample(matcapTex_smp, ((float2(dot(_196, _181), -dot(cross(i.view_dir, _196), _181)) * 0.49500000476837158203125) + float2(0.5)), bias(_234.fa_env_horizon.w)).xyz;\n    toonRim = rimTex.sample(rimTex_smp, i.uv, bias(_234.fa_env_horizon.w)).xyz;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _234 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> matcapTex [[texture(5)]], texture2d<float> rimTex [[texture(6)]], texture2d<float> shadeTex [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler matcapTex_smp [[sampler(2)]], sampler rimTex_smp [[sampler(3)]], sampler shadeTex_smp [[sampler(4)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1835 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1835 = -_1835;\n    }\n    float2 param = in.fa_uv;\n    float2 _1618 = fa_retro_uv(param, _234, gl_FragCoord);\n    bool _1626 = _234.fa_stereo_px.x > 0.0;\n    bool _1634;\n    if (_1626)\n    {\n        _1634 = gl_FragCoord.x >= _234.fa_stereo_px.x;\n    }\n    else\n    {\n        _1634 = _1626;\n    }\n    float4 _1635;\n    if (_1634)\n    {\n        _1635 = _234.fa_camera_pos_r;\n    }\n    else\n    {\n        _1635 = _234.fa_camera_pos;\n    }\n    float3 _1648 = fast::normalize(_1635.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1835, in.fa_world_tangent, _1618, in.fa_vertex_color, _1648, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1835, in.fa_world_tangent, _1618, in.fa_vertex_color, _1648, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _234, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, toonShade, toonMatcap, toonRim, shadeTex, shadeTex_smp, _234, matcapTex, matcapTex_smp, rimTex, rimTex_smp);\n    float3 _1663 = fast::normalize(param_3.normal);\n    float3 _1678 = fast::normalize(float3(dot(in.fa_pre_r0, _1663), dot(in.fa_pre_r1, _1663), dot(in.fa_pre_r2, _1663)));\n    float _1690 = _1678.z;\n    float2 e = _1678.xy / float2((abs(_1678.x) + abs(_1678.y)) + abs(_1690));\n    if (_1690 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1732 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1739;\n    if (_1732)\n    {\n        _1739 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1739 = _1732;\n    }\n    if (_1739)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_234",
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
            "inst_name": "_234",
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
            "inst_name": "_234",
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
            "inst_name": "_234",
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
