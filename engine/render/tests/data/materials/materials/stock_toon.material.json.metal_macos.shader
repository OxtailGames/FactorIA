{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "54c2d2d049bb631435358fc61075b2f02188874b6784bb426df2f8527ff0b82b",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct fa_material\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _455, thread float4& gl_FragCoord)\n{\n    float2 _5011;\n    if (_455.fa_retro_b.z > 0.5)\n    {\n        _5011 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5011 = uv;\n    }\n    return _5011;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1454 = _455.fa_cl_info.x < 0.0;\n    bool _1461;\n    if (!_1454)\n    {\n        _1461 = _455.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1461 = _1454;\n    }\n    bool _1469;\n    if (!_1461)\n    {\n        _1469 = _455.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1469 = _1461;\n    }\n    bool _1476;\n    if (!_1469)\n    {\n        _1476 = _455.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1476 = _1469;\n    }\n    bool _1483;\n    if (!_1476)\n    {\n        _1483 = _455.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1483 = _1476;\n    }\n    if (_1483)\n    {\n        return float4(0.0);\n    }\n    float4 _1493 = float4(world_pos, 1.0);\n    float _1499 = dot(_455.fa_cl_vpw, _1493);\n    if (!(_1499 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1521 = float2(dot(_455.fa_cl_vpx, _1493), dot(_455.fa_cl_vpy, _1493)) / float2(_1499);\n    int _1525 = int(_455.fa_cl_grid.x);\n    int _1529 = int(_455.fa_cl_grid.y);\n    int param = (int(_455.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_455.fa_cl_fwd.xyz, world_pos) + _455.fa_cl_fwd.w, _455.fa_cl_grid.w) / _455.fa_cl_grid.w) * _455.fa_cl_grid.z)), 0, int(_455.fa_cl_info.y) - 1) * _1529) + clamp(int(floor(((_1521.y * 0.5) + 0.5) * _455.fa_cl_grid.y)), 0, _1529 - 1)) * _1525)) + clamp(int(floor(((_1521.x * 0.5) + 0.5) * _455.fa_cl_grid.x)), 0, _1525 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1605 = fa_cluster_texel(param, _455, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1605.x), int(_1605.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _4492 = dot(_455.fa_ct_fwd.xyz, world_pos) + _455.fa_ct_fwd.w;\n    float _4495 = fwidth(_4492);\n    bool _4498 = _455.fa_ct_b.y > 0.5;\n    bool _4505;\n    if (!_4498)\n    {\n        _4505 = _455.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _4505 = _4498;\n    }\n    if (_4505)\n    {\n        fa_rt_slope = fast::min(1.5 * _4495, 0.100000001490116119384765625 * _4492);\n    }\n    fa_cl_ndir = int(_455.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _4521 = fa_cluster_lookup(param, _455, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _4521.x;\n    fa_cl_local = _4521.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _4995 = fa_linear_to_srgb(param);\n        c = _4995;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _5003 = fa_srgb_to_linear(param_1);\n            c = _5003;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _364;\n    if (bool(i.front_facing))\n    {\n        _364 = i.world_normal;\n    }\n    else\n    {\n        _364 = -i.world_normal;\n    }\n    float3 _388 = fast::normalize(i.world_tangent.xyz - (_364 * dot(_364, i.world_tangent.xyz)));\n    float3 _415 = fast::normalize(((_388 * m.x) + ((cross(_364, _388) * i.world_tangent.w) * m.y)) + (_364 * m.z));\n    float3 _418;\n    if (bool(i.front_facing))\n    {\n        _418 = _415;\n    }\n    else\n    {\n        _418 = -_415;\n    }\n    return _418;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _455, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_455.fa_env_horizon.w));\n    float param = _455.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _5156 = fa_tex_fix(param_2, param_3);\n    float4 _7156 = base_t;\n    _7156.x = _5156.x;\n    _7156.y = _5156.y;\n    _7156.z = _5156.z;\n    base_t = _7156;\n    float4 _5170 = (_7156 * _455.fa_base_color) * i.vertex_color;\n    float3 _6952 = i.world_normal;\n    float2 _6975 = float2(0.0);\n    if (_455.fa_maps.z > 0.5)\n    {\n        float param_4 = _455.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_455.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _5206 = fa_tex_fix(param_6, param_7);\n        float3 m = (_5206 * 2.0) - float3(1.0);\n        bool _5213 = _455.fa_layers_f.w > 0.5;\n        bool _5220;\n        if (_5213)\n        {\n            _5220 = _455.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _5220 = _5213;\n        }\n        if (_5220)\n        {\n            _6975 = m.xy;\n        }\n        else\n        {\n            float3 _5229 = m;\n            float2 _5231 = _5229.xy * _455.fa_maps.x;\n            float3 _7164 = _5229;\n            _7164.x = _5231.x;\n            _7164.y = _5231.y;\n            m = _7164;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _7164;\n            _6952 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_455.fa_env_horizon.w));\n    float param_10 = _455.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _5261 = fa_tex_fix(param_12, param_13);\n    float4 _7167 = mrt;\n    _7167.x = _5261.x;\n    _7167.y = _5261.y;\n    _7167.z = _5261.z;\n    mrt = _7167;\n    float4 _5291 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_455.fa_env_horizon.w));\n    float param_14 = _455.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _5291.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _5302 = fa_tex_fix(param_16, param_17);\n    float param_18 = _455.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_455.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _5334 = fa_tex_fix(param_20, param_21);\n    float _6957 = _455.fa_layers_a.x;\n    float _6958 = _455.fa_layers_a.y;\n    float _6961 = _455.fa_layers_a.z;\n    float _6960 = _455.fa_layers_b.w;\n    float _6963 = _455.fa_layers_c.x;\n    if (_455.fa_layers_c.z > 0.5)\n    {\n        if (mod(_455.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _6957 *= _5302.y;\n            _6958 *= _5302.z;\n            _6960 *= _5291.w;\n        }\n        if (_455.fa_layers_c.z > 1.5)\n        {\n            _6961 *= mrt.x;\n            _6963 *= mrt.w;\n        }\n    }\n    return Surface{ _5170.xyz, _5170.w, _6952, fast::clamp(_455.fa_pbr.x * _5261.z, 0.0, 1.0), fast::clamp(_455.fa_pbr.y * _5261.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_455.fa_maps.y * (_5302.x - 1.0)), _455.fa_emissive.xyz + (_455.fa_model_emissive.xyz * _5334), _6957, _6958, _455.fa_layers_b.xyz, _6960, _6961, _455.fa_layers_a.w, _6963, _455.fa_layers_c.y, _455.fa_layers_d.xyz, _455.fa_tr_a.x, _455.fa_tr_a.y, _455.fa_tr_b.xyz, _455.fa_tr_a.z, _455.fa_layers_e.x, _455.fa_layers_e.y, _455.fa_layers_e.z, _455.fa_layers_f.xyz, _455.fa_layers_e.w, _6975 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, constant fa_mesh_fs_params& _455, texture2d<float> shadeTex, sampler shadeTex_smp, texture2d<float> matcapTex, sampler matcapTex_smp, texture2d<float> rimTex, sampler rimTex_smp)\n{\n    float3 _4720 = fast::normalize(s.normal);\n    float3 _4733 = fast::normalize(float3(i.view_dir.z, 0.0, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = shadeTex.sample(shadeTex_smp, i.uv, bias(_455.fa_env_horizon.w)).xyz;\n    toonMatcap = matcapTex.sample(matcapTex_smp, ((float2(dot(_4733, _4720), -dot(cross(i.view_dir, _4733), _4720)) * 0.49500000476837158203125) + float2(0.5)), bias(_455.fa_env_horizon.w)).xyz;\n    toonRim = rimTex.sample(rimTex_smp, i.uv, bias(_455.fa_env_horizon.w)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1678 = rect.zw - rect.xy;\n    float2 _1682 = _1678 * atlas;\n    float2 _1686 = ddx * _1682;\n    float2 _1690 = ddy * _1682;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1678)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1686, _1686), dot(_1690, _1690)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1723 = _455.fa_counts.y < 0.5;\n    bool _1730;\n    if (!_1723)\n    {\n        _1730 = _455.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1730 = _1723;\n    }\n    if (_1730)\n    {\n        return;\n    }\n    float3 _1736 = dfdx(world_pos);\n    float3 _1739 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1743 = fa_cluster_texel(param, _455, fa_light_tex, fa_shadow_smp);\n    int _1747 = int(_1743.w);\n    if (_1747 < 1)\n    {\n        return;\n    }\n    int _1757 = int(_455.fa_counts.y + 0.5);\n    int param_1 = _1757;\n    float4 _1761 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1764 = _1761.yz;\n    int _1768 = int(_1761.w);\n    int param_2 = _1757 + 1;\n    float4 _1773 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1774 = _1773.x;\n    int _1780 = int(_455.fa_counts.w + 0.5) - 1;\n    int _1784 = int(_1743.z);\n    float3 _2049;\n    for (int k = 0; k < _1747; k++)\n    {\n        int _1797 = _1784 + k;\n        int param_3 = _1768 + (_1797 >> 2);\n        int _1814 = (_1757 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1797 & 3]) * 7);\n        int param_4 = _1814 + 6;\n        float4 _1819 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1819.w + 0.5) >> _1780) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1814;\n        float4 _1834 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1814 + 1;\n        float4 _1839 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1814 + 2;\n        float4 _1844 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _1847 = _1834.xyz;\n        float _1852 = dot(_1847, world_pos) + _1834.w;\n        float3 _1854 = _1839.xyz;\n        float _1859 = dot(_1854, world_pos) + _1839.w;\n        float3 _1861 = _1844.xyz;\n        float _1866 = dot(_1861, world_pos) + _1844.w;\n        bool _1871 = abs(_1852) > 0.5;\n        bool _1879;\n        if (!_1871)\n        {\n            _1879 = abs(_1859) > 0.5;\n        }\n        else\n        {\n            _1879 = _1871;\n        }\n        bool _1887;\n        if (!_1879)\n        {\n            _1887 = abs(_1866) > 0.5;\n        }\n        else\n        {\n            _1887 = _1879;\n        }\n        if (_1887)\n        {\n            continue;\n        }\n        float _1902 = fast::clamp(dot(geo_normal, fast::normalize(_1861)) * _1819.z, 0.0, 1.0);\n        if (_1902 <= 0.0)\n        {\n            continue;\n        }\n        float _1922 = (fast::clamp((0.5 - abs(_1866)) * 10.0, 0.0, 1.0) * _1902) * _1819.x;\n        float2 _1930 = float2(_1852 + 0.5, 0.5 - _1859);\n        float2 _1940 = float2(dot(_1847, _1736), dot(_1854, _1736));\n        float2 _1950 = float2(dot(_1847, _1739), dot(_1854, _1739));\n        int param_8 = _1814 + 5;\n        float4 _1955 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1814 + 3;\n        float4 _1960 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1814 + 4;\n        float4 _1965 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _1955.xyz;\n        bool _1975 = _1960.z > _1960.x;\n        if (_1975)\n        {\n            float4 param_11 = _1960;\n            float2 param_12 = _1930;\n            float2 param_13 = _1764;\n            float2 param_14 = _1940;\n            float2 param_15 = _1950;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1774 > 0.5) && (_1774 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2001 = fa_dc_to_linear(param_16);\n                float4 _7053 = tx;\n                _7053.x = _2001.x;\n                _7053.y = _2001.y;\n                _7053.z = _2001.z;\n                tx = _7053;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_1922 * tex_a) * _1955.w, 0.0, 1.0)));\n        if (_1965.z > _1965.x)\n        {\n            float4 param_17 = _1965;\n            float2 param_18 = _1930;\n            float2 param_19 = _1764;\n            float2 param_20 = _1940;\n            float2 param_21 = _1950;\n            float4 _2045 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1774 > 1.5)\n            {\n                float3 param_22 = _2045.xyz;\n                float3 _2055 = fa_dc_to_srgb(param_22);\n                _2049 = _2055;\n            }\n            else\n            {\n                _2049 = _2045.xyz;\n            }\n            float3 _2064 = (_2049 * 2.0) - float3(1.0);\n            float2 _2069 = _2064.xy * _1819.y;\n            float3 _2091 = (fast::normalize(_1847) * _2069.x) + (fast::normalize(_1854) * _2069.y);\n            float3 _2094 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2094, fast::normalize((_2094 * fast::max(_2064.z, 0.0500000007450580596923828125)) + (_2091 - (_2094 * dot(_2094, _2091)))), float3(fast::clamp(_1922 * (_1975 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _5670 = ix < org.x;\n    bool _5679;\n    if (!_5670)\n    {\n        _5679 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _5679 = _5670;\n    }\n    bool _5687;\n    if (!_5679)\n    {\n        _5687 = iz < org.y;\n    }\n    else\n    {\n        _5687 = _5679;\n    }\n    bool _5696;\n    if (!_5687)\n    {\n        _5696 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _5696 = _5687;\n    }\n    if (_5696)\n    {\n        return 0.0;\n    }\n    int _5706 = ((ix & 31) * 32) + (iz & 31);\n    int _5711 = base + (_5706 >> 2);\n    float4 _5722 = fa_light_tex.read(uint2(int2(_5711 & 1023, _5711 >> 10)), 0);\n    int _5725 = _5706 & 3;\n    float _5729;\n    if (_5725 == 0)\n    {\n        _5729 = _5722.x;\n    }\n    else\n    {\n        float _5737;\n        if (_5725 == 1)\n        {\n            _5737 = _5722.y;\n        }\n        else\n        {\n            float _5745;\n            if (_5725 == 2)\n            {\n                _5745 = _5722.z;\n            }\n            else\n            {\n                _5745 = _5722.w;\n            }\n            _5737 = _5745;\n        }\n        _5729 = _5737;\n    }\n    return float(y < (_5729 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_455.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _5775 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _5780 = _5775.xz - float2(0.5);\n    float2 _5783 = floor(_5780);\n    float2 _5787 = _5780 - _5783;\n    int _5791 = int(_5783.x);\n    int _5795 = int(_5783.y);\n    int _5799 = int(_455.fa_weather3.x);\n    int2 _5807 = int2(int(_455.fa_weather3.y), int(_455.fa_weather3.z));\n    int param = _5791;\n    int param_1 = _5795;\n    float _5815 = _5775.y;\n    float param_2 = _5815;\n    int param_3 = _5799;\n    int2 param_4 = _5807;\n    int _5823 = _5791 + 1;\n    int param_5 = _5823;\n    int param_6 = _5795;\n    float param_7 = _5815;\n    int param_8 = _5799;\n    int2 param_9 = _5807;\n    int _5837 = _5795 + 1;\n    int param_10 = _5791;\n    int param_11 = _5837;\n    float param_12 = _5815;\n    int param_13 = _5799;\n    int2 param_14 = _5807;\n    int param_15 = _5823;\n    int param_16 = _5837;\n    float param_17 = _5815;\n    int param_18 = _5799;\n    int2 param_19 = _5807;\n    float _5867 = _5787.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _5867), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _5867), _5787.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _455)\n{\n    return _455.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _5456 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _5466 = _5456 + float3(dot(_5456, _5456.yzx + float3(33.3300018310546875)));\n    return fract((_5466.x + _5466.y) * _5466.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _5480 = floor(p);\n    float2 _5483 = fract(p);\n    float2 _5491 = (_5483 * _5483) * (float2(3.0) - (_5483 * 2.0));\n    float2 _5496 = mod(_5480, float2(period));\n    float2 _5503 = mod(_5480 + float2(1.0), float2(period));\n    float2 param = _5496;\n    float2 param_1 = float2(_5503.x, _5496.y);\n    float _5515 = _5491.x;\n    float2 param_2 = float2(_5496.x, _5503.y);\n    float2 param_3 = _5503;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _5515), mix(fa_hash21(param_2), fa_hash21(param_3), _5515), _5491.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _455)\n{\n    float _5558 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_5558 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _5566 = xz * 3.0;\n    float2 _5572 = mod(floor(_5566), float2(3840.0));\n    float2 param = _5572 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _5591 = fract(_5566) - float2(0.5);\n    float2 param_1 = _5572 + float2(3.0);\n    float2 param_2 = _5572 + float2(29.0);\n    float2 _5609 = _5591 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _5572 + float2(17.0);\n    float _5621 = fract((_455.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _5624 = length(_5609);\n    float _5629 = _5624 - (_5621 * 0.3499999940395355224609375);\n    return (_5609 / float2(fast::max(_5624, 9.9999997473787516355514526367188e-05))) * ((sin(_5629 * 70.0) * (((1.0 - _5621) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_5629)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_5591.x), abs(_5591.y))))) * _5558);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _5883 = fast::clamp(_455.fa_weather.x, 0.0, 1.0);\n    float wet = _5883;\n    float _5887 = fast::clamp(_455.fa_weather.y, 0.0, 1.0);\n    float snow = _5887;\n    float _5891 = fast::clamp(_455.fa_weather.w, 0.0, 1.0);\n    float pud = _5891;\n    if (((_5883 <= 0.0) && (_5887 <= 0.0)) && (_5891 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _5909 = 1.0 - fa_shelter(param, _455, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _5911 = wet;\n    float _5912 = _5911 * _5909;\n    wet = _5912;\n    float _5914 = snow;\n    float _5915 = _5914 * _5909;\n    snow = _5915;\n    float _5917 = pud;\n    float _5918 = _5917 * _5909;\n    pud = _5918;\n    if (((_5912 <= 0.0) && (_5915 <= 0.0)) && (_5918 <= 0.0))\n    {\n        return;\n    }\n    float3 _5933 = s.normal;\n    float _5937 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_5933).y);\n    float _5940 = s.metallic;\n    float _5942 = 1.0 - fast::clamp(_5940, 0.0, 1.0);\n    float _5946 = 1.0 - _5937;\n    float _5947 = wet * _5946;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _5947) * _5942));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _5947);\n    float _5970 = (0.300000011920928955078125 * _5947) * _5942;\n    if (_5970 > s.clearcoat)\n    {\n        s.clearcoat = _5970;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _5983;\n    if (pud > 0.0)\n    {\n        _5983 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _5983 = 0.0;\n    }\n    if (_5983 > 0.0)\n    {\n        float2 _6001 = fa_world_pos.xz + fa_weather_origin(_455);\n        float2 param_1 = _6001 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_6001 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _6035 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _5983) * _5946;\n        if (_6035 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_6035));\n            float _6050 = fast::clamp(_455.fa_weather2.x, 0.0, 1.0);\n            if (_6050 > 0.0)\n            {\n                float2 param_5 = _6001;\n                float param_6 = _6050;\n                float param_7 = fa_footprint;\n                float2 _6062 = fa_ripples(param_5, param_6, param_7, _455);\n                n += (float3(_6062.x, 0.0, _6062.y) * _6035);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _6035));\n            s.metallic *= (1.0 - _6035);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _6035);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _6035);\n            s.clearcoat = fast::max(s.clearcoat, _6035);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_455.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_5937 * 0.949999988079071044921875));\n    s.metallic *= _5946;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _5937);\n    s.clearcoat *= _5946;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_param_color(thread const float3& c, constant fa_mesh_fs_params& _455)\n{\n    float3 _431 = fast::max(c, float3(0.0));\n    return select(c, mix(powr((_431 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _431 * float3(0.077399380505084991455078125), step(_431, float3(0.040449999272823333740234375))), bool3(_455.fa_retro.z > 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(thread int& fa_cl_ndir, thread int& fa_cl_local)\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_no_light()\n{\n    return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, 0 };\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_455.fa_cl_info.x) + int(_455.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _455, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _455)\n{\n    return li * ((_455.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _455) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _4462;\n    if (fa_lm.z > 0.5)\n    {\n        _4462 = 0.0;\n    }\n    else\n    {\n        _4462 = 1.0 - fast::clamp(_455.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _4473 = _4462 < 1.0;\n    bool _4479;\n    if (_4473)\n    {\n        int param = li;\n        _4479 = fa_light_baked(param, _455, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _4479 = _4473;\n    }\n    return _4479 ? _4462 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _683 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _696 = (c - (ru * hx)) - p;\n        float3 _702 = ru * (2.0 * hx);\n        float _708 = fast::max(dot(_702, _702), 9.9999999392252902907785028219223e-09);\n        float _712 = dot(_696, _702);\n        float t = fast::clamp((-_712) / _708, 0.0, 1.0);\n        if (_683)\n        {\n            float _727 = dot(r, _702);\n            float _733 = _708 - (_727 * _727);\n            if (abs(_733) > (9.9999997473787516355514526367188e-06 * _708))\n            {\n                t = fast::clamp(((dot(r, _696) * _727) - _712) / _733, 0.0, 1.0);\n            }\n        }\n        return (p + _696) + (_702 * t);\n    }\n    float3 q = p;\n    float _765 = dot(r, axis);\n    bool _773;\n    if (_683)\n    {\n        _773 = abs(_765) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _773 = _683;\n    }\n    if (_773)\n    {\n        float _783 = dot(c - p, axis) / _765;\n        if (_783 > 0.0)\n        {\n            q = p + (r * _783);\n        }\n    }\n    float3 _796 = q - c;\n    float2 xy = float2(dot(_796, ru), dot(_796, uu));\n    if (shape > 0.5)\n    {\n        float _811 = length(xy);\n        if (_811 > hx)\n        {\n            xy *= (hx / _811);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _603 = dot(d, right);\n    float _607 = dot(d, up);\n    float _618;\n    if (((_603 * _603) + (_607 * _607)) > 1.0000000133514319600180897396058e-10)\n    {\n        _618 = precise::atan2(_607, _603) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _618 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_618 - floor(_618)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _471 = abs(d);\n    float _473 = _471.x;\n    float _475 = _471.y;\n    bool _476 = _473 >= _475;\n    bool _484;\n    if (_476)\n    {\n        _484 = _473 >= _471.z;\n    }\n    else\n    {\n        _484 = _476;\n    }\n    int _485;\n    if (_484)\n    {\n        _485 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _498;\n        if (_475 >= _471.z)\n        {\n            _498 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _498 = (d.z > 0.0) ? 4 : 5;\n        }\n        _485 = _498;\n    }\n    return _485;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _849 = fa_light_base(param, _455);\n    bool _853 = _455.fa_ambient.w > 4.5;\n    int param_1 = _849;\n    float4 _857 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _849 + 1;\n    float4 _862 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _865 = _862.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _875 = _853 && (_865 > 2.5);\n    fa_light_is_area = _875;\n    bool _877 = _865 < 0.5;\n    float3 l;\n    if (_877)\n    {\n        l = fast::normalize(_857.xyz);\n        if (_853)\n        {\n            int param_3 = _849 + 6;\n            float4 _891 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_891.z > 0.5)\n            {\n                int param_4 = _849 + 4;\n                float4 _901 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _849 + 5;\n                float4 _906 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _891.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _901.xyz) * _901.w, (-dot(world_pos, _906.xyz)) * _906.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _936 = _857.xyz;\n        float3 _938 = _936 - world_pos;\n        float3 to_light = _938;\n        float _941 = length(_938);\n        float reach = _941;\n        bool front = true;\n        if (_875)\n        {\n            int param_8 = _849 + 7;\n            reach = fast::max(_941 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _849 + 4;\n            float4 _965 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _849 + 5;\n            float4 _970 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _849 + 6;\n            float4 _975 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _976 = _975.w;\n            int param_12 = _849 + 2;\n            float3 _983 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _985 = _976 > 1.5;\n            bool _993;\n            if (!_985)\n            {\n                _993 = dot(_983, to_light) < 0.0;\n            }\n            else\n            {\n                _993 = _985;\n            }\n            front = _993;\n            float3 r = float3(0.0);\n            bool _999 = _455.fa_stereo_px.x > 0.0;\n            bool _1010;\n            if (_999)\n            {\n                _1010 = gl_FragCoord.x >= _455.fa_stereo_px.x;\n            }\n            else\n            {\n                _1010 = _999;\n            }\n            float4 _1011;\n            if (_1010)\n            {\n                _1011 = _455.fa_camera_pos_r;\n            }\n            else\n            {\n                _1011 = _455.fa_camera_pos;\n            }\n            float3 _1024 = _1011.xyz - world_pos;\n            bool _1028 = dot(n, n) > 0.5;\n            bool _1036;\n            if (_1028)\n            {\n                _1036 = dot(_1024, _1024) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1036 = _1028;\n            }\n            if (_1036)\n            {\n                r = reflect(-fast::normalize(_1024), fast::normalize(n));\n            }\n            float3 param_13 = _936;\n            float3 param_14 = _983;\n            float3 param_15 = _965.xyz;\n            float3 param_16 = _970.xyz;\n            float param_17 = _965.w;\n            float param_18 = _970.w;\n            float param_19 = _976;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1072 = length(to_light);\n        dist = _1072;\n        l = to_light / float3(fast::max(_1072, 9.9999997473787516355514526367188e-05));\n        float _1086 = reach / fast::max(_857.w, 0.001000000047497451305389404296875);\n        float _1092 = fast::clamp(1.0 - (_1086 * _1086), 0.0, 1.0);\n        float _1094;\n        if (front)\n        {\n            _1094 = _1092 * _1092;\n        }\n        else\n        {\n            _1094 = 0.0;\n        }\n        atten = _1094;\n        bool _1105 = _865 < 2.5;\n        if ((_865 > 1.5) && _1105)\n        {\n            int param_22 = _849 + 2;\n            float4 _1113 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1123 = _1113.w;\n            int param_23 = _849 + 3;\n            float4 _1128 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1129 = _1128.x;\n            float cos_inner = _1129;\n            if (_1129 > 1.5)\n            {\n                cos_inner = mix(_1123, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1123, cos_inner, dot(-l, fast::normalize(_1113.xyz)));\n        }\n        if (_853 && (_865 < 1.5))\n        {\n            int param_24 = _849 + 6;\n            float4 _1153 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1153.z > 0.5)\n            {\n                float3 _1161 = -to_light;\n                int param_25 = _849 + 4;\n                int param_26 = _849 + 5;\n                float3 _1175 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1179 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1188 = float3(dot(_1161, _1175), dot(_1161, _1179), dot(_1161, cross(_1175, _1179)));\n                float3 param_27 = _1188;\n                int _1192 = fa_cube_face(param_27);\n                int param_28 = _1192;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1219 = float2(dot(_1188, cross(param_29, param_30)), dot(_1188, param_30)) / float2(fast::max(dot(_1188, param_29), 9.9999997473787516355514526367188e-05));\n                int _1223 = _1192 / 3;\n                float2 param_31 = _1153.xy + (float2(float(_1192 - (_1223 * 3)), float(_1223)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1219.x), 0.5 - (0.5 * _1219.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _849 + 7;\n            float4 _1253 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1253.z > 0.5)\n            {\n                int param_34 = _849 + 2;\n                int param_35 = _849 + 4;\n                int param_36 = _849 + 5;\n                float2 param_37 = _1253.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_853 && _1105)\n            {\n                int param_42 = _849 + 6;\n                float4 _1300 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _849 + 7;\n                float4 _1305 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1308 = _1300.z > 0.5;\n                bool _1315;\n                if (!_1308)\n                {\n                    _1315 = _1305.z > 0.5;\n                }\n                else\n                {\n                    _1315 = _1308;\n                }\n                if (_1315)\n                {\n                    int param_44 = _849 + 2;\n                    float4 _1322 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1326 = fast::normalize(_1322.xyz);\n                    int param_45 = _849 + 4;\n                    float4 _1331 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _849 + 5;\n                    float4 _1336 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1308)\n                    {\n                        float3 _1344 = -to_light;\n                        float _1351 = _1322.w;\n                        float _1367 = 0.5 / fast::max(dot(_1344, _1326) * (sqrt(fast::max(1.0 - (_1351 * _1351), 0.0)) / fast::max(_1351, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1300.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1344, _1331.xyz) * _1367), 0.5 - (dot(_1344, _1336.xyz) * _1367));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1305.z > 0.5)\n                    {\n                        float2 param_49 = _1305.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1326;\n                        float3 param_52 = _1331.xyz;\n                        float3 param_53 = _1336.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _6899 = _862.xyz * atten;\n    if (_853)\n    {\n        _6899 *= fa_light_tint;\n    }\n    int _1436;\n    if (_877)\n    {\n        _1436 = 0;\n    }\n    else\n    {\n        _1436 = ((_865 > 1.5) && (_865 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _6899, atten, 1.0, dist, _1436 };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_unshadowed(thread const int& n, thread const SurfaceInput& i, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _4550 = n < 0;\n    bool _4557;\n    if (!_4550)\n    {\n        _4557 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _4557 = _4550;\n    }\n    if (_4557)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _4565 = fa_cl_light(param, _455, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    int param_1 = _4565;\n    float _4569 = fa_baked_keep(param_1, _455, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_4569 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _4565;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _4585 = fa_light_sample_n(param_2, param_3, param_4, _455, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    return LightSample{ _4585.direction, _4585.color * _4569, _4585.attenuation * _4569, _4585.shadow, _4585._distance, _4585.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _3453 = clamp(p, int2(0), size - int2(1));\n    float4 _3460 = fa_screen_tex.read(uint2(_3453), 0);\n    bool _3463 = _3460.w > 0.5;\n    bool _3473;\n    if (_3463)\n    {\n        _3473 = abs(d - _3460.x) <= tol;\n    }\n    else\n    {\n        _3473 = _3463;\n    }\n    if (_3473)\n    {\n        best = fast::min(best, mod(floor(_3460.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3453;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2230 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2234;\n    if (conv.x < 0.5)\n    {\n        _2234 = _2230;\n    }\n    else\n    {\n        _2234 = (conv.y * conv.z) / (conv.z - (_2230 * (conv.z - conv.y)));\n    }\n    return _2234;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _455, thread float4& gl_FragCoord)\n{\n    float _2134;\n    if (gl_FragCoord.x >= _455.fa_stereo_px.x)\n    {\n        _2134 = _455.fa_stereo_px.x;\n    }\n    else\n    {\n        _2134 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2134, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _455, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2183, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2280 = fa_shadow_noise(_455, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2286 = float2(cos(_2280), sin(_2280));\n    float2 dir = _2286;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2295;\n        if (k < 0.0)\n        {\n            _2295 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2295 = k;\n        }\n        float _2314 = fast::clamp((_2295 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2333 = sqrt((float(i) + 0.5) * 0.0625) * _2314;\n            float2 param_3 = uv + (dir * (_2183.fa_shadow_bias.zw * _2333));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2347 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2347 < (zr - (_2333 * plane)))\n            {\n                sum += _2347;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2375 = sum / cnt;\n        float _2385;\n        if (k < 0.0)\n        {\n            _2385 = (-k) / fast::max(_2375, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2385 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2375, 0.0) * unit) * _2385) / texel_m, 1.5, 16.0);\n        dir = _2286;\n    }\n    float lit = 0.0;\n    int _2411 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2411; i_1++)\n    {\n        float _2430 = sqrt((float(i_1) + 0.5) / float(_2411)) * radius;\n        float2 param_7 = uv + (dir * (_2183.fa_shadow_bias.zw * _2430));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2430 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2411);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2183, texture2d<float> fa_shadow_tex)\n{\n    bool _2635 = _455.fa_pbr.z < 0.5;\n    bool _2642;\n    if (!_2635)\n    {\n        _2642 = _2183.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2642 = _2635;\n    }\n    if (_2642)\n    {\n        return 1.0;\n    }\n    int param = (int(_2183.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2655 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2656 = _2655.x;\n    if (_2656 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2665 = int(_2656 + 0.5);\n    int param_1 = _2665;\n    float4 _2669 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2665 + 1;\n    float4 _2674 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2677 = _2669.y;\n    if (_2677 > 0.0)\n    {\n        float _2694 = 1.0 - smoothstep(0.75 * _2677, _2677, length(world - _2183.fa_shadow_eye.xyz));\n        fade = _2694;\n        if (_2694 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2669.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2718 = (_2665 + 2) + (face * 6);\n    int param_4 = _2718;\n    int param_5 = _2718 + 1;\n    int param_6 = _2718 + 3;\n    float4 _2732 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2718 + 4;\n    float4 _2737 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2718 + 5;\n    float4 _2742 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2754 = _2742.x * fast::max(dot(_2732, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2759 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2782 = fast::clamp(dot(n, _2732.xyz), -1.0, 1.0);\n    float _2801 = fast::min(sqrt(1.0 - (_2782 * _2782)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2732, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2804 = _2674.y;\n    float _2806;\n    if (_2804 > 0.0)\n    {\n        _2806 = _2804;\n    }\n    else\n    {\n        _2806 = 1.5 * _2754;\n    }\n    float4 _2826 = float4(world + (n * (_2806 * sqrt(1.0 - (_2759 * _2759)))), 1.0);\n    float _2830 = dot(_2732, _2826);\n    float _2833 = _2742.y;\n    if (_2830 < _2833)\n    {\n        return 1.0;\n    }\n    float2 _2848 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2826), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2826)) / float2(_2830);\n    float _2850 = _2848.x;\n    bool _2853 = _2850 < _2737.x;\n    bool _2862;\n    if (!_2853)\n    {\n        _2862 = _2850 > _2737.z;\n    }\n    else\n    {\n        _2862 = _2853;\n    }\n    bool _2871;\n    if (!_2862)\n    {\n        _2871 = _2848.y < _2737.y;\n    }\n    else\n    {\n        _2871 = _2862;\n    }\n    bool _2880;\n    if (!_2871)\n    {\n        _2880 = _2848.y > _2737.w;\n    }\n    else\n    {\n        _2880 = _2871;\n    }\n    if (_2880)\n    {\n        return 1.0;\n    }\n    float _2886 = _2674.x;\n    float _2888;\n    if (_2886 > 0.0)\n    {\n        _2888 = _2886;\n    }\n    else\n    {\n        _2888 = 1.5 * _2754;\n    }\n    float2 param_9 = _2848;\n    float4 param_10 = _2737;\n    float param_11 = _2830 - (_2888 * (1.0 + (0.5 * _2801)));\n    float param_12 = _2754;\n    float param_13 = 1.0;\n    float param_14 = _2742.z * 0.25;\n    float param_15 = (_2754 * fast::min(_2801, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2833, _2742.z);\n    int param_17 = int(_2669.z + 0.5);\n    float param_18 = _2669.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _455, fa_shadow_smp, gl_FragCoord, _2183, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2183, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool tinted = false;\n    fa_rt_tint = float3(1.0);\n    bool _3494 = _455.fa_ct_b.w > 0.5;\n    bool _3500;\n    if (_3494)\n    {\n        _3500 = _455.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3500 = _3494;\n    }\n    bool _3506;\n    if (_3500)\n    {\n        _3506 = _2183.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3506 = _3500;\n    }\n    if (_3506)\n    {\n        int param = (int(_2183.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3518 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3519 = _3518.z;\n        if (_3519 > 0.5)\n        {\n            traced = true;\n            float _3532 = dot(_455.fa_ct_fwd.xyz, world) + _455.fa_ct_fwd.w;\n            float _3538 = ((0.00200000009499490261077880859375 * _3532) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3544 = float4(world, 1.0);\n            float _3549 = dot(_455.fa_ct_vpw, _3544);\n            if (_3549 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3566 = float2(dot(_455.fa_ct_vpx, _3544), dot(_455.fa_ct_vpy, _3544)) / float2(_3549);\n                float _3571 = (_3566.x * 0.5) + 0.5;\n                float _3575;\n                if (_455.fa_ct_a.y > 0.5)\n                {\n                    _3575 = (_3566.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3575 = 0.5 - (_3566.y * 0.5);\n                }\n                bool _3591 = _3571 >= 0.0;\n                bool _3597;\n                if (_3591)\n                {\n                    _3597 = _3571 < 1.0;\n                }\n                else\n                {\n                    _3597 = _3591;\n                }\n                bool _3603;\n                if (_3597)\n                {\n                    _3603 = _3575 >= 0.0;\n                }\n                else\n                {\n                    _3603 = _3597;\n                }\n                bool _3609;\n                if (_3603)\n                {\n                    _3609 = _3575 < 1.0;\n                }\n                else\n                {\n                    _3609 = _3603;\n                }\n                if (_3609)\n                {\n                    int2 _3616 = int2(_455.fa_ct_a.zw);\n                    int2 _3627 = clamp(int2(float2(_3571, _3575) * _455.fa_ct_a.zw), int2(0), _3616 - int2(1));\n                    bool _3630 = _3519 < 1.5;\n                    float _3631;\n                    if (_3630)\n                    {\n                        _3631 = 1.0;\n                    }\n                    else\n                    {\n                        _3631 = (_3519 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3645 = fa_screen_tex.read(uint2(_3627), 0);\n                    bool _3648 = _3645.w > 0.5;\n                    bool _3658;\n                    if (_3648)\n                    {\n                        _3658 = abs(_3532 - _3645.x) <= _3538;\n                    }\n                    else\n                    {\n                        _3658 = _3648;\n                    }\n                    if (_3658)\n                    {\n                        best = mod(floor(_3645.z / _3631), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _3627;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3627 + int2(-1);\n                        int2 param_2 = _3616;\n                        float param_3 = _3532;\n                        float param_4 = _3538;\n                        float param_5 = _3631;\n                        float param_6 = best;\n                        float _3685 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3685;\n                        int2 param_7 = _3627 + int2(0, -1);\n                        int2 param_8 = _3616;\n                        float param_9 = _3532;\n                        float param_10 = _3538;\n                        float param_11 = _3631;\n                        float param_12 = _3685;\n                        float _3700 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3700;\n                        int2 param_13 = _3627 + int2(1, -1);\n                        int2 param_14 = _3616;\n                        float param_15 = _3532;\n                        float param_16 = _3538;\n                        float param_17 = _3631;\n                        float param_18 = _3700;\n                        float _3715 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3715;\n                        int2 param_19 = _3627 + int2(-1, 0);\n                        int2 param_20 = _3616;\n                        float param_21 = _3532;\n                        float param_22 = _3538;\n                        float param_23 = _3631;\n                        float param_24 = _3715;\n                        float _3730 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3730;\n                        int2 param_25 = _3627 + int2(1, 0);\n                        int2 param_26 = _3616;\n                        float param_27 = _3532;\n                        float param_28 = _3538;\n                        float param_29 = _3631;\n                        float param_30 = _3730;\n                        float _3745 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3745;\n                        int2 param_31 = _3627 + int2(-1, 1);\n                        int2 param_32 = _3616;\n                        float param_33 = _3532;\n                        float param_34 = _3538;\n                        float param_35 = _3631;\n                        float param_36 = _3745;\n                        float _3760 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3760;\n                        int2 param_37 = _3627 + int2(0, 1);\n                        int2 param_38 = _3616;\n                        float param_39 = _3532;\n                        float param_40 = _3538;\n                        float param_41 = _3631;\n                        float param_42 = _3760;\n                        float _3775 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3775;\n                        int2 param_43 = _3627 + int2(1);\n                        int2 param_44 = _3616;\n                        float param_45 = _3532;\n                        float param_46 = _3538;\n                        float param_47 = _3631;\n                        float param_48 = _3775;\n                        float _3790 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3790;\n                    }\n                    if ((_455.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _3809 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_3616.x, 0))), 0);\n                        float _3813;\n                        if (_3630)\n                        {\n                            _3813 = _3809.y;\n                        }\n                        else\n                        {\n                            float _3821;\n                            if (_3519 < 2.5)\n                            {\n                                _3821 = _3809.z;\n                            }\n                            else\n                            {\n                                _3821 = _3809.w;\n                            }\n                            _3813 = _3821;\n                        }\n                        if (_3813 < 16777214.0)\n                        {\n                            tinted = true;\n                            float param_49 = _3813;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3840 = !traced;\n    bool _3850;\n    if (!_3840)\n    {\n        _3850 = (_455.fa_ct_b.z > 0.5) && (!tinted);\n    }\n    else\n    {\n        _3850 = _3840;\n    }\n    if (_3850)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, _455, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2183, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2183)\n{\n    float _2173;\n    if (i == 0)\n    {\n        _2173 = _2183.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2189;\n        if (i == 1)\n        {\n            _2189 = _2183.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2197;\n            if (i == 2)\n            {\n                _2197 = _2183.fa_shadow_split.z;\n            }\n            else\n            {\n                _2197 = _2183.fa_shadow_split.w;\n            }\n            _2189 = _2197;\n        }\n        _2173 = _2189;\n    }\n    return _2173;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _455, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2183, texture2d<float> fa_shadow_tex)\n{\n    float _2476 = fast::max(_2183.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2481 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2487 = sqrt(1.0 - (_2481 * _2481));\n    float _2495 = fast::min(_2487 / fast::max(_2481, 0.20000000298023223876953125), 4.0);\n    float _2500;\n    if (_2183.fa_shadow_bias.y > 0.0)\n    {\n        _2500 = _2183.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2500 = 1.5 * _2183.fa_shadow_info[ci].x;\n    }\n    float4 _2525 = _2183.fa_shadow_mat[ci] * float4(world + (n * (_2500 * _2487)), 1.0);\n    float _2532 = _2525.x;\n    bool _2535 = _2532 < _2183.fa_shadow_rect[ci].x;\n    bool _2544;\n    if (!_2535)\n    {\n        _2544 = _2532 > _2183.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2544 = _2535;\n    }\n    bool _2553;\n    if (!_2544)\n    {\n        _2553 = _2525.y < _2183.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2553 = _2544;\n    }\n    bool _2562;\n    if (!_2553)\n    {\n        _2562 = _2525.y > _2183.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2562 = _2553;\n    }\n    bool _2569;\n    if (!_2562)\n    {\n        _2569 = _2525.z > 1.0;\n    }\n    else\n    {\n        _2569 = _2562;\n    }\n    if (_2569)\n    {\n        return -1.0;\n    }\n    float _2577;\n    if (_2183.fa_shadow_bias.x > 0.0)\n    {\n        _2577 = _2183.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2577 = 1.5 * _2183.fa_shadow_info[ci].x;\n    }\n    float2 param = _2525.xy;\n    float4 param_1 = _2183.fa_shadow_rect[ci];\n    float param_2 = _2525.z - ((_2577 * (1.0 + (0.5 * _2495))) / _2476);\n    float param_3 = _2183.fa_shadow_info[ci].x;\n    float param_4 = _2476;\n    float param_5 = _2476 * 0.25;\n    float param_6 = ((_2183.fa_shadow_info[ci].x * fast::min(_2495, 3.0)) * 0.5) / _2476;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2183.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2183.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _455, fa_shadow_smp, gl_FragCoord, _2183, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _455, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2183, texture2d<float> fa_shadow_tex)\n{\n    if (_455.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2955 = int(_2183.fa_shadow_cfg.x + 0.5);\n    if (_2955 < 1)\n    {\n        return 1.0;\n    }\n    float _2970 = dot(world - _2183.fa_shadow_eye.xyz, _2183.fa_shadow_fwd.xyz);\n    int param = _2955 - 1;\n    if (_2970 > fa_shadow_split_at(param, _2183))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2982 = _2955 > 1;\n    bool _2989;\n    if (_2982)\n    {\n        _2989 = _2970 > _2183.fa_shadow_split.x;\n    }\n    else\n    {\n        _2989 = _2982;\n    }\n    if (_2989)\n    {\n        ci = 1;\n    }\n    bool _2993 = _2955 > 2;\n    bool _3000;\n    if (_2993)\n    {\n        _3000 = _2970 > _2183.fa_shadow_split.y;\n    }\n    else\n    {\n        _3000 = _2993;\n    }\n    if (_3000)\n    {\n        ci = 2;\n    }\n    bool _3004 = _2955 > 3;\n    bool _3011;\n    if (_3004)\n    {\n        _3011 = _2970 > _2183.fa_shadow_split.z;\n    }\n    else\n    {\n        _3011 = _3004;\n    }\n    if (_3011)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3022 = min(_2955, 4);\n    float _3063;\n    for (int c = ci; c < _3022; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3042 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _455, fa_shadow_smp, gl_FragCoord, _2183, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3042;\n            break;\n        }\n        if (_3042 < 0.0)\n        {\n            continue;\n        }\n        s = _3042;\n        ci = c;\n        if (_2183.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3063 = fa_shadow_split_at(param_5, _2183);\n            }\n            else\n            {\n                _3063 = _2183.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3082 = _2183.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2183) - _3063, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_2970 - (fa_shadow_split_at(param_7, _2183) - _3082)) / _3082, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3114;\n        if ((ci + 1) < _2955)\n        {\n            _3114 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3114 = 1.0;\n        }\n        s = mix(s, _3114, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _455, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2183, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    bool tinted = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _3241 = _455.fa_ct_b.y > 0.5;\n    bool _3247;\n    if (_3241)\n    {\n        _3247 = _455.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3247 = _3241;\n    }\n    if (_3247)\n    {\n        float _3261 = dot(_455.fa_ct_fwd.xyz, fa_world_pos) + _455.fa_ct_fwd.w;\n        float4 _3269 = float4(fa_world_pos, 1.0);\n        float _3275 = dot(_455.fa_ct_vpw, _3269);\n        if (_3275 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3294 = float2(dot(_455.fa_ct_vpx, _3269), dot(_455.fa_ct_vpy, _3269)) / float2(_3275);\n            float _3299 = (_3294.x * 0.5) + 0.5;\n            float _3303;\n            if (_455.fa_ct_a.y > 0.5)\n            {\n                _3303 = (_3294.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3303 = 0.5 - (_3294.y * 0.5);\n            }\n            bool _3319 = _3299 >= 0.0;\n            bool _3325;\n            if (_3319)\n            {\n                _3325 = _3299 < 1.0;\n            }\n            else\n            {\n                _3325 = _3319;\n            }\n            bool _3331;\n            if (_3325)\n            {\n                _3331 = _3303 >= 0.0;\n            }\n            else\n            {\n                _3331 = _3325;\n            }\n            bool _3337;\n            if (_3331)\n            {\n                _3337 = _3303 < 1.0;\n            }\n            else\n            {\n                _3337 = _3331;\n            }\n            if (_3337)\n            {\n                int2 _3353 = clamp(int2(float2(_3299, _3303) * _455.fa_ct_a.zw), int2(0), int2(_455.fa_ct_a.zw) - int2(1));\n                float4 _3361 = fa_screen_tex.read(uint2(_3353), 0);\n                bool _3364 = _3361.w > 0.5;\n                bool _3380;\n                if (_3364)\n                {\n                    _3380 = abs(_3261 - _3361.x) <= (((0.00200000009499490261077880859375 * _3261) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3380 = _3364;\n                }\n                if (_3380)\n                {\n                    rt_hit = true;\n                    rt_vis = _3361.y;\n                    if (_455.fa_ct_b.y > 1.5)\n                    {\n                        float4 _3400 = fa_screen_tex.read(uint2((_3353 + int2(int(_455.fa_ct_a.z), 0))), 0);\n                        float _3401 = _3400.x;\n                        if (_3401 < 16777214.0)\n                        {\n                            tinted = true;\n                            float param = _3401;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3417 = (_455.fa_ct_b.z > 0.5) && (!tinted);\n    if ((!rt_hit) || _3417)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3, _455, fa_shadow_smp, gl_FragCoord, _2183, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3435;\n        if (_3417)\n        {\n            _3435 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3435 = rt_vis;\n        }\n        return _3435;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2183, texture2d<float> fa_screen_tex)\n{\n    bool _4187 = _455.fa_ct_a.x < 0.5;\n    bool _4194;\n    if (!_4187)\n    {\n        _4194 = _2183.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _4194 = _4187;\n    }\n    if (_4194)\n    {\n        return 1.0;\n    }\n    int param = (int(_2183.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _4207 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _4208 = _4207.y;\n    float len = _4208;\n    if (_4208 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _4218 = _455.fa_stereo_px.x > 0.0;\n    bool _4226;\n    if (_4218)\n    {\n        _4226 = gl_FragCoord.x >= _455.fa_stereo_px.x;\n    }\n    else\n    {\n        _4226 = _4218;\n    }\n    float4 _4227;\n    if (_4226)\n    {\n        _4227 = _455.fa_camera_pos_r;\n    }\n    else\n    {\n        _4227 = _455.fa_camera_pos;\n    }\n    float _4238 = length(world - _4227.xyz);\n    float _4247 = 1.0 - smoothstep(0.5 * _455.fa_ct_b.x, _455.fa_ct_b.x, _4238);\n    if (_4247 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _4253 = len;\n    float _4256 = fast::min(_4253, 0.89999997615814208984375 * dist);\n    len = _4256;\n    float _4262 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _4238);\n    float _4267 = _4262 + (0.5 * _4256);\n    float3 _4273 = world + (gn * _4262);\n    float _4275 = fa_shadow_noise(_455, gl_FragCoord);\n    float occ = 0.0;\n    float _4337;\n    for (int k = 0; k < 12; k++)\n    {\n        float _4291 = (float(k) + _4275) * 0.083333335816860198974609375;\n        float3 _4299 = _4273 + (l * (_4291 * len));\n        float4 _4305 = float4(_4299, 1.0);\n        float _4310 = dot(_455.fa_ct_vpw, _4305);\n        if (_4310 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _4328 = float2(dot(_455.fa_ct_vpx, _4305), dot(_455.fa_ct_vpy, _4305)) / float2(_4310);\n        float _4332 = _4328.x * 0.5;\n        float _4333 = _4332 + 0.5;\n        if (_455.fa_ct_a.y > 0.5)\n        {\n            _4337 = (_4328.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _4337 = 0.5 - (_4328.y * 0.5);\n        }\n        bool _4353 = _4333 < 0.0;\n        bool _4360;\n        if (!_4353)\n        {\n            _4360 = _4333 >= 1.0;\n        }\n        else\n        {\n            _4360 = _4353;\n        }\n        bool _4367;\n        if (!_4360)\n        {\n            _4367 = _4337 < 0.0;\n        }\n        else\n        {\n            _4367 = _4360;\n        }\n        bool _4374;\n        if (!_4367)\n        {\n            _4374 = _4337 >= 1.0;\n        }\n        else\n        {\n            _4374 = _4367;\n        }\n        if (_4374)\n        {\n            break;\n        }\n        float4 _4398 = fa_screen_tex.read(uint2(clamp(int2(float2(_4333, _4337) * _455.fa_ct_a.zw), int2(0), int2(_455.fa_ct_a.zw) - int2(1))), 0);\n        if (_4398.w < 0.5)\n        {\n            continue;\n        }\n        float _4416 = (dot(_455.fa_ct_fwd.xyz, _4299) + _455.fa_ct_fwd.w) - _4398.x;\n        if ((_4416 > _4262) && (_4416 < _4267))\n        {\n            occ = fast::max(occ, (1.0 - (_4291 * _4291)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_4333, 0.5 - _4332), fast::min(_4337, 1.0 - _4337))));\n        }\n    }\n    return 1.0 - (occ * _4247);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_shadow(thread const int& n, thread const SurfaceInput& i, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2183, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _4600 = n < 0;\n    bool _4607;\n    if (!_4600)\n    {\n        _4607 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _4607 = _4600;\n    }\n    if (_4607)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _4614 = fa_cl_light(param, _455, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _4629 = fast::normalize(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz);\n        l = _4629;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _4629;\n        float _4635 = fa_shadow_factor(param_2, param_3, fa_rt_slope, fa_rt_tint, _455, fa_shadow_smp, gl_FragCoord, _2183, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        sh = _4635 * dot(fa_rt_tint, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n    }\n    else\n    {\n        if (_4614 < fa_cl_ndir)\n        {\n            int param_4 = _4614;\n            int param_5 = fa_light_base(param_4, _455);\n            l = fast::normalize(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp).xyz);\n        }\n        else\n        {\n            int param_6 = _4614;\n            int param_7 = fa_light_base(param_6, _455);\n            float3 _4664 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp).xyz;\n            float3 _4669 = _4664 - i.world_pos;\n            float _4671 = length(_4669);\n            dist = _4671;\n            float3 _4676 = _4669 / float3(fast::max(_4671, 9.9999997473787516355514526367188e-05));\n            l = _4676;\n            int param_8 = _4614;\n            float3 param_9 = _4664;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _4676;\n            float _4689 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _455, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2183, fa_shadow_tex, fa_screen_tex);\n            sh = _4689 * dot(fa_rt_tint, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n        }\n    }\n    if (_455.fa_ct_a.x > 0.5)\n    {\n        int param_13 = _4614;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17, _455, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2183, fa_screen_tex);\n    }\n    return sh;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _455, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_455.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _3969 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _3969;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _455)\n{\n    return 1.0 + (3.0 * fast::clamp(_455.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _455, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4035 = (1.0 - _455.fa_rpa_tile.w) - _455.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4041 = _455.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4035 > 0.0005000000237487256526947021484375)\n    {\n        if (_4041)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _455.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _455, fa_env_smp, fa_probe_atlas) * _4035;\n            }\n        }\n        else\n        {\n            amb = _455.fa_ambient.xyz * _4035;\n        }\n    }\n    bool _4093 = _455.fa_rpa_tile.w > 0.0;\n    if (_4093)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _455.fa_rpa_tile.xy;\n            float param_4 = _455.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _455, fa_env_smp, fa_probe_atlas) * _455.fa_rpa_tile.w);\n        }\n    }\n    bool _4124 = _455.fa_rpb_tile.w > 0.0;\n    if (_4124)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _455.fa_rpb_tile.xy;\n            float param_7 = _455.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _455, fa_env_smp, fa_probe_atlas) * _455.fa_rpb_tile.w);\n        }\n    }\n    if ((_4041 || _4093) || _4124)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_455);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lighting(thread const SurfaceInput& i, thread const Surface& s, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, constant fa_mesh_fs_params& _455, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2183, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, texture2d<float> fa_probe_atlas, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local, constant fa_material& _4793)\n{\n    float3 _4786 = fast::normalize(s.normal);\n    float3 param = _4793.shadeColor.xyz;\n    float3 _4807 = (fa_param_color(param, _455) * toonShade) * mix(float3(1.0), s.albedo, float3(_4793.shadeFromBase));\n    float _4812 = fast::clamp(_4793.shadingToony, 0.0, 0.999000012874603271484375);\n    float3 lit = float3(0.0);\n    float3 direct = float3(0.0);\n    int _4816 = fa_light_count(fa_cl_ndir, fa_cl_local);\n    float3 _4868;\n    for (int k = 0; k < _4816; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _4831 = fa_light_unshadowed(param_1, param_2, _455, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _4847 = fast::clamp((((dot(_4786, _4831.direction) + _4793.shadingShift) + 1.0) - _4812) / (2.0 - (2.0 * _4812)), 0.0, 1.0);\n        float band = _4847;\n        if (_4847 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _4856 = fa_light_shadow(param_3, param_4, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _455, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2183, fa_shadow_tex, fa_world_pos, fa_screen_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n            band *= _4856;\n        }\n        direct += (_4831.color * band);\n        if (_4831.type == 0)\n        {\n            _4868 = mix(_4807, s.albedo, float3(band));\n        }\n        else\n        {\n            _4868 = s.albedo * band;\n        }\n        lit += (_4868 * _4831.color);\n    }\n    float3 param_5 = _4786;\n    float3 param_6 = float3(0.0, 1.0, 0.0);\n    float3 param_7 = float3(0.0, -1.0, 0.0);\n    float3 _4908 = mix(fa_ambient_light(param_5, _455, fa_env_smp, fa_probe_atlas), (fa_ambient_light(param_6, _455, fa_env_smp, fa_probe_atlas) + fa_ambient_light(param_7, _455, fa_env_smp, fa_probe_atlas)) * 0.5, float3(_4793.ambientFlat)) * s.occlusion;\n    float3 param_8 = _4793.matcapColor.xyz;\n    float3 param_9 = _4793.rimColor.xyz;\n    return (lit + (_4908 * s.albedo)) + (((fa_param_color(param_8, _455) * toonMatcap) + (fa_param_color(param_9, _455) * powr(fast::clamp((1.0 - dot(_4786, i.view_dir)) + _4793.rimLift, 0.0, 1.0), fast::max(_4793.rimPower, 0.001000000047497451305389404296875)))) * (toonRim * mix(float3(1.0), direct + _4908, float3(_4793.rimLighting))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2183)\n{\n    if (_2183.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3142 = int(_2183.fa_shadow_cfg.x + 0.5);\n    float _3152 = dot(world - _2183.fa_shadow_eye.xyz, _2183.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3157 = _3142 > 0;\n    bool _3166;\n    if (_3157)\n    {\n        int param = _3142 - 1;\n        _3166 = _3152 <= fa_shadow_split_at(param, _2183);\n    }\n    else\n    {\n        _3166 = _3157;\n    }\n    if (_3166)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3172 = _3142 > 1;\n        bool _3179;\n        if (_3172)\n        {\n            _3179 = _3152 > _2183.fa_shadow_split.x;\n        }\n        else\n        {\n            _3179 = _3172;\n        }\n        if (_3179)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3185 = _3142 > 2;\n        bool _3192;\n        if (_3185)\n        {\n            _3192 = _3152 > _2183.fa_shadow_split.y;\n        }\n        else\n        {\n            _3192 = _3185;\n        }\n        if (_3192)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3198 = _3142 > 3;\n        bool _3205;\n        if (_3198)\n        {\n            _3205 = _3152 > _2183.fa_shadow_split.z;\n        }\n        else\n        {\n            _3205 = _3198;\n        }\n        if (_3205)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _5027 = int2(frag) & int2(3);\n    int _5030 = _5027.x;\n    int _5033 = _5027.y;\n    int _5034 = _5033 & 1;\n    int _5047 = _5033 >> 1;\n    return (float((4 * ((2 * ((_5030 & 1) ^ _5034)) + _5034)) + ((2 * ((_5030 >> 1) ^ _5047)) + _5047)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _455, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _5069 = _455.fa_retro.z > 0.5;\n    if (_5069)\n    {\n        float3 param = c;\n        float3 _5074 = fa_linear_to_srgb(param);\n        c = _5074;\n    }\n    float _5079 = exp2(_455.fa_retro.x) - 1.0;\n    float _5084;\n    if (_455.fa_retro.y > 0.5)\n    {\n        float _5094;\n        if (gl_FragCoord.x >= _455.fa_stereo_px.x)\n        {\n            _5094 = _455.fa_stereo_px.x;\n        }\n        else\n        {\n            _5094 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_5094, 0.0);\n        _5084 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _5084 = 0.5;\n    }\n    c = floor((c * _5079) + float3(_5084)) / float3(_5079);\n    if (_5069)\n    {\n        float3 param_2 = c;\n        float3 _5124 = fa_srgb_to_linear(param_2);\n        c = _5124;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _455 [[buffer(1)]], constant fa_material& _4793 [[buffer(5)]], constant fa_shadows& _2183 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> matcapTex [[texture(6)]], texture2d<float> rimTex [[texture(7)]], texture2d<float> shadeTex [[texture(8)]], texture2d<float> fa_probe_atlas [[texture(9)]], texture2d<float> fa_light_tex [[texture(10)]], texture2d<float> fa_light_atlas [[texture(11)]], texture2d<float> fa_decal_tex [[texture(12)]], texture2d<float> fa_screen_tex [[texture(13)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler matcapTex_smp [[sampler(2)]], sampler rimTex_smp [[sampler(3)]], sampler shadeTex_smp [[sampler(4)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _6682 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _6682 = -_6682;\n    }\n    float2 param = in.fa_uv;\n    float2 _6169 = fa_retro_uv(param, _455, gl_FragCoord);\n    float4 _6685 = in.fa_vertex_color;\n    bool _6178 = in.fa_vertex_color.w < (-0.5);\n    if (_6178)\n    {\n        _6685 = float4(1.0);\n    }\n    bool _6186 = _455.fa_stereo_px.x > 0.0;\n    bool _6194;\n    if (_6186)\n    {\n        _6194 = gl_FragCoord.x >= _455.fa_stereo_px.x;\n    }\n    else\n    {\n        _6194 = _6186;\n    }\n    float4 _6195;\n    if (_6194)\n    {\n        _6195 = _455.fa_camera_pos_r;\n    }\n    else\n    {\n        _6195 = _455.fa_camera_pos;\n    }\n    float3 _6207 = fast::normalize(_6195.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _455, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _6682, in.fa_world_tangent, _6169, _6685, _6207, short(gl_FrontFacing) };\n    Surface _6215 = fa_standard_surface(param_2, _455, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _6713 = _6215.albedo;\n    float _6714 = _6215.alpha;\n    float3 _6715 = _6215.normal;\n    float _6716 = _6215.metallic;\n    float _6717 = _6215.roughness;\n    float _6718 = _6215.occlusion;\n    float3 _6719 = _6215.emission;\n    float _6720 = _6215.clearcoat;\n    float _6721 = _6215.clearcoat_roughness;\n    float3 _6722 = _6215.sheen_color;\n    float _6723 = _6215.sheen_roughness;\n    float _6724 = _6215.anisotropy;\n    float _6725 = _6215.anisotropy_rotation;\n    float _6726 = _6215.specular;\n    float _6727 = _6215.ior;\n    float3 _6728 = _6215.specular_color;\n    float _6729 = _6215.transmission;\n    float _6730 = _6215.thickness;\n    float3 _6731 = _6215.attenuation_color;\n    float _6732 = _6215.attenuation_distance;\n    float _6733 = _6215.hair;\n    float _6734 = _6215.hair_shift;\n    float _6735 = _6215.hair_secondary_shift;\n    float3 _6736 = _6215.hair_secondary_color;\n    float _6737 = _6215.hair_wrap;\n    float2 _6738 = _6215.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _6682, in.fa_world_tangent, _6169, _6685, _6207, short(gl_FrontFacing) };\n    Surface param_4 = _6215;\n    surface(param_3, param_4, toonShade, toonMatcap, toonRim, _455, shadeTex, shadeTex_smp, matcapTex, matcapTex_smp, rimTex, rimTex_smp);\n    _6713 = param_4.albedo;\n    _6714 = param_4.alpha;\n    _6715 = param_4.normal;\n    _6716 = param_4.metallic;\n    _6717 = param_4.roughness;\n    _6718 = param_4.occlusion;\n    _6719 = param_4.emission;\n    _6720 = param_4.clearcoat;\n    _6721 = param_4.clearcoat_roughness;\n    _6722 = param_4.sheen_color;\n    _6723 = param_4.sheen_roughness;\n    _6724 = param_4.anisotropy;\n    _6725 = param_4.anisotropy_rotation;\n    _6726 = param_4.specular;\n    _6727 = param_4.ior;\n    _6728 = param_4.specular_color;\n    _6729 = param_4.transmission;\n    _6730 = param_4.thickness;\n    _6731 = param_4.attenuation_color;\n    _6732 = param_4.attenuation_distance;\n    _6733 = param_4.hair;\n    _6734 = param_4.hair_shift;\n    _6735 = param_4.hair_secondary_shift;\n    _6736 = param_4.hair_secondary_color;\n    _6737 = param_4.hair_wrap;\n    _6738 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _6682;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _455, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _6713 = param_7;\n    _6715 = param_8;\n    if (_455.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _6713, _6714, _6715, _6716, _6717, _6718, _6719, _6720, _6721, _6722, _6723, _6724, _6725, _6726, _6727, _6728, _6729, _6730, _6731, _6732, _6733, _6734, _6735, _6736, _6737, _6738 };\n        float3 param_10 = _6682;\n        fa_apply_weather(param_9, param_10, fa_footprint, _455, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _6713 = param_9.albedo;\n        _6714 = param_9.alpha;\n        _6715 = param_9.normal;\n        _6716 = param_9.metallic;\n        _6717 = param_9.roughness;\n        _6718 = param_9.occlusion;\n        _6719 = param_9.emission;\n        _6720 = param_9.clearcoat;\n        _6721 = param_9.clearcoat_roughness;\n        _6722 = param_9.sheen_color;\n        _6723 = param_9.sheen_roughness;\n        _6724 = param_9.anisotropy;\n        _6725 = param_9.anisotropy_rotation;\n        _6726 = param_9.specular;\n        _6727 = param_9.ior;\n        _6728 = param_9.specular_color;\n        _6729 = param_9.transmission;\n        _6730 = param_9.thickness;\n        _6731 = param_9.attenuation_color;\n        _6732 = param_9.attenuation_distance;\n        _6733 = param_9.hair;\n        _6734 = param_9.hair_shift;\n        _6735 = param_9.hair_secondary_shift;\n        _6736 = param_9.hair_secondary_color;\n        _6737 = param_9.hair_wrap;\n        _6738 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_6178)\n    {\n        float3 _6259;\n        if (_455.fa_retro.z > 0.5)\n        {\n            float3 param_11 = in.fa_vertex_color.xyz;\n            float3 _6265 = fa_srgb_to_linear(param_11);\n            _6259 = _6265;\n        }\n        else\n        {\n            _6259 = in.fa_vertex_color.xyz;\n        }\n        result = _6259;\n    }\n    else\n    {\n        if (_455.fa_emissive.w > 0.5)\n        {\n            result = _6713;\n        }\n        else\n        {\n            float3 _6284 = _6715;\n            float3 _6285 = fast::normalize(_6284);\n            _6715 = _6285;\n            SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _6682, in.fa_world_tangent, _6169, _6685, _6207, short(gl_FrontFacing) };\n            Surface param_13 = Surface{ _6713, _6714, _6285, _6716, _6717, _6718, _6719, _6720, _6721, _6722, _6723, _6724, _6725, _6726, _6727, _6728, _6729, _6730, _6731, _6732, _6733, _6734, _6735, _6736, _6737, _6738 };\n            float3 _6296 = lighting(param_12, param_13, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, toonShade, toonMatcap, toonRim, _455, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2183, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, fa_probe_atlas, in.fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local, _4793);\n            result = _6296;\n        }\n    }\n    if (!_6178)\n    {\n        result += _6719;\n    }\n    float3 param_14 = result;\n    float3 param_15 = in.fa_world_pos;\n    result = fa_shadow_debug(param_14, param_15, _2183);\n    bool _6314 = _455.fa_fog.w > 0.0;\n    bool _6321;\n    if (!_6314)\n    {\n        _6321 = _455.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _6321 = _6314;\n    }\n    if (_6321)\n    {\n        bool _6337;\n        if (_6186)\n        {\n            _6337 = gl_FragCoord.x >= _455.fa_stereo_px.x;\n        }\n        else\n        {\n            _6337 = _6186;\n        }\n        float4 _6338;\n        if (_6337)\n        {\n            _6338 = _455.fa_camera_pos_r;\n        }\n        else\n        {\n            _6338 = _455.fa_camera_pos;\n        }\n        float3 _6348 = in.fa_world_pos - _6338.xyz;\n        float _6354 = dot(_6348, _455.fa_fog_c.xyz);\n        bool _6358 = _455.fa_fog_c.w > 0.5;\n        float _6359;\n        if (_6358)\n        {\n            _6359 = _6354;\n        }\n        else\n        {\n            _6359 = length(_6348);\n        }\n        float _6371 = _6359 - _455.fa_fog_b.x;\n        if (_6371 > 0.0)\n        {\n            float _6380 = _455.fa_fog.w * _6371;\n            float tau = _6380 * _6380;\n            if (_455.fa_fog_b.y > 0.0)\n            {\n                float _6396;\n                if (_6358)\n                {\n                    _6396 = in.fa_world_pos.y - (_455.fa_fog_c.y * _6354);\n                }\n                else\n                {\n                    bool _6416;\n                    if (_6186)\n                    {\n                        _6416 = gl_FragCoord.x >= _455.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _6416 = _6186;\n                    }\n                    float4 _6417;\n                    if (_6416)\n                    {\n                        _6417 = _455.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _6417 = _455.fa_camera_pos;\n                    }\n                    _6396 = _6417.y;\n                }\n                float _6436 = mix(_6396, in.fa_world_pos.y, fast::clamp(_455.fa_fog_b.x / _6359, 0.0, 1.0));\n                float _6440 = in.fa_world_pos.y - _6436;\n                float _6445 = _6436 - _455.fa_fog_b.z;\n                float _6450 = in.fa_world_pos.y - _455.fa_fog_b.z;\n                bool _6453 = _6445 <= 0.0;\n                bool _6454 = !_6453;\n                bool _6460;\n                if (_6454)\n                {\n                    _6460 = _455.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6460 = _6453;\n                }\n                float _6461;\n                if (_6460)\n                {\n                    _6461 = _455.fa_fog_b.y;\n                }\n                else\n                {\n                    _6461 = _455.fa_fog_b.y * exp(-fast::min(_455.fa_fog_b.w * _6445, 80.0));\n                }\n                bool _6488;\n                if (_6454)\n                {\n                    _6488 = _455.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6488 = _6453;\n                }\n                float _6489;\n                if (_6488)\n                {\n                    _6489 = _455.fa_fog_b.y * _6445;\n                }\n                else\n                {\n                    _6489 = (_455.fa_fog_b.y * (1.0 - exp(-fast::min(_455.fa_fog_b.w * _6445, 80.0)))) / _455.fa_fog_b.w;\n                }\n                bool _6514 = _6450 <= 0.0;\n                bool _6521;\n                if (!_6514)\n                {\n                    _6521 = _455.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _6521 = _6514;\n                }\n                float _6522;\n                if (_6521)\n                {\n                    _6522 = _455.fa_fog_b.y * _6450;\n                }\n                else\n                {\n                    _6522 = (_455.fa_fog_b.y * (1.0 - exp(-fast::min(_455.fa_fog_b.w * _6450, 80.0)))) / _455.fa_fog_b.w;\n                }\n                float _6549;\n                if (abs(_6440) < 0.001000000047497451305389404296875)\n                {\n                    _6549 = _6461;\n                }\n                else\n                {\n                    _6549 = (_6522 - _6489) / _6440;\n                }\n                tau += (_6371 * fast::max(_6549, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_455.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_6359 - _455.fa_retro_b.x) / fast::max(_455.fa_retro_b.y - _455.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _455.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_455.fa_retro.x > 0.0)\n    {\n        float3 param_16 = result;\n        float3 _6619 = fa_retro_depth(param_16, _455, gl_FragCoord);\n        result = _6619;\n    }\n    out.fa_frag_color = float4(result, _6714);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_455",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2183",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4793",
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          }
        ]
      }
    },
    "mesh_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _210 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_210 >> 16) & 255), float((_210 >> 8) & 255), float(_210 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _416)\n{\n    int _419 = int(_416.fa_skin_info.y);\n    return (_419 == (-2)) ? fa_anim_header : _419;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _416, thread uint& gl_VertexIndex)\n{\n    int _429 = fa_morph_header(fa_anim_header, _416);\n    if (_429 < 0)\n    {\n        return;\n    }\n    int param = _429;\n    float4 _438 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _444 = min(int(_438.x), 64);\n    int _448 = int(_438.y);\n    int _453 = max(int(_438.z), 1);\n    int _457 = int(_438.w);\n    int _460 = _457 & 1;\n    int _461 = 1 + _460;\n    int _465 = _461 + ((_457 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _448)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _504;\n    for (int i = 0; i < _444; i++)\n    {\n        int param_1 = (_429 + 1) + (i >> 1);\n        float4 _499 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _504 = _499.xy;\n        }\n        else\n        {\n            _504 = _499.zw;\n        }\n        int _522 = ((int(_504.x) * _448) + int(gl_VertexIndex)) * _465;\n        int param_2 = _522;\n        int param_3 = _453;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _504.y);\n        if (shading)\n        {\n            if (_460 != 0)\n            {\n                int param_4 = _522 + 1;\n                int param_5 = _453;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _504.y);\n            }\n            if ((_457 & 2) != 0)\n            {\n                int param_6 = _522 + _461;\n                int param_7 = _453;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _504.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _581 = tangent;\n    float3 _583 = _581.xyz + dt;\n    tangent.x = _583.x;\n    tangent.y = _583.y;\n    tangent.z = _583.z;\n    bool _597;\n    if (shading)\n    {\n        _597 = int(_416.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _597 = shading;\n    }\n    if (_597)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_457 & 2) != 0)\n        {\n            float4 _613 = tangent;\n            float4 _615 = tangent;\n            float4 _620 = tangent;\n            float3 _622 = _620.xyz * rsqrt(fast::max(dot(_613.xyz, _615.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _622.x;\n            tangent.y = _622.y;\n            tangent.z = _622.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _416, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _416, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _103)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _103.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex)\n{\n    bool _111 = _103.fa_stereo.x > 0.5;\n    bool _121;\n    if (_111)\n    {\n        _121 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _121 = _111;\n    }\n    float4x4 _123;\n    if (_121)\n    {\n        _123 = _103.fa_view_proj_r;\n    }\n    else\n    {\n        _123 = _103.fa_view_proj;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex, constant fa_material_vs& _337)\n{\n    float _341 = fast::max(_337.outlineWidth, 0.0);\n    float _345 = length(v.world_normal);\n    if ((_341 <= 0.0) || (_345 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_345)) * _341);\n    return fa_view_proj_eye(_103, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _103)\n{\n    bool _140 = _103.fa_retro.x > 0.0;\n    bool _147;\n    if (_140)\n    {\n        _147 = p.w > 0.0;\n    }\n    else\n    {\n        _147 = _140;\n    }\n    if (_147)\n    {\n        float2 _160 = float2(_103.fa_retro.x * _103.fa_retro.y, _103.fa_retro.x) * 0.5;\n        float4 _161 = p;\n        float _164 = p.w;\n        float _175 = p.w;\n        float2 _176 = (floor(((_161.xy / float2(_164)) * _160) + float2(0.5)) / _160) * _175;\n        p.x = _176.x;\n        p.y = _176.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _103)\n{\n    float2 _188;\n    if (_103.fa_retro.z > 0.5)\n    {\n        _188 = uv * p.w;\n    }\n    else\n    {\n        _188 = uv;\n    }\n    return _188;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex, constant fa_material_vs& _337, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _654 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _103);\n    float3 _872 = _654.world_pos;\n    fa_world_pos = _872;\n    fa_world_normal = _654.world_normal;\n    fa_world_tangent = _654.world_tangent;\n    fa_vertex_color = _654.color;\n    float4 clip = fa_view_proj_eye(_103, gl_InstanceIndex) * float4(_872, 1.0);\n    if (_103.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _654;\n        float4 param_7 = clip;\n        float3 param_8 = _872;\n        float4 _695 = fa_outline_hull(param_6, param_7, param_8, _103, gl_InstanceIndex, _337);\n        clip = _695;\n        fa_vertex_color = float4(_337.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _706 = fa_retro_snap(param_9, _103);\n    clip = _706;\n    float2 param_10 = _654.uv;\n    float4 param_11 = _706;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _103);\n    float inside = 1.0;\n    if (_103.fa_stereo.x > 0.5)\n    {\n        float _725 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _893 = clip;\n        inside = _893.w + (_725 * _893.x);\n        _893.x = (0.5 * _893.x) + ((0.5 * _725) * _893.w);\n        clip = _893;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _103 [[buffer(0)]], constant fa_skin& _416 [[buffer(3)]], constant fa_material_vs& _337 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _416, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _103, gl_InstanceIndex, _337, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_99",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_307",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_389",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_455",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2183",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4793",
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
          },
          {
            "slot": 15,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_455",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2183",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4793",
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
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _453)\n{\n    int _678 = int(_453.fa_skin_info.y);\n    return (_678 == (-2)) ? fa_anim_header : _678;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _453, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _688 = fa_morph_header(fa_anim_header, _453);\n    if (_688 < 0)\n    {\n        return;\n    }\n    int param = _688;\n    float4 _697 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _703 = min(int(_697.x), 64);\n    int _707 = int(_697.y);\n    int _712 = max(int(_697.z), 1);\n    int _716 = int(_697.w);\n    int _719 = _716 & 1;\n    int _720 = 1 + _719;\n    int _724 = _720 + ((_716 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _707)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _763;\n    for (int i = 0; i < _703; i++)\n    {\n        int param_1 = (_688 + 1) + (i >> 1);\n        float4 _758 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _763 = _758.xy;\n        }\n        else\n        {\n            _763 = _758.zw;\n        }\n        int _781 = ((int(_763.x) * _707) + int(gl_VertexIndex)) * _724;\n        int param_2 = _781;\n        int param_3 = _712;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _763.y);\n        if (shading)\n        {\n            if (_719 != 0)\n            {\n                int param_4 = _781 + 1;\n                int param_5 = _712;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _763.y);\n            }\n            if ((_716 & 2) != 0)\n            {\n                int param_6 = _781 + _720;\n                int param_7 = _712;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _763.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _840 = tangent;\n    float3 _842 = _840.xyz + dt;\n    tangent.x = _842.x;\n    tangent.y = _842.y;\n    tangent.z = _842.z;\n    bool _856;\n    if (shading)\n    {\n        _856 = int(_453.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _856 = shading;\n    }\n    if (_856)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_716 & 2) != 0)\n        {\n            float4 _872 = tangent;\n            float4 _874 = tangent;\n            float4 _879 = tangent;\n            float3 _881 = _879.xyz * rsqrt(fast::max(dot(_872.xyz, _874.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _881.x;\n            tangent.y = _881.y;\n            tangent.z = _881.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _453, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _453, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _419 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _419) & 65535u);\n    return float((weights[i >> 1] >> _419) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _453)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_453.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _466 = int(_453.fa_skin_layout.x);\n    if (_466 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _483 = as_type<float>(weights[i]);\n            int _496 = base + ((int(joints[i]) + ((_483 < 0.0) ? 256 : 0)) * 3);\n            float _499 = abs(_483);\n            int param = _496;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _499);\n            int param_1 = _496 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _499);\n            int param_2 = _496 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _499);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _466)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _550 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_550 == 0.0)\n            {\n                break;\n            }\n            int _561 = base + (param_6 * 3);\n            total += _550;\n            int param_7 = _561;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _550);\n            int param_8 = _561 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _550);\n            int param_9 = _561 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _550);\n        }\n        if ((_466 < 8) && (total > 0.0))\n        {\n            float4 _599 = float4(total);\n            r0 /= _599;\n            r1 /= _599;\n            r2 /= _599;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _273 = cross(model[1].xyz, model[2].xyz);\n    float _277 = (dot(model[0].xyz, _273) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_273 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _277, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _277), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _126 = _119.fa_stereo.x > 0.5;\n    bool _136;\n    if (_126)\n    {\n        _136 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _136 = _126;\n    }\n    float4x4 _138;\n    if (_136)\n    {\n        _138 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _138 = _119.fa_view_proj;\n    }\n    return _138;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, constant fa_material_vs& _352)\n{\n    float _356 = fast::max(_352.outlineWidth, 0.0);\n    float _360 = length(v.world_normal);\n    if ((_356 <= 0.0) || (_360 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_360)) * _356);\n    return fa_view_proj_eye(_119, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _155 = _119.fa_retro.x > 0.0;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / float2(_179)) * _175) + float2(0.5)) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _203;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, constant fa_material_vs& _352, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _913 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1141 = _913.world_pos;\n    fa_world_pos = _1141;\n    fa_world_normal = _913.world_normal;\n    fa_world_tangent = _913.world_tangent;\n    fa_vertex_color = _913.color;\n    float4 clip = fa_view_proj_eye(_119, gl_InstanceIndex) * float4(_1141, 1.0);\n    if (_119.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _913;\n        float4 param_7 = clip;\n        float3 param_8 = _1141;\n        float4 _954 = fa_outline_hull(param_6, param_7, param_8, _119, gl_InstanceIndex, _352);\n        clip = _954;\n        fa_vertex_color = float4(_352.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _965 = fa_retro_snap(param_9, _119);\n    clip = _965;\n    float2 param_10 = _913.uv;\n    float4 param_11 = _965;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _119);\n    float inside = 1.0;\n    if (_119.fa_stereo.x > 0.5)\n    {\n        float _984 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1174 = clip;\n        inside = _1174.w + (_984 * _1174.x);\n        _1174.x = (0.5 * _1174.x) + ((0.5 * _984) * _1174.w);\n        clip = _1174;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_skin& _453 [[buffer(3)]], constant fa_material_vs& _352 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _453, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1098 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _453);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1098;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _119, gl_InstanceIndex, _352, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_115",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_322",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_426",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_455",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2183",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_4793",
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
          },
          {
            "slot": 15,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          }
        ]
      },
      "fsFrom": "mesh"
    },
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _88)\n{\n    return _88.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _88)\n{\n    float3 _250 = cross(model[1].xyz, model[2].xyz);\n    float _254 = (dot(model[0].xyz, _250) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_250 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _254, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _254), texcoord0 * _88.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _88, thread uint& gl_InstanceIndex)\n{\n    bool _97 = _88.fa_stereo.x > 0.5;\n    bool _107;\n    if (_97)\n    {\n        _107 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _107 = _97;\n    }\n    float4x4 _109;\n    if (_107)\n    {\n        _109 = _88.fa_view_proj_r;\n    }\n    else\n    {\n        _109 = _88.fa_view_proj;\n    }\n    return _109;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _88, thread uint& gl_InstanceIndex, constant fa_material_vs& _327)\n{\n    float _331 = fast::max(_327.outlineWidth, 0.0);\n    float _335 = length(v.world_normal);\n    if ((_331 <= 0.0) || (_335 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_335)) * _331);\n    return fa_view_proj_eye(_88, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _88)\n{\n    bool _125 = _88.fa_retro.x > 0.0;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_88.fa_retro.x * _88.fa_retro.y, _88.fa_retro.x) * 0.5;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / float2(_149)) * _145) + float2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _88)\n{\n    float2 _173;\n    if (_88.fa_retro.z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _88, thread uint& gl_InstanceIndex, constant fa_material_vs& _327, constant fa_vel_params& _424, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _428;\n    if (has_prev)\n    {\n        _428 = _424.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _428 = has_prev;\n    }\n    fa_vtime = fa_time_now(_88);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _443 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _88);\n    float3 _716 = _443.world_pos;\n    float4 _453 = float4(_716, 1.0);\n    fa_world_pos = _716;\n    fa_world_normal = _443.world_normal;\n    fa_world_tangent = _443.world_tangent;\n    fa_vertex_color = _443.color;\n    float4 clip = fa_view_proj_eye(_88, gl_InstanceIndex) * _453;\n    float3 seen = _716;\n    if (_88.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _443;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _487 = fa_outline_hull(param_6, param_7, param_8, _88, gl_InstanceIndex, _327);\n        seen = param_8;\n        clip = _487;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _492 = fa_retro_snap(param_9, _88);\n    clip = _492;\n    float2 param_10 = _443.uv;\n    float4 param_11 = _492;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _88);\n    fa_pre_depth = -(_88.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_88.fa_light_vp[0].x, _88.fa_light_vp[1].x, _88.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_88.fa_light_vp[0].y, _88.fa_light_vp[1].y, _88.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_88.fa_light_vp[0].z, _88.fa_light_vp[1].z, _88.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_428)\n    {\n        float4 _556 = float4(position, 1.0);\n        fa_vel_cur = float3((_424.fa_vel_vp * _453).xyw);\n        fa_vel_prev = float3((_424.fa_vel_prev_vp * float4((_716 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _556).xyz) - (model * _556).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _88 [[buffer(0)]], constant fa_vel_params& _424 [[buffer(2)]], constant fa_material_vs& _327 [[buffer(4)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _88, gl_InstanceIndex, _327, _424, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _193, thread float4& gl_FragCoord)\n{\n    float2 _286;\n    if (_193.fa_retro_b.z > 0.5)\n    {\n        _286 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _286 = uv;\n    }\n    return _286;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _270 = fa_linear_to_srgb(param);\n        c = _270;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _278 = fa_srgb_to_linear(param_1);\n            c = _278;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _73;\n    if (bool(i.front_facing))\n    {\n        _73 = i.world_normal;\n    }\n    else\n    {\n        _73 = -i.world_normal;\n    }\n    float3 _98 = fast::normalize(i.world_tangent.xyz - (_73 * dot(_73, i.world_tangent.xyz)));\n    float3 _126 = fast::normalize(((_98 * m.x) + ((cross(_73, _98) * i.world_tangent.w) * m.y)) + (_73 * m.z));\n    float3 _129;\n    if (bool(i.front_facing))\n    {\n        _129 = _126;\n    }\n    else\n    {\n        _129 = -_126;\n    }\n    return _129;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _193, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_193.fa_env_horizon.w));\n    float param = _193.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _331 = fa_tex_fix(param_2, param_3);\n    float4 _1096 = base_t;\n    _1096.x = _331.x;\n    _1096.y = _331.y;\n    _1096.z = _331.z;\n    base_t = _1096;\n    float4 _347 = (_1096 * _193.fa_base_color) * i.vertex_color;\n    float3 _1037 = i.world_normal;\n    float2 _1060 = float2(0.0);\n    if (_193.fa_maps.z > 0.5)\n    {\n        float param_4 = _193.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_193.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _386 = fa_tex_fix(param_6, param_7);\n        float3 m = (_386 * 2.0) - float3(1.0);\n        bool _394 = _193.fa_layers_f.w > 0.5;\n        bool _401;\n        if (_394)\n        {\n            _401 = _193.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _401 = _394;\n        }\n        if (_401)\n        {\n            _1060 = m.xy;\n        }\n        else\n        {\n            float3 _410 = m;\n            float2 _412 = _410.xy * _193.fa_maps.x;\n            float3 _1104 = _410;\n            _1104.x = _412.x;\n            _1104.y = _412.y;\n            m = _1104;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1104;\n            _1037 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_193.fa_env_horizon.w));\n    float param_10 = _193.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _443 = fa_tex_fix(param_12, param_13);\n    float4 _1107 = mrt;\n    _1107.x = _443.x;\n    _1107.y = _443.y;\n    _1107.z = _443.z;\n    mrt = _1107;\n    float4 _474 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_193.fa_env_horizon.w));\n    float param_14 = _193.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _474.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _486 = fa_tex_fix(param_16, param_17);\n    float param_18 = _193.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_193.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _518 = fa_tex_fix(param_20, param_21);\n    float _1042 = _193.fa_layers_a.x;\n    float _1043 = _193.fa_layers_a.y;\n    float _1046 = _193.fa_layers_a.z;\n    float _1045 = _193.fa_layers_b.w;\n    float _1048 = _193.fa_layers_c.x;\n    if (_193.fa_layers_c.z > 0.5)\n    {\n        if (mod(_193.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1042 *= _486.y;\n            _1043 *= _486.z;\n            _1045 *= _474.w;\n        }\n        if (_193.fa_layers_c.z > 1.5)\n        {\n            _1046 *= mrt.x;\n            _1048 *= mrt.w;\n        }\n    }\n    return Surface{ _347.xyz, _347.w, _1037, fast::clamp(_193.fa_pbr.x * _443.z, 0.0, 1.0), fast::clamp(_193.fa_pbr.y * _443.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_193.fa_maps.y * (_486.x - 1.0)), _193.fa_emissive.xyz + (_193.fa_model_emissive.xyz * _518), _1042, _1043, _193.fa_layers_b.xyz, _1045, _1046, _193.fa_layers_a.w, _1048, _193.fa_layers_c.y, _193.fa_layers_d.xyz, _193.fa_tr_a.x, _193.fa_tr_a.y, _193.fa_tr_b.xyz, _193.fa_tr_a.z, _193.fa_layers_e.x, _193.fa_layers_e.y, _193.fa_layers_e.z, _193.fa_layers_f.xyz, _193.fa_layers_e.w, _1060 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, texture2d<float> shadeTex, sampler shadeTex_smp, constant fa_mesh_fs_params& _193, texture2d<float> matcapTex, sampler matcapTex_smp, texture2d<float> rimTex, sampler rimTex_smp)\n{\n    float3 _142 = fast::normalize(s.normal);\n    float3 _157 = fast::normalize(float3(i.view_dir.z, 0.0, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = shadeTex.sample(shadeTex_smp, i.uv, bias(_193.fa_env_horizon.w)).xyz;\n    toonMatcap = matcapTex.sample(matcapTex_smp, ((float2(dot(_157, _142), -dot(cross(i.view_dir, _157), _142)) * 0.49500000476837158203125) + float2(0.5)), bias(_193.fa_env_horizon.w)).xyz;\n    toonRim = rimTex.sample(rimTex_smp, i.uv, bias(_193.fa_env_horizon.w)).xyz;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _193 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> matcapTex [[texture(5)]], texture2d<float> rimTex [[texture(6)]], texture2d<float> shadeTex [[texture(7)]], sampler fa_smp [[sampler(0)]], sampler matcapTex_smp [[sampler(2)]], sampler rimTex_smp [[sampler(3)]], sampler shadeTex_smp [[sampler(4)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _908 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _908 = -_908;\n    }\n    float2 param = in.fa_uv;\n    float2 _688 = fa_retro_uv(param, _193, gl_FragCoord);\n    bool _696 = _193.fa_stereo_px.x > 0.0;\n    bool _704;\n    if (_696)\n    {\n        _704 = gl_FragCoord.x >= _193.fa_stereo_px.x;\n    }\n    else\n    {\n        _704 = _696;\n    }\n    float4 _705;\n    if (_704)\n    {\n        _705 = _193.fa_camera_pos_r;\n    }\n    else\n    {\n        _705 = _193.fa_camera_pos;\n    }\n    float3 _718 = fast::normalize(_705.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _908, in.fa_world_tangent, _688, in.fa_vertex_color, _718, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _908, in.fa_world_tangent, _688, in.fa_vertex_color, _718, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _193, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, toonShade, toonMatcap, toonRim, shadeTex, shadeTex_smp, _193, matcapTex, matcapTex_smp, rimTex, rimTex_smp);\n    float3 _733 = fast::normalize(param_3.normal);\n    float3 _748 = fast::normalize(float3(dot(in.fa_pre_r0, _733), dot(in.fa_pre_r1, _733), dot(in.fa_pre_r2, _733)));\n    float _760 = _748.z;\n    float2 e = _748.xy / float2((abs(_748.x) + abs(_748.y)) + abs(_760));\n    if (_760 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _802 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _809;\n    if (_802)\n    {\n        _809 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _809 = _802;\n    }\n    if (_809)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_193",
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
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 7,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _231 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_231 >> 16) & 255), float((_231 >> 8) & 255), float(_231 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _441)\n{\n    int _444 = int(_441.fa_skin_info.y);\n    return (_444 == (-2)) ? fa_anim_header : _444;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex)\n{\n    int _454 = fa_morph_header(fa_anim_header, _441);\n    if (_454 < 0)\n    {\n        return;\n    }\n    int param = _454;\n    float4 _463 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _469 = min(int(_463.x), 64);\n    int _473 = int(_463.y);\n    int _478 = max(int(_463.z), 1);\n    int _482 = int(_463.w);\n    int _485 = _482 & 1;\n    int _486 = 1 + _485;\n    int _490 = _486 + ((_482 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _473)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _529;\n    for (int i = 0; i < _469; i++)\n    {\n        int param_1 = (_454 + 1) + (i >> 1);\n        float4 _524 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _529 = _524.xy;\n        }\n        else\n        {\n            _529 = _524.zw;\n        }\n        int _547 = ((int(_529.x) * _473) + int(gl_VertexIndex)) * _490;\n        int param_2 = _547;\n        int param_3 = _478;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _529.y);\n        if (shading)\n        {\n            if (_485 != 0)\n            {\n                int param_4 = _547 + 1;\n                int param_5 = _478;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _529.y);\n            }\n            if ((_482 & 2) != 0)\n            {\n                int param_6 = _547 + _486;\n                int param_7 = _478;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _529.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _606 = tangent;\n    float3 _608 = _606.xyz + dt;\n    tangent.x = _608.x;\n    tangent.y = _608.y;\n    tangent.z = _608.z;\n    bool _622;\n    if (shading)\n    {\n        _622 = int(_441.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _622 = shading;\n    }\n    if (_622)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_482 & 2) != 0)\n        {\n            float4 _638 = tangent;\n            float4 _640 = tangent;\n            float4 _645 = tangent;\n            float3 _647 = _645.xyz * rsqrt(fast::max(dot(_638.xyz, _640.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _647.x;\n            tangent.y = _647.y;\n            tangent.z = _647.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _125)\n{\n    return _125.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _125)\n{\n    float3 _285 = cross(model[1].xyz, model[2].xyz);\n    float _289 = (dot(model[0].xyz, _285) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_285 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _289, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _289), texcoord0 * _125.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _125, thread uint& gl_InstanceIndex)\n{\n    bool _133 = _125.fa_stereo.x > 0.5;\n    bool _143;\n    if (_133)\n    {\n        _143 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _143 = _133;\n    }\n    float4x4 _145;\n    if (_143)\n    {\n        _145 = _125.fa_view_proj_r;\n    }\n    else\n    {\n        _145 = _125.fa_view_proj;\n    }\n    return _145;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _125, thread uint& gl_InstanceIndex, constant fa_material_vs& _362)\n{\n    float _366 = fast::max(_362.outlineWidth, 0.0);\n    float _370 = length(v.world_normal);\n    if ((_366 <= 0.0) || (_370 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_370)) * _366);\n    return fa_view_proj_eye(_125, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _125)\n{\n    bool _161 = _125.fa_retro.x > 0.0;\n    bool _168;\n    if (_161)\n    {\n        _168 = p.w > 0.0;\n    }\n    else\n    {\n        _168 = _161;\n    }\n    if (_168)\n    {\n        float2 _181 = float2(_125.fa_retro.x * _125.fa_retro.y, _125.fa_retro.x) * 0.5;\n        float4 _182 = p;\n        float _185 = p.w;\n        float _196 = p.w;\n        float2 _197 = (floor(((_182.xy / float2(_185)) * _181) + float2(0.5)) / _181) * _196;\n        p.x = _197.x;\n        p.y = _197.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _125)\n{\n    float2 _209;\n    if (_125.fa_retro.z > 0.5)\n    {\n        _209 = uv * p.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _674 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _679 = min(int(_674.x), 64);\n    int _683 = int(_674.y);\n    int _688 = max(int(_674.z), 1);\n    int _692 = int(_674.w);\n    int _700 = (1 + (_692 & 1)) + ((_692 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _683)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _731;\n    for (int i = 0; i < _679; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _726 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _731 = _726.xy;\n        }\n        else\n        {\n            _731 = _726.zw;\n        }\n        int param_2 = ((int(_731.x) * _683) + int(gl_VertexIndex)) * _700;\n        int param_3 = _688;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _731.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex)\n{\n    int _767 = int(_441.fa_skin_info.z);\n    int hp = _767;\n    if (_767 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _441);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _125, thread uint& gl_InstanceIndex, constant fa_material_vs& _362, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex, constant fa_vel_params& _876, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _880;\n    if (has_prev)\n    {\n        _880 = _876.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _880 = has_prev;\n    }\n    fa_vtime = fa_time_now(_125);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _895 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _125);\n    float3 _1186 = _895.world_pos;\n    float4 _905 = float4(_1186, 1.0);\n    fa_world_pos = _1186;\n    fa_world_normal = _895.world_normal;\n    fa_world_tangent = _895.world_tangent;\n    fa_vertex_color = _895.color;\n    float4 clip = fa_view_proj_eye(_125, gl_InstanceIndex) * _905;\n    float3 seen = _1186;\n    if (_125.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _895;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _939 = fa_outline_hull(param_6, param_7, param_8, _125, gl_InstanceIndex, _362);\n        seen = param_8;\n        clip = _939;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _944 = fa_retro_snap(param_9, _125);\n    clip = _944;\n    float2 param_10 = _895.uv;\n    float4 param_11 = _944;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _125);\n    fa_pre_depth = -(_125.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_125.fa_light_vp[0].x, _125.fa_light_vp[1].x, _125.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_125.fa_light_vp[0].y, _125.fa_light_vp[1].y, _125.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_125.fa_light_vp[0].z, _125.fa_light_vp[1].z, _125.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_880)\n    {\n        float4 _1007 = float4(position, 1.0);\n        fa_vel_cur = float3((_876.fa_vel_vp * _905).xyw);\n        fa_vel_prev = float3((_876.fa_vel_prev_vp * float4((_1186 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _1007).xyz) - (model * _1007).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _125 [[buffer(0)]], constant fa_vel_params& _876 [[buffer(2)]], constant fa_skin& _441 [[buffer(3)]], constant fa_material_vs& _362 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _125, gl_InstanceIndex, _362, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex, _876, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_122",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_333",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_415",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_851",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_193",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_193",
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _254 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_254 >> 16) & 255), float((_254 >> 8) & 255), float(_254 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _486)\n{\n    int _927 = int(_486.fa_skin_info.y);\n    return (_927 == (-2)) ? fa_anim_header : _927;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _937 = fa_morph_header(fa_anim_header, _486);\n    if (_937 < 0)\n    {\n        return;\n    }\n    int param = _937;\n    float4 _946 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _952 = min(int(_946.x), 64);\n    int _956 = int(_946.y);\n    int _961 = max(int(_946.z), 1);\n    int _965 = int(_946.w);\n    int _968 = _965 & 1;\n    int _969 = 1 + _968;\n    int _973 = _969 + ((_965 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _956)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _1012;\n    for (int i = 0; i < _952; i++)\n    {\n        int param_1 = (_937 + 1) + (i >> 1);\n        float4 _1007 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1012 = _1007.xy;\n        }\n        else\n        {\n            _1012 = _1007.zw;\n        }\n        int _1030 = ((int(_1012.x) * _956) + int(gl_VertexIndex)) * _973;\n        int param_2 = _1030;\n        int param_3 = _961;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1012.y);\n        if (shading)\n        {\n            if (_968 != 0)\n            {\n                int param_4 = _1030 + 1;\n                int param_5 = _961;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _1012.y);\n            }\n            if ((_965 & 2) != 0)\n            {\n                int param_6 = _1030 + _969;\n                int param_7 = _961;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _1012.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1089 = tangent;\n    float3 _1091 = _1089.xyz + dt;\n    tangent.x = _1091.x;\n    tangent.y = _1091.y;\n    tangent.z = _1091.z;\n    bool _1105;\n    if (shading)\n    {\n        _1105 = int(_486.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1105 = shading;\n    }\n    if (_1105)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_965 & 2) != 0)\n        {\n            float4 _1121 = tangent;\n            float4 _1123 = tangent;\n            float4 _1128 = tangent;\n            float3 _1130 = _1128.xyz * rsqrt(fast::max(dot(_1121.xyz, _1123.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1130.x;\n            tangent.y = _1130.y;\n            tangent.z = _1130.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _486, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _452 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _452) & 65535u);\n    return float((weights[i >> 1] >> _452) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_486.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _498 = int(_486.fa_skin_layout.x);\n    if (_498 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _515 = as_type<float>(weights[i]);\n            int _528 = base + ((int(joints[i]) + ((_515 < 0.0) ? 256 : 0)) * 3);\n            float _531 = abs(_515);\n            int param = _528;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _531);\n            int param_1 = _528 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _531);\n            int param_2 = _528 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _531);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _498)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _582 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_582 == 0.0)\n            {\n                break;\n            }\n            int _593 = base + (param_6 * 3);\n            total += _582;\n            int param_7 = _593;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _582);\n            int param_8 = _593 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _582);\n            int param_9 = _593 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _582);\n        }\n        if ((_498 < 8) && (total > 0.0))\n        {\n            float4 _631 = float4(total);\n            r0 /= _631;\n            r1 /= _631;\n            r2 /= _631;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _149)\n{\n    return _149.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _149)\n{\n    float3 _308 = cross(model[1].xyz, model[2].xyz);\n    float _312 = (dot(model[0].xyz, _308) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_308 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _312, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _312), texcoord0 * _149.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _149, thread uint& gl_InstanceIndex)\n{\n    bool _156 = _149.fa_stereo.x > 0.5;\n    bool _166;\n    if (_156)\n    {\n        _166 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _166 = _156;\n    }\n    float4x4 _168;\n    if (_166)\n    {\n        _168 = _149.fa_view_proj_r;\n    }\n    else\n    {\n        _168 = _149.fa_view_proj;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _149, thread uint& gl_InstanceIndex, constant fa_material_vs& _385)\n{\n    float _389 = fast::max(_385.outlineWidth, 0.0);\n    float _393 = length(v.world_normal);\n    if ((_389 <= 0.0) || (_393 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_393)) * _389);\n    return fa_view_proj_eye(_149, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _149)\n{\n    bool _184 = _149.fa_retro.x > 0.0;\n    bool _191;\n    if (_184)\n    {\n        _191 = p.w > 0.0;\n    }\n    else\n    {\n        _191 = _184;\n    }\n    if (_191)\n    {\n        float2 _204 = float2(_149.fa_retro.x * _149.fa_retro.y, _149.fa_retro.x) * 0.5;\n        float4 _205 = p;\n        float _208 = p.w;\n        float _219 = p.w;\n        float2 _220 = (floor(((_205.xy / float2(_208)) * _204) + float2(0.5)) / _204) * _219;\n        p.x = _220.x;\n        p.y = _220.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _149)\n{\n    float2 _232;\n    if (_149.fa_retro.z > 0.5)\n    {\n        _232 = uv * p.w;\n    }\n    else\n    {\n        _232 = uv;\n    }\n    return _232;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_486.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _716 = int(_486.fa_skin_layout.x);\n    if (_716 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _733 = as_type<float>(weights[i]);\n            int _745 = base + ((int(joints[i]) + ((_733 < 0.0) ? 256 : 0)) * 3);\n            float _748 = abs(_733);\n            int param = _745;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _748);\n            int param_1 = _745 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _748);\n            int param_2 = _745 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _748);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _716)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _799 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_799 == 0.0)\n            {\n                break;\n            }\n            int _810 = base + (param_6 * 3);\n            total += _799;\n            int param_7 = _810;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _799);\n            int param_8 = _810 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _799);\n            int param_9 = _810 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _799);\n        }\n        if ((_716 < 8) && (total > 0.0))\n        {\n            float4 _848 = float4(total);\n            r0 /= _848;\n            r1 /= _848;\n            r2 /= _848;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1157 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1162 = min(int(_1157.x), 64);\n    int _1166 = int(_1157.y);\n    int _1171 = max(int(_1157.z), 1);\n    int _1175 = int(_1157.w);\n    int _1183 = (1 + (_1175 & 1)) + ((_1175 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1166)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1214;\n    for (int i = 0; i < _1162; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1209 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1214 = _1209.xy;\n        }\n        else\n        {\n            _1214 = _1209.zw;\n        }\n        int param_2 = ((int(_1214.x) * _1166) + int(gl_VertexIndex)) * _1183;\n        int param_3 = _1171;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1214.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1250 = int(_486.fa_skin_info.z);\n    int hp = _1250;\n    if (_1250 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _486);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1556 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _486, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1556) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _486, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _149, thread uint& gl_InstanceIndex, constant fa_material_vs& _385, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1354, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1358;\n    if (has_prev)\n    {\n        _1358 = _1354.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1358 = has_prev;\n    }\n    fa_vtime = fa_time_now(_149);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _149);\n    float3 _1685 = _1373.world_pos;\n    float4 _1383 = float4(_1685, 1.0);\n    fa_world_pos = _1685;\n    fa_world_normal = _1373.world_normal;\n    fa_world_tangent = _1373.world_tangent;\n    fa_vertex_color = _1373.color;\n    float4 clip = fa_view_proj_eye(_149, gl_InstanceIndex) * _1383;\n    float3 seen = _1685;\n    if (_149.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _1373;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1417 = fa_outline_hull(param_6, param_7, param_8, _149, gl_InstanceIndex, _385);\n        seen = param_8;\n        clip = _1417;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1422 = fa_retro_snap(param_9, _149);\n    clip = _1422;\n    float2 param_10 = _1373.uv;\n    float4 param_11 = _1422;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _149);\n    fa_pre_depth = -(_149.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_149.fa_light_vp[0].x, _149.fa_light_vp[1].x, _149.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_149.fa_light_vp[0].y, _149.fa_light_vp[1].y, _149.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_149.fa_light_vp[0].z, _149.fa_light_vp[1].z, _149.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1358)\n    {\n        float4 _1485 = float4(position, 1.0);\n        fa_vel_cur = float3((_1354.fa_vel_vp * _1383).xyw);\n        fa_vel_prev = float3((_1354.fa_vel_prev_vp * float4((_1685 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _486, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1485).xyz) - (model * _1485).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _149 [[buffer(0)]], constant fa_vel_params& _1354 [[buffer(2)]], constant fa_skin& _486 [[buffer(3)]], constant fa_material_vs& _385 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _486, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1638 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _486);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1638;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _149, gl_InstanceIndex, _385, fa_pal_tex, fa_pal_smp, _486, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1354, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_146",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_356",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_460",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1329",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_193",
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
    }
  },
  "outline": true
}
