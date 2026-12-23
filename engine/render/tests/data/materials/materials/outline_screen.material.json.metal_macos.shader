{
  "format": "factoria.shader/1",
  "engine": "0.74.0",
  "template": "2296aa5d66b287d845de1a76cda01973759855897a2d3fd9f243df1a0b72dc1f",
  "slang": "metal_macos",
  "params": [
    "outlineColor",
    "outlineWidth"
  ],
  "textures": [
    "outlineMask"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _146 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_146 >> 16) & 255), float((_146 >> 8) & 255), float(_146 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _64)\n{\n    float3 _195 = cross(model[1].xyz, model[2].xyz);\n    float _199 = (dot(model[0].xyz, _195) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_195 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _199, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _199), texcoord0 * _64.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _64, constant fa_material_vs& _274, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _293 = fast::max(_274.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _297 = length(v.world_normal);\n    if ((_293 <= 0.0) || (_297 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _323 = _64.fa_view_proj * float4(v.world_normal / float3(_297), 0.0);\n    float2 _335 = (_323.xy * clip.w) - (clip.xy * _323.w);\n    float _340 = fast::max(_64.fa_retro.y, 0.001000000047497451305389404296875);\n    _335.x = _335.x * _340;\n    float _348 = length(_335);\n    if (_348 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _362 = ((_335 / float2(_348)) * _293) * 2.0;\n        _362.x = _362.x / _340;\n        float _370 = clip.w;\n        float4 _372 = clip;\n        float2 _374 = _372.xy + (_362 * _370);\n        clip.x = _374.x;\n        clip.y = _374.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _64)\n{\n    bool _73 = _64.fa_retro.x > 0.0;\n    bool _80;\n    if (_73)\n    {\n        _80 = p.w > 0.0;\n    }\n    else\n    {\n        _80 = _73;\n    }\n    if (_80)\n    {\n        float2 _94 = float2(_64.fa_retro.x * _64.fa_retro.y, _64.fa_retro.x) * 0.5;\n        float4 _95 = p;\n        float _98 = p.w;\n        float _109 = p.w;\n        float2 _110 = (floor(((_95.xy / float2(_98)) * _94) + float2(0.5)) / _94) * _109;\n        p.x = _110.x;\n        p.y = _110.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _64)\n{\n    float2 _122;\n    if (_64.fa_retro.z > 0.5)\n    {\n        _122 = uv * p.w;\n    }\n    else\n    {\n        _122 = uv;\n    }\n    return _122;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _64, constant fa_material_vs& _274, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _395 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _64);\n    float3 _559 = _395.world_pos;\n    fa_world_pos = _559;\n    fa_world_normal = _395.world_normal;\n    fa_world_tangent = _395.world_tangent;\n    fa_vertex_color = _395.color;\n    float4 clip = _64.fa_view_proj * float4(_559, 1.0);\n    if (_64.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _395;\n        float4 param_7 = clip;\n        float3 param_8 = _559;\n        float4 _437 = fa_outline_hull(param_6, param_7, param_8, _64, _274, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _437;\n        fa_vertex_color = float4(_274.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _448 = fa_retro_snap(param_9, _64);\n    clip = _448;\n    float2 param_10 = _395.uv;\n    float4 param_11 = _448;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _64);\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _64 [[buffer(0)]], constant fa_material_vs& _274 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], sampler fa_vs_outlineMask_smp [[sampler(6)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _64, _274, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _4986 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _714, thread float4& gl_FragCoord)\n{\n    float2 _8156;\n    if (_714.fa_retro_b.z > 0.5)\n    {\n        _8156 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8156 = uv;\n    }\n    return _8156;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1652 = _714.fa_cl_info.x < 0.0;\n    bool _1659;\n    if (!_1652)\n    {\n        _1659 = _714.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    bool _1667;\n    if (!_1659)\n    {\n        _1667 = _714.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1667 = _1659;\n    }\n    bool _1674;\n    if (!_1667)\n    {\n        _1674 = _714.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1674 = _1667;\n    }\n    bool _1681;\n    if (!_1674)\n    {\n        _1681 = _714.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1681 = _1674;\n    }\n    if (_1681)\n    {\n        return float4(0.0);\n    }\n    float4 _1691 = float4(world_pos, 1.0);\n    float _1697 = dot(_714.fa_cl_vpw, _1691);\n    if (!(_1697 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1719 = float2(dot(_714.fa_cl_vpx, _1691), dot(_714.fa_cl_vpy, _1691)) / float2(_1697);\n    int _1723 = int(_714.fa_cl_grid.x);\n    int _1727 = int(_714.fa_cl_grid.y);\n    int param = (int(_714.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_714.fa_cl_fwd.xyz, world_pos) + _714.fa_cl_fwd.w, _714.fa_cl_grid.w) / _714.fa_cl_grid.w) * _714.fa_cl_grid.z)), 0, int(_714.fa_cl_info.y) - 1) * _1727) + clamp(int(floor(((_1719.y * 0.5) + 0.5) * _714.fa_cl_grid.y)), 0, _1727 - 1)) * _1723)) + clamp(int(floor(((_1719.x * 0.5) + 0.5) * _714.fa_cl_grid.x)), 0, _1723 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1803 = fa_cluster_texel(param, _714, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1803.x), int(_1803.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6915 = dot(_714.fa_ct_fwd.xyz, world_pos) + _714.fa_ct_fwd.w;\n    float _6918 = fwidth(_6915);\n    bool _6921 = _714.fa_ct_b.y > 0.5;\n    bool _6928;\n    if (!_6921)\n    {\n        _6928 = _714.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6928 = _6921;\n    }\n    if (_6928)\n    {\n        fa_rt_slope = fast::min(1.5 * _6918, 0.100000001490116119384765625 * _6915);\n    }\n    fa_cl_ndir = int(_714.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6944 = fa_cluster_lookup(param, _714, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6944.x;\n    fa_cl_local = _6944.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8140 = fa_linear_to_srgb(param);\n        c = _8140;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8148 = fa_srgb_to_linear(param_1);\n            c = _8148;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _597;\n    if (bool(i.front_facing))\n    {\n        _597 = i.world_normal;\n    }\n    else\n    {\n        _597 = -i.world_normal;\n    }\n    float3 _621 = fast::normalize(i.world_tangent.xyz - (_597 * dot(_597, i.world_tangent.xyz)));\n    float3 _648 = fast::normalize(((_621 * m.x) + ((cross(_597, _621) * i.world_tangent.w) * m.y)) + (_597 * m.z));\n    float3 _651;\n    if (bool(i.front_facing))\n    {\n        _651 = _648;\n    }\n    else\n    {\n        _651 = -_648;\n    }\n    return _651;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _714, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_714.fa_env_horizon.w));\n    float param = _714.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8288 = fa_tex_fix(param_2, param_3);\n    float4 _11667 = base_t;\n    _11667.x = _8288.x;\n    _11667.y = _8288.y;\n    _11667.z = _8288.z;\n    base_t = _11667;\n    float4 _8302 = (_11667 * _714.fa_base_color) * i.vertex_color;\n    float3 _11394 = i.world_normal;\n    float2 _11417 = float2(0.0);\n    if (_714.fa_maps.z > 0.5)\n    {\n        float param_4 = _714.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_714.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8337 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8337 * 2.0) - float3(1.0);\n        bool _8344 = _714.fa_layers_f.w > 0.5;\n        bool _8351;\n        if (_8344)\n        {\n            _8351 = _714.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8351 = _8344;\n        }\n        if (_8351)\n        {\n            _11417 = m.xy;\n        }\n        else\n        {\n            float3 _8360 = m;\n            float2 _8362 = _8360.xy * _714.fa_maps.x;\n            float3 _11675 = _8360;\n            _11675.x = _8362.x;\n            _11675.y = _8362.y;\n            m = _11675;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11675;\n            _11394 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_714.fa_env_horizon.w));\n    float param_10 = _714.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8392 = fa_tex_fix(param_12, param_13);\n    float4 _11678 = mrt;\n    _11678.x = _8392.x;\n    _11678.y = _8392.y;\n    _11678.z = _8392.z;\n    mrt = _11678;\n    float4 _8422 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_714.fa_env_horizon.w));\n    float param_14 = _714.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8422.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8433 = fa_tex_fix(param_16, param_17);\n    float param_18 = _714.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_714.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8465 = fa_tex_fix(param_20, param_21);\n    float _11399 = _714.fa_layers_a.x;\n    float _11400 = _714.fa_layers_a.y;\n    float _11403 = _714.fa_layers_a.z;\n    float _11402 = _714.fa_layers_b.w;\n    float _11405 = _714.fa_layers_c.x;\n    if (_714.fa_layers_c.z > 0.5)\n    {\n        if (mod(_714.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11399 *= _8433.y;\n            _11400 *= _8433.z;\n            _11402 *= _8422.w;\n        }\n        if (_714.fa_layers_c.z > 1.5)\n        {\n            _11403 *= mrt.x;\n            _11405 *= mrt.w;\n        }\n    }\n    return Surface{ _8302.xyz, _8302.w, _11394, fast::clamp(_714.fa_pbr.x * _8392.z, 0.0, 1.0), fast::clamp(_714.fa_pbr.y * _8392.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_714.fa_maps.y * (_8433.x - 1.0)), _714.fa_emissive.xyz + (_714.fa_model_emissive.xyz * _8465), _11399, _11400, _714.fa_layers_b.xyz, _11402, _11403, _714.fa_layers_a.w, _11405, _714.fa_layers_c.y, _714.fa_layers_d.xyz, _714.fa_tr_a.x, _714.fa_tr_a.y, _714.fa_tr_b.xyz, _714.fa_tr_a.z, _714.fa_layers_e.x, _714.fa_layers_e.y, _714.fa_layers_e.z, _714.fa_layers_f.xyz, _714.fa_layers_e.w, _11417 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1883 = rect.zw - rect.xy;\n    float2 _1887 = _1883 * atlas;\n    float2 _1891 = ddx * _1887;\n    float2 _1895 = ddy * _1887;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1883)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1891, _1891), dot(_1895, _1895)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1928 = _714.fa_counts.y < 0.5;\n    bool _1935;\n    if (!_1928)\n    {\n        _1935 = _714.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1935 = _1928;\n    }\n    if (_1935)\n    {\n        return;\n    }\n    float3 _1941 = dfdx(world_pos);\n    float3 _1944 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1948 = fa_cluster_texel(param, _714, fa_light_tex, fa_shadow_smp);\n    int _1952 = int(_1948.w);\n    if (_1952 < 1)\n    {\n        return;\n    }\n    int _1962 = int(_714.fa_counts.y + 0.5);\n    int param_1 = _1962;\n    float4 _1966 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1969 = _1966.yz;\n    int _1973 = int(_1966.w);\n    int param_2 = _1962 + 1;\n    float4 _1978 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1979 = _1978.x;\n    int _1985 = int(_714.fa_counts.w + 0.5) - 1;\n    int _1989 = int(_1948.z);\n    float3 _2254;\n    for (int k = 0; k < _1952; k++)\n    {\n        int _2002 = _1989 + k;\n        int param_3 = _1973 + (_2002 >> 2);\n        int _2019 = (_1962 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2002 & 3]) * 7);\n        int param_4 = _2019 + 6;\n        float4 _2024 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2024.w + 0.5) >> _1985) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2019;\n        float4 _2039 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2019 + 1;\n        float4 _2044 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2019 + 2;\n        float4 _2049 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2052 = _2039.xyz;\n        float _2057 = dot(_2052, world_pos) + _2039.w;\n        float3 _2059 = _2044.xyz;\n        float _2064 = dot(_2059, world_pos) + _2044.w;\n        float3 _2066 = _2049.xyz;\n        float _2071 = dot(_2066, world_pos) + _2049.w;\n        bool _2076 = abs(_2057) > 0.5;\n        bool _2084;\n        if (!_2076)\n        {\n            _2084 = abs(_2064) > 0.5;\n        }\n        else\n        {\n            _2084 = _2076;\n        }\n        bool _2092;\n        if (!_2084)\n        {\n            _2092 = abs(_2071) > 0.5;\n        }\n        else\n        {\n            _2092 = _2084;\n        }\n        if (_2092)\n        {\n            continue;\n        }\n        float _2107 = fast::clamp(dot(geo_normal, fast::normalize(_2066)) * _2024.z, 0.0, 1.0);\n        if (_2107 <= 0.0)\n        {\n            continue;\n        }\n        float _2127 = (fast::clamp((0.5 - abs(_2071)) * 10.0, 0.0, 1.0) * _2107) * _2024.x;\n        float2 _2135 = float2(_2057 + 0.5, 0.5 - _2064);\n        float2 _2145 = float2(dot(_2052, _1941), dot(_2059, _1941));\n        float2 _2155 = float2(dot(_2052, _1944), dot(_2059, _1944));\n        int param_8 = _2019 + 5;\n        float4 _2160 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2019 + 3;\n        float4 _2165 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2019 + 4;\n        float4 _2170 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2160.xyz;\n        bool _2180 = _2165.z > _2165.x;\n        if (_2180)\n        {\n            float4 param_11 = _2165;\n            float2 param_12 = _2135;\n            float2 param_13 = _1969;\n            float2 param_14 = _2145;\n            float2 param_15 = _2155;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1979 > 0.5) && (_1979 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2206 = fa_dc_to_linear(param_16);\n                float4 _11494 = tx;\n                _11494.x = _2206.x;\n                _11494.y = _2206.y;\n                _11494.z = _2206.z;\n                tx = _11494;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2127 * tex_a) * _2160.w, 0.0, 1.0)));\n        if (_2170.z > _2170.x)\n        {\n            float4 param_17 = _2170;\n            float2 param_18 = _2135;\n            float2 param_19 = _1969;\n            float2 param_20 = _2145;\n            float2 param_21 = _2155;\n            float4 _2250 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1979 > 1.5)\n            {\n                float3 param_22 = _2250.xyz;\n                float3 _2260 = fa_dc_to_srgb(param_22);\n                _2254 = _2260;\n            }\n            else\n            {\n                _2254 = _2250.xyz;\n            }\n            float3 _2269 = (_2254 * 2.0) - float3(1.0);\n            float2 _2274 = _2269.xy * _2024.y;\n            float3 _2296 = (fast::normalize(_2052) * _2274.x) + (fast::normalize(_2059) * _2274.y);\n            float3 _2299 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2299, fast::normalize((_2299 * fast::max(_2269.z, 0.0500000007450580596923828125)) + (_2296 - (_2299 * dot(_2299, _2296)))), float3(fast::clamp(_2127 * (_2180 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8794 = ix < org.x;\n    bool _8803;\n    if (!_8794)\n    {\n        _8803 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8803 = _8794;\n    }\n    bool _8811;\n    if (!_8803)\n    {\n        _8811 = iz < org.y;\n    }\n    else\n    {\n        _8811 = _8803;\n    }\n    bool _8820;\n    if (!_8811)\n    {\n        _8820 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8820 = _8811;\n    }\n    if (_8820)\n    {\n        return 0.0;\n    }\n    int _8830 = ((ix & 31) * 32) + (iz & 31);\n    int _8835 = base + (_8830 >> 2);\n    float4 _8846 = fa_light_tex.read(uint2(int2(_8835 & 1023, _8835 >> 10)), 0);\n    int _8849 = _8830 & 3;\n    float _8853;\n    if (_8849 == 0)\n    {\n        _8853 = _8846.x;\n    }\n    else\n    {\n        float _8861;\n        if (_8849 == 1)\n        {\n            _8861 = _8846.y;\n        }\n        else\n        {\n            float _8869;\n            if (_8849 == 2)\n            {\n                _8869 = _8846.z;\n            }\n            else\n            {\n                _8869 = _8846.w;\n            }\n            _8861 = _8869;\n        }\n        _8853 = _8861;\n    }\n    return float(y < (_8853 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_714.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8899 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8904 = _8899.xz - float2(0.5);\n    float2 _8907 = floor(_8904);\n    float2 _8911 = _8904 - _8907;\n    int _8915 = int(_8907.x);\n    int _8919 = int(_8907.y);\n    int _8923 = int(_714.fa_weather3.x);\n    int2 _8931 = int2(int(_714.fa_weather3.y), int(_714.fa_weather3.z));\n    int param = _8915;\n    int param_1 = _8919;\n    float _8939 = _8899.y;\n    float param_2 = _8939;\n    int param_3 = _8923;\n    int2 param_4 = _8931;\n    int _8947 = _8915 + 1;\n    int param_5 = _8947;\n    int param_6 = _8919;\n    float param_7 = _8939;\n    int param_8 = _8923;\n    int2 param_9 = _8931;\n    int _8961 = _8919 + 1;\n    int param_10 = _8915;\n    int param_11 = _8961;\n    float param_12 = _8939;\n    int param_13 = _8923;\n    int2 param_14 = _8931;\n    int param_15 = _8947;\n    int param_16 = _8961;\n    float param_17 = _8939;\n    int param_18 = _8923;\n    int2 param_19 = _8931;\n    float _8991 = _8911.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _8991), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _8991), _8911.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _714)\n{\n    return _714.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8581 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8591 = _8581 + float3(dot(_8581, _8581.yzx + float3(33.3300018310546875)));\n    return fract((_8591.x + _8591.y) * _8591.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8605 = floor(p);\n    float2 _8608 = fract(p);\n    float2 _8616 = (_8608 * _8608) * (float2(3.0) - (_8608 * 2.0));\n    float2 _8621 = mod(_8605, float2(period));\n    float2 _8628 = mod(_8605 + float2(1.0), float2(period));\n    float2 param = _8621;\n    float2 param_1 = float2(_8628.x, _8621.y);\n    float _8640 = _8616.x;\n    float2 param_2 = float2(_8621.x, _8628.y);\n    float2 param_3 = _8628;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8640), mix(fa_hash21(param_2), fa_hash21(param_3), _8640), _8616.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _714)\n{\n    float _8683 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8683 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8691 = xz * 3.0;\n    float2 _8697 = mod(floor(_8691), float2(3840.0));\n    float2 param = _8697 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8715 = fract(_8691) - float2(0.5);\n    float2 param_1 = _8697 + float2(3.0);\n    float2 param_2 = _8697 + float2(29.0);\n    float2 _8733 = _8715 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8697 + float2(17.0);\n    float _8745 = fract((_714.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8748 = length(_8733);\n    float _8753 = _8748 - (_8745 * 0.3499999940395355224609375);\n    return (_8733 / float2(fast::max(_8748, 9.9999997473787516355514526367188e-05))) * ((sin(_8753 * 70.0) * (((1.0 - _8745) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8753)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8715.x), abs(_8715.y))))) * _8683);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9007 = fast::clamp(_714.fa_weather.x, 0.0, 1.0);\n    float wet = _9007;\n    float _9011 = fast::clamp(_714.fa_weather.y, 0.0, 1.0);\n    float snow = _9011;\n    float _9015 = fast::clamp(_714.fa_weather.w, 0.0, 1.0);\n    float pud = _9015;\n    if (((_9007 <= 0.0) && (_9011 <= 0.0)) && (_9015 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9033 = 1.0 - fa_shelter(param, _714, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9035 = wet;\n    float _9036 = _9035 * _9033;\n    wet = _9036;\n    float _9038 = snow;\n    float _9039 = _9038 * _9033;\n    snow = _9039;\n    float _9041 = pud;\n    float _9042 = _9041 * _9033;\n    pud = _9042;\n    if (((_9036 <= 0.0) && (_9039 <= 0.0)) && (_9042 <= 0.0))\n    {\n        return;\n    }\n    float3 _9057 = s.normal;\n    float _9061 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9057).y);\n    float _9064 = s.metallic;\n    float _9066 = 1.0 - fast::clamp(_9064, 0.0, 1.0);\n    float _9070 = 1.0 - _9061;\n    float _9071 = wet * _9070;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9071) * _9066));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9071);\n    float _9094 = (0.300000011920928955078125 * _9071) * _9066;\n    if (_9094 > s.clearcoat)\n    {\n        s.clearcoat = _9094;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9107;\n    if (pud > 0.0)\n    {\n        _9107 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9107 = 0.0;\n    }\n    if (_9107 > 0.0)\n    {\n        float2 _9125 = fa_world_pos.xz + fa_weather_origin(_714);\n        float2 param_1 = _9125 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9125 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9158 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9107) * _9070;\n        if (_9158 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9158));\n            float _9173 = fast::clamp(_714.fa_weather2.x, 0.0, 1.0);\n            if (_9173 > 0.0)\n            {\n                float2 param_5 = _9125;\n                float param_6 = _9173;\n                float param_7 = fa_footprint;\n                float2 _9185 = fa_ripples(param_5, param_6, param_7, _714);\n                n += (float3(_9185.x, 0.0, _9185.y) * _9158);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9158));\n            s.metallic *= (1.0 - _9158);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9158);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9158);\n            s.clearcoat = fast::max(s.clearcoat, _9158);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_714.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9061 * 0.949999988079071044921875));\n    s.metallic *= _9070;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9061);\n    s.clearcoat *= _9070;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4911 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4919 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4922 = int(_4911);\n    int _4925 = int(_4919);\n    float _4935 = _4919 - float(_4925);\n    int _4990 = (_4922 * 9) + _4925;\n    int _5010 = ((_4922 + 1) * 9) + _4925;\n    return mix(mix(_4986[_4990], _4986[_4990 + 1], _4935), mix(_4986[_5010], _4986[_5010 + 1], _4935), _4911 - float(_4922));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11303 = false;\n    float _11304 = 1.0;\n    float _11305 = 1.0;\n    float _11306 = 1.0;\n    float _11307 = 0.0;\n    float _11308 = 0.0;\n    float _11309 = 0.0;\n    float _11310 = 0.0;\n    float _11312 = 1.0;\n    bool _11313 = false;\n    float3 _11314 = float3(0.0);\n    float _11315 = 1.0;\n    float _11316 = 1.0;\n    float _11317 = 1.0;\n    float _11318 = 0.0;\n    float _11319 = 0.0;\n    float3 _11320 = float3(1.0, 0.0, 0.0);\n    float3 _11321 = float3(0.0, 0.0, 1.0);\n    float _11322 = 1.0;\n    float _11323 = 1.0;\n    bool _11324 = false;\n    float _11325 = 0.0;\n    float3 _11326 = float3(1.0, 0.0, 0.0);\n    float _11327 = 0.0;\n    float _11328 = 0.0;\n    float3 _11329 = float3(1.0);\n    float _11330 = 0.0;\n    float _5070 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5074 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5079 = (_5070 != 1.0) || (_5074 != 1.5);\n    bool _5088;\n    if (!_5079)\n    {\n        _5088 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5088 = _5079;\n    }\n    if (_5088)\n    {\n        float _5096 = (_5074 - 1.0) / (_5074 + 1.0);\n        f0 = mix(fast::min(float3(_5096 * _5096) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5070, s.albedo, float3(metallic));\n        _11304 = mix(_5070, 1.0, metallic);\n        _11303 = true;\n    }\n    float _5123 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5123 > 0.0)\n    {\n        float _5131 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11307 = _5123;\n        _11308 = _5131;\n        float _5138 = _5131 * _5131;\n        _11309 = _5138;\n        _11310 = _5138 * _5138;\n        float _5150 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11312 = _5150;\n        _11305 = 1.0 - (_5123 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5150, 0.0, 1.0), 5.0))));\n        _11303 = true;\n    }\n    float3 _5169 = fast::max(s.sheen_color, float3(0.0));\n    float _5178 = fast::max(_5169.x, fast::max(_5169.y, _5169.z));\n    if (_5178 > 0.0)\n    {\n        float _5186 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11313 = true;\n        _11314 = _5169;\n        _11315 = _5186;\n        _11316 = _5186 * _5186;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5186;\n        float _5203 = fa_sheen_albedo(param, param_1);\n        _11318 = _5203;\n        _11317 = 1.0 - fast::min(_5178 * _5203, 1.0);\n        _11303 = true;\n    }\n    _11306 = _11305 * _11317;\n    float _5222 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5222 != 0.0)\n    {\n        float3 _5237 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5237;\n        if (dot(_5237, _5237) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5253 = t;\n        float3 _5254 = fast::normalize(_5253);\n        t = _5254;\n        float3 _5279 = fast::normalize((_5254 * cos(s.anisotropy_rotation)) + ((cross(n, _5254) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11320 = _5279;\n        _11321 = cross(n, _5279);\n        float _5289 = roughness * roughness;\n        float _5295 = mix(_5289, 1.0, _5222 * _5222);\n        bool _5297 = _5222 > 0.0;\n        _11322 = _5297 ? _5295 : _5289;\n        _11323 = _5297 ? _5289 : _5295;\n        _11319 = _5222;\n        _11303 = true;\n    }\n    float _5314 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5314 > 0.0)\n    {\n        float3 _5329 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5329;\n        if (dot(_5329, _5329) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5344 = t_1;\n        float3 _5345 = fast::normalize(_5344);\n        t_1 = _5345;\n        float3 _5354 = cross(n, _5345) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11326 = fast::normalize((t_1 * s.hair_flow.x) + (_5354 * s.hair_flow.y));\n        }\n        else\n        {\n            _11326 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5354 * sin(s.anisotropy_rotation)));\n        }\n        _11324 = true;\n        _11325 = _5314;\n        _11327 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11328 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11329 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11330 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5314;\n        _11303 = true;\n    }\n    return FaLayers{ short(_11303), _11304, _11305, _11306, _11307, _11308, _11309, _11310, i.world_normal, _11312, short(_11313), _11314, _11315, _11316, _11317, _11318, _11319, _11320, _11321, _11322, _11323, short(_11324), _11325, _11326, _11327, _11328, _11329, _11330 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _714, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_714.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4066 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4066;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _714)\n{\n    return 1.0 + (3.0 * fast::clamp(_714.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _714, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4722 = (1.0 - _714.fa_rpa_tile.w) - _714.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4727 = _714.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4722 > 0.0005000000237487256526947021484375)\n    {\n        if (_4727)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _714.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _714, fa_env_smp, fa_probe_atlas) * _4722;\n            }\n        }\n        else\n        {\n            amb = _714.fa_ambient.xyz * _4722;\n        }\n    }\n    bool _4778 = _714.fa_rpa_tile.w > 0.0;\n    if (_4778)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _714.fa_rpa_tile.xy;\n            float param_4 = _714.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _714, fa_env_smp, fa_probe_atlas) * _714.fa_rpa_tile.w);\n        }\n    }\n    bool _4809 = _714.fa_rpb_tile.w > 0.0;\n    if (_4809)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _714.fa_rpb_tile.xy;\n            float param_7 = _714.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _714, fa_env_smp, fa_probe_atlas) * _714.fa_rpb_tile.w);\n        }\n    }\n    if ((_4727 || _4778) || _4809)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_714);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4086 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4089 = _4086.x;\n    float _4091 = _4086.z;\n    float2 e = float2(_4089, _4091);\n    if (_4086.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4091)) * ((_4089 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4089)) * ((_4091 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9274 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9279 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9284 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9289 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9292 = _9289.z < 0.5;\n    bool _9300;\n    if (!_9292)\n    {\n        _9300 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9300 = _9292;\n    }\n    if (_9300)\n    {\n        return float3(0.0);\n    }\n    float _9307 = fast::max(_9274.w, 9.9999997473787516355514526367188e-05);\n    float3 _9310 = _9279.xyz;\n    float3 _9314 = _9274.xyz;\n    float3 _9318 = (fa_world_pos - _9314) / float3(_9307);\n    float3 _9327 = fast::min(_9318 + float3(0.5), (_9310 - float3(0.5)) - _9318);\n    float _9336 = fast::min(_9327.x, fast::min(_9327.y, _9327.z));\n    if (!(_9336 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9351 = _9310 - float3(1.0);\n    float3 _9352 = fast::clamp(_9318, float3(0.0), _9351);\n    float3 _9360 = fast::min(floor(_9352), fast::max(_9310 - float3(2.0), float3(0.0)));\n    float3 _9364 = _9352 - _9360;\n    float3 _9375 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9307));\n    int _9380 = int(_9284.y + 0.5);\n    float _9385 = 0.3257350027561187744140625 * n.y;\n    float _9389 = 0.3257350027561187744140625 * n.z;\n    float _9393 = 0.3257350027561187744140625 * n.x;\n    float _9400 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9407 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9416 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9423 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9436 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9443 = 8 + int(_9289.w);\n    float _9470;\n    float _9483;\n    float _9497;\n    for (int k = 0; k < _9443; k++)\n    {\n        float _9456 = float(k & 1);\n        float _9460 = float((k >> 1) & 1);\n        float _9464 = float((k >> 2) & 1);\n        if (_9456 > 0.5)\n        {\n            _9470 = _9364.x;\n        }\n        else\n        {\n            _9470 = 1.0 - _9364.x;\n        }\n        if (_9460 > 0.5)\n        {\n            _9483 = _9364.y;\n        }\n        else\n        {\n            _9483 = 1.0 - _9364.y;\n        }\n        if (_9464 > 0.5)\n        {\n            _9497 = _9364.z;\n        }\n        else\n        {\n            _9497 = 1.0 - _9364.z;\n        }\n        float _9507 = (_9470 * _9483) * _9497;\n        if (!(_9507 > 0.0))\n        {\n            continue;\n        }\n        float3 _9520 = fast::min(_9360 + float3(_9456, _9460, _9464), _9351);\n        int _9540 = int(((_9284.x + _9520.x) + (_9279.x * (_9520.y + (_9279.y * _9520.z)))) + 0.5);\n        float2 _9555 = float2(float(_9540 % _9380) * 10.0, 1024.0 + (float(_9540 / _9380) * 11.0));\n        float2 param_4 = _9555 + float2(9.5, 10.5);\n        float4 _9563 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9566 = _9563.y < 0.5;\n        bool _9575;\n        if (!_9566)\n        {\n            _9575 = _9563.x > _9289.y;\n        }\n        else\n        {\n            _9575 = _9566;\n        }\n        if (_9575)\n        {\n            continue;\n        }\n        float3 _9587 = _9375 - (_9314 + (_9520 * _9307));\n        float _9590 = length(_9587);\n        float3 _9596 = _9587 / float3(fast::max(_9590, 9.9999997473787516355514526367188e-05));\n        float _9606 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9596, n) + 1.0) * 0.5);\n        float w = _9507 * (_9606 * _9606);\n        float3 param_5 = _9596;\n        float2 param_6 = (_9555 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9625 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9632 = _9590 / fast::max(_9284.z, 9.9999997473787516355514526367188e-05);\n        float _9635 = _9625.x;\n        if (_9632 > _9635)\n        {\n            float _9648 = fast::max(_9625.y - (_9635 * _9635), 0.0);\n            float _9653 = _9632 - _9635;\n            float _9662 = _9648 / fast::max(_9648 + (_9653 * _9653), 9.9999999600419720025001879548654e-13);\n            w *= ((_9662 * _9662) * _9662);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9555 + float2(0.5, 10.5);\n        float2 param_8 = _9555 + float2(1.5, 10.5);\n        float2 param_9 = _9555 + float2(2.5, 10.5);\n        float2 param_10 = _9555 + float2(3.5, 10.5);\n        float2 param_11 = _9555 + float2(4.5, 10.5);\n        float2 param_12 = _9555 + float2(5.5, 10.5);\n        float2 param_13 = _9555 + float2(6.5, 10.5);\n        float2 param_14 = _9555 + float2(7.5, 10.5);\n        float2 param_15 = _9555 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9385)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9389)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9393)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9400)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9407)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9416)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9423)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9436)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9336 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9786;\n    if (_714.fa_gi.z > 0.5)\n    {\n        _9786 = _9289.x;\n    }\n    else\n    {\n        _9786 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9284.w * _9786);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _9810 = fast::normalize(_714.fa_camera_pos.xyz - fa_world_pos);\n    int _9815 = int(_714.fa_gi.x + 0.5);\n    int _9820 = int(_714.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9820) && (k < 8); k++)\n    {\n        int param = _9815 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9810;\n        float3 _9845 = fa_gi_grid(param, param_1, param_2, param_3, _714, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9850 = param_3 * left;\n        acc += (_9845 * _9850);\n        left -= _9850;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_714.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9879 = fa_gi_light(param, param_1, _714, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9879;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _714, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_714.fa_gi_px.x > 0.5)\n    {\n        float4 _9921 = float4(fa_world_pos, 1.0);\n        float2 _9940 = float2(dot(_714.fa_ct_vpx, _9921), dot(_714.fa_ct_vpy, _9921)) / float2(fast::max(dot(_714.fa_ct_vpw, _9921), 9.9999997473787516355514526367188e-05));\n        float _9949;\n        if (_714.fa_ct_a.y > 0.5)\n        {\n            _9949 = (_9940.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9949 = 0.5 - (_9940.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_9940.x * 0.5) + 0.5, _9949) * _714.fa_ct_a.zw), int2(0), int2(_714.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_714.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _714.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _714, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_714.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _714, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_714.fa_cl_info.x) + int(_714.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _714, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _714)\n{\n    return li * ((_714.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _714) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6885;\n    if (fa_lm.z > 0.5)\n    {\n        _6885 = 0.0;\n    }\n    else\n    {\n        _6885 = 1.0 - fast::clamp(_714.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6896 = _6885 < 1.0;\n    bool _6902;\n    if (_6896)\n    {\n        int param = li;\n        _6902 = fa_light_baked(param, _714, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6902 = _6896;\n    }\n    return _6902 ? _6885 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _714) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _714);\n    float3 _7117 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _7123;\n    if (fa_light_type(param_2, _714, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _7123 = fast::normalize(_7117);\n    }\n    else\n    {\n        _7123 = fast::normalize(_7117 - world_pos);\n    }\n    float3 _7138;\n    if (dot(gn, _7123) < 0.0)\n    {\n        _7138 = -gn;\n    }\n    else\n    {\n        _7138 = gn;\n    }\n    return _7138;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _901 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _914 = (c - (ru * hx)) - p;\n        float3 _920 = ru * (2.0 * hx);\n        float _926 = fast::max(dot(_920, _920), 9.9999999392252902907785028219223e-09);\n        float _930 = dot(_914, _920);\n        float t = fast::clamp((-_930) / _926, 0.0, 1.0);\n        if (_901)\n        {\n            float _945 = dot(r, _920);\n            float _951 = _926 - (_945 * _945);\n            if (abs(_951) > (9.9999997473787516355514526367188e-06 * _926))\n            {\n                t = fast::clamp(((dot(r, _914) * _945) - _930) / _951, 0.0, 1.0);\n            }\n        }\n        return (p + _914) + (_920 * t);\n    }\n    float3 q = p;\n    float _983 = dot(r, axis);\n    bool _991;\n    if (_901)\n    {\n        _991 = abs(_983) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _991 = _901;\n    }\n    if (_991)\n    {\n        float _1001 = dot(c - p, axis) / _983;\n        if (_1001 > 0.0)\n        {\n            q = p + (r * _1001);\n        }\n    }\n    float3 _1014 = q - c;\n    float2 xy = float2(dot(_1014, ru), dot(_1014, uu));\n    if (shape > 0.5)\n    {\n        float _1029 = length(xy);\n        if (_1029 > hx)\n        {\n            xy *= (hx / _1029);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _663 = abs(d);\n    float _665 = _663.x;\n    float _667 = _663.y;\n    bool _668 = _665 >= _667;\n    bool _676;\n    if (_668)\n    {\n        _676 = _665 >= _663.z;\n    }\n    else\n    {\n        _676 = _668;\n    }\n    int _677;\n    if (_676)\n    {\n        _677 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _691;\n        if (_667 >= _663.z)\n        {\n            _691 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _691 = (d.z > 0.0) ? 4 : 5;\n        }\n        _677 = _691;\n    }\n    return _677;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _821 = dot(d, right);\n    float _825 = dot(d, up);\n    float _836;\n    if (((_821 * _821) + (_825 * _825)) > 1.0000000133514319600180897396058e-10)\n    {\n        _836 = precise::atan2(_825, _821) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _836 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_836 - floor(_836)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1067 = fa_light_base(param, _714);\n    bool _1071 = _714.fa_ambient.w > 4.5;\n    int param_1 = _1067;\n    float4 _1075 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1067 + 1;\n    float4 _1080 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1083 = _1080.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1095 = _1071 && (_1083 > 2.5);\n    fa_light_is_area = _1095;\n    bool _1097 = _1083 < 0.5;\n    float3 l;\n    if (_1097)\n    {\n        l = fast::normalize(_1075.xyz);\n        if (_1071)\n        {\n            int param_3 = _1067 + 6;\n            float4 _1111 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1111.z > 0.5)\n            {\n                int param_4 = _1067 + 4;\n                float4 _1121 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1067 + 5;\n                float4 _1126 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1111.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1121.xyz) * _1121.w, (-dot(world_pos, _1126.xyz)) * _1126.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1156 = _1075.xyz;\n        float3 _1158 = _1156 - world_pos;\n        float3 to_light = _1158;\n        float _1161 = length(_1158);\n        float reach = _1161;\n        bool front = true;\n        if (_1095)\n        {\n            int param_8 = _1067 + 7;\n            reach = fast::max(_1161 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1067 + 4;\n            float4 _1185 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1067 + 5;\n            float4 _1190 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1067 + 6;\n            float4 _1195 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1196 = _1195.w;\n            int param_12 = _1067 + 2;\n            float3 _1203 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1205 = _1196 > 1.5;\n            bool _1213;\n            if (!_1205)\n            {\n                _1213 = dot(_1203, to_light) < 0.0;\n            }\n            else\n            {\n                _1213 = _1205;\n            }\n            front = _1213;\n            float3 r = float3(0.0);\n            float3 _1222 = _714.fa_camera_pos.xyz - world_pos;\n            bool _1226 = dot(n, n) > 0.5;\n            bool _1234;\n            if (_1226)\n            {\n                _1234 = dot(_1222, _1222) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1234 = _1226;\n            }\n            if (_1234)\n            {\n                r = reflect(-fast::normalize(_1222), fast::normalize(n));\n            }\n            float3 param_13 = _1156;\n            float3 param_14 = _1203;\n            float3 param_15 = _1185.xyz;\n            float3 param_16 = _1190.xyz;\n            float param_17 = _1185.w;\n            float param_18 = _1190.w;\n            float param_19 = _1196;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1270 = length(to_light);\n        dist = _1270;\n        l = to_light / float3(fast::max(_1270, 9.9999997473787516355514526367188e-05));\n        float _1284 = reach / fast::max(_1075.w, 0.001000000047497451305389404296875);\n        float _1290 = fast::clamp(1.0 - (_1284 * _1284), 0.0, 1.0);\n        float _1292;\n        if (front)\n        {\n            _1292 = _1290 * _1290;\n        }\n        else\n        {\n            _1292 = 0.0;\n        }\n        atten = _1292;\n        bool _1303 = _1083 < 2.5;\n        if ((_1083 > 1.5) && _1303)\n        {\n            int param_22 = _1067 + 2;\n            float4 _1311 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1321 = _1311.w;\n            int param_23 = _1067 + 3;\n            float4 _1326 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1327 = _1326.x;\n            float cos_inner = _1327;\n            if (_1327 > 1.5)\n            {\n                cos_inner = mix(_1321, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1321, cos_inner, dot(-l, fast::normalize(_1311.xyz)));\n        }\n        if (_1071 && (_1083 < 1.5))\n        {\n            int param_24 = _1067 + 6;\n            float4 _1351 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1351.z > 0.5)\n            {\n                float3 _1359 = -to_light;\n                int param_25 = _1067 + 4;\n                int param_26 = _1067 + 5;\n                float3 _1373 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1377 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1386 = float3(dot(_1359, _1373), dot(_1359, _1377), dot(_1359, cross(_1373, _1377)));\n                float3 param_27 = _1386;\n                int _1390 = fa_cube_face(param_27);\n                int param_28 = _1390;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1417 = float2(dot(_1386, cross(param_29, param_30)), dot(_1386, param_30)) / float2(fast::max(dot(_1386, param_29), 9.9999997473787516355514526367188e-05));\n                int _1421 = _1390 / 3;\n                float2 param_31 = _1351.xy + (float2(float(_1390 - (_1421 * 3)), float(_1421)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1417.x), 0.5 - (0.5 * _1417.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1067 + 7;\n            float4 _1451 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1451.z > 0.5)\n            {\n                int param_34 = _1067 + 2;\n                int param_35 = _1067 + 4;\n                int param_36 = _1067 + 5;\n                float2 param_37 = _1451.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1071 && _1303)\n            {\n                int param_42 = _1067 + 6;\n                float4 _1498 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1067 + 7;\n                float4 _1503 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1506 = _1498.z > 0.5;\n                bool _1513;\n                if (!_1506)\n                {\n                    _1513 = _1503.z > 0.5;\n                }\n                else\n                {\n                    _1513 = _1506;\n                }\n                if (_1513)\n                {\n                    int param_44 = _1067 + 2;\n                    float4 _1520 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1524 = fast::normalize(_1520.xyz);\n                    int param_45 = _1067 + 4;\n                    float4 _1529 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1067 + 5;\n                    float4 _1534 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1506)\n                    {\n                        float3 _1542 = -to_light;\n                        float _1549 = _1520.w;\n                        float _1565 = 0.5 / fast::max(dot(_1542, _1524) * (sqrt(fast::max(1.0 - (_1549 * _1549), 0.0)) / fast::max(_1549, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1498.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1542, _1529.xyz) * _1565), 0.5 - (dot(_1542, _1534.xyz) * _1565));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1503.z > 0.5)\n                    {\n                        float2 param_49 = _1503.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1524;\n                        float3 param_52 = _1529.xyz;\n                        float3 param_53 = _1534.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11291 = _1080.xyz * atten;\n    if (_1071)\n    {\n        _11291 *= fa_light_tint;\n    }\n    int _1634;\n    if (_1097)\n    {\n        _1634 = 0;\n    }\n    else\n    {\n        _1634 = ((_1083 > 1.5) && (_1083 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11291, atten, 1.0, dist, _1634 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2376)\n{\n    float _2366;\n    if (i == 0)\n    {\n        _2366 = _2376.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2382;\n        if (i == 1)\n        {\n            _2382 = _2376.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2390;\n            if (i == 2)\n            {\n                _2390 = _2376.fa_shadow_split.z;\n            }\n            else\n            {\n                _2390 = _2376.fa_shadow_split.w;\n            }\n            _2382 = _2390;\n        }\n        _2366 = _2382;\n    }\n    return _2366;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2423 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2427;\n    if (conv.x < 0.5)\n    {\n        _2427 = _2423;\n    }\n    else\n    {\n        _2427 = (conv.y * conv.z) / (conv.z - (_2423 * (conv.z - conv.y)));\n    }\n    return _2427;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2376, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2473 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2479 = float2(cos(_2473), sin(_2473));\n    float2 dir = _2479;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2488;\n        if (k < 0.0)\n        {\n            _2488 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2488 = k;\n        }\n        float _2507 = fast::clamp((_2488 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2526 = sqrt((float(i) + 0.5) * 0.0625) * _2507;\n            float2 param_3 = uv + (dir * (_2376.fa_shadow_bias.zw * _2526));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2540 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2540 < (zr - (_2526 * plane)))\n            {\n                sum += _2540;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2568 = sum / cnt;\n        float _2578;\n        if (k < 0.0)\n        {\n            _2578 = (-k) / fast::max(_2568, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2578 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2568, 0.0) * unit) * _2578) / texel_m, 1.5, 16.0);\n        dir = _2479;\n    }\n    float lit = 0.0;\n    int _2604 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2604; i_1++)\n    {\n        float _2623 = sqrt((float(i_1) + 0.5) / float(_2604)) * radius;\n        float2 param_7 = uv + (dir * (_2376.fa_shadow_bias.zw * _2623));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2623 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2604);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2376, texture2d<float> fa_shadow_tex)\n{\n    float _2669 = fast::max(_2376.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2674 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2680 = sqrt(1.0 - (_2674 * _2674));\n    float _2688 = fast::min(_2680 / fast::max(_2674, 0.20000000298023223876953125), 4.0);\n    float _2693;\n    if (_2376.fa_shadow_bias.y > 0.0)\n    {\n        _2693 = _2376.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2693 = 1.5 * _2376.fa_shadow_info[ci].x;\n    }\n    float4 _2718 = _2376.fa_shadow_mat[ci] * float4(world + (n * (_2693 * _2680)), 1.0);\n    float _2725 = _2718.x;\n    bool _2728 = _2725 < _2376.fa_shadow_rect[ci].x;\n    bool _2737;\n    if (!_2728)\n    {\n        _2737 = _2725 > _2376.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2737 = _2728;\n    }\n    bool _2746;\n    if (!_2737)\n    {\n        _2746 = _2718.y < _2376.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2746 = _2737;\n    }\n    bool _2755;\n    if (!_2746)\n    {\n        _2755 = _2718.y > _2376.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2755 = _2746;\n    }\n    bool _2762;\n    if (!_2755)\n    {\n        _2762 = _2718.z > 1.0;\n    }\n    else\n    {\n        _2762 = _2755;\n    }\n    if (_2762)\n    {\n        return -1.0;\n    }\n    float _2770;\n    if (_2376.fa_shadow_bias.x > 0.0)\n    {\n        _2770 = _2376.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2770 = 1.5 * _2376.fa_shadow_info[ci].x;\n    }\n    float2 param = _2718.xy;\n    float4 param_1 = _2376.fa_shadow_rect[ci];\n    float param_2 = _2718.z - ((_2770 * (1.0 + (0.5 * _2688))) / _2669);\n    float param_3 = _2376.fa_shadow_info[ci].x;\n    float param_4 = _2669;\n    float param_5 = _2669 * 0.25;\n    float param_6 = ((_2376.fa_shadow_info[ci].x * fast::min(_2688, 3.0)) * 0.5) / _2669;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2376.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2376.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2376, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2376, texture2d<float> fa_shadow_tex)\n{\n    if (_714.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3148 = int(_2376.fa_shadow_cfg.x + 0.5);\n    if (_3148 < 1)\n    {\n        return 1.0;\n    }\n    float _3163 = dot(world - _2376.fa_shadow_eye.xyz, _2376.fa_shadow_fwd.xyz);\n    int param = _3148 - 1;\n    if (_3163 > fa_shadow_split_at(param, _2376))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3175 = _3148 > 1;\n    bool _3182;\n    if (_3175)\n    {\n        _3182 = _3163 > _2376.fa_shadow_split.x;\n    }\n    else\n    {\n        _3182 = _3175;\n    }\n    if (_3182)\n    {\n        ci = 1;\n    }\n    bool _3186 = _3148 > 2;\n    bool _3193;\n    if (_3186)\n    {\n        _3193 = _3163 > _2376.fa_shadow_split.y;\n    }\n    else\n    {\n        _3193 = _3186;\n    }\n    if (_3193)\n    {\n        ci = 2;\n    }\n    bool _3197 = _3148 > 3;\n    bool _3204;\n    if (_3197)\n    {\n        _3204 = _3163 > _2376.fa_shadow_split.z;\n    }\n    else\n    {\n        _3204 = _3197;\n    }\n    if (_3204)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3215 = min(_3148, 4);\n    float _3256;\n    for (int c = ci; c < _3215; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3235 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2376, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3235;\n            break;\n        }\n        if (_3235 < 0.0)\n        {\n            continue;\n        }\n        s = _3235;\n        ci = c;\n        if (_2376.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3256 = fa_shadow_split_at(param_5, _2376);\n            }\n            else\n            {\n                _3256 = _2376.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3275 = _2376.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2376) - _3256, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3163 - (fa_shadow_split_at(param_7, _2376) - _3275)) / _3275, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3307;\n        if ((ci + 1) < _3148)\n        {\n            _3307 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3307 = 1.0;\n        }\n        s = mix(s, _3307, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2376, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3415 = _714.fa_ct_b.y > 0.5;\n    bool _3421;\n    if (_3415)\n    {\n        _3421 = _714.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3421 = _3415;\n    }\n    if (_3421)\n    {\n        float _3435 = dot(_714.fa_ct_fwd.xyz, fa_world_pos) + _714.fa_ct_fwd.w;\n        float4 _3443 = float4(fa_world_pos, 1.0);\n        float _3449 = dot(_714.fa_ct_vpw, _3443);\n        if (_3449 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3468 = float2(dot(_714.fa_ct_vpx, _3443), dot(_714.fa_ct_vpy, _3443)) / float2(_3449);\n            float _3473 = (_3468.x * 0.5) + 0.5;\n            float _3477;\n            if (_714.fa_ct_a.y > 0.5)\n            {\n                _3477 = (_3468.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3477 = 0.5 - (_3468.y * 0.5);\n            }\n            bool _3493 = _3473 >= 0.0;\n            bool _3499;\n            if (_3493)\n            {\n                _3499 = _3473 < 1.0;\n            }\n            else\n            {\n                _3499 = _3493;\n            }\n            bool _3505;\n            if (_3499)\n            {\n                _3505 = _3477 >= 0.0;\n            }\n            else\n            {\n                _3505 = _3499;\n            }\n            bool _3511;\n            if (_3505)\n            {\n                _3511 = _3477 < 1.0;\n            }\n            else\n            {\n                _3511 = _3505;\n            }\n            if (_3511)\n            {\n                float4 _3536 = fa_screen_tex.read(uint2(clamp(int2(float2(_3473, _3477) * _714.fa_ct_a.zw), int2(0), int2(_714.fa_ct_a.zw) - int2(1))), 0);\n                bool _3539 = _3536.w > 0.5;\n                bool _3555;\n                if (_3539)\n                {\n                    _3555 = abs(_3435 - _3536.x) <= (((0.00200000009499490261077880859375 * _3435) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3555 = _3539;\n                }\n                if (_3555)\n                {\n                    rt_hit = true;\n                    rt_vis = _3536.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3562 = !rt_hit;\n    bool _3569;\n    if (!_3562)\n    {\n        _3569 = _714.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3569 = _3562;\n    }\n    if (_3569)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _714, fa_shadow_smp, gl_FragCoord, _2376, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3585;\n        if (_714.fa_ct_b.z > 0.5)\n        {\n            _3585 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3585 = rt_vis;\n        }\n        return _3585;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3608 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3611 = _3608.w > 0.5;\n    bool _3621;\n    if (_3611)\n    {\n        _3621 = abs(d - _3608.x) <= tol;\n    }\n    else\n    {\n        _3621 = _3611;\n    }\n    if (_3621)\n    {\n        best = fast::min(best, mod(floor(_3608.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2376, texture2d<float> fa_shadow_tex)\n{\n    bool _2828 = _714.fa_pbr.z < 0.5;\n    bool _2835;\n    if (!_2828)\n    {\n        _2835 = _2376.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2835 = _2828;\n    }\n    if (_2835)\n    {\n        return 1.0;\n    }\n    int param = (int(_2376.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2848 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2849 = _2848.x;\n    if (_2849 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2858 = int(_2849 + 0.5);\n    int param_1 = _2858;\n    float4 _2862 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2858 + 1;\n    float4 _2867 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2870 = _2862.y;\n    if (_2870 > 0.0)\n    {\n        float _2887 = 1.0 - smoothstep(0.75 * _2870, _2870, length(world - _2376.fa_shadow_eye.xyz));\n        fade = _2887;\n        if (_2887 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2862.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2911 = (_2858 + 2) + (face * 6);\n    int param_4 = _2911;\n    int param_5 = _2911 + 1;\n    int param_6 = _2911 + 3;\n    float4 _2925 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2911 + 4;\n    float4 _2930 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2911 + 5;\n    float4 _2935 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2947 = _2935.x * fast::max(dot(_2925, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2952 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2975 = fast::clamp(dot(n, _2925.xyz), -1.0, 1.0);\n    float _2994 = fast::min(sqrt(1.0 - (_2975 * _2975)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2925, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2997 = _2867.y;\n    float _2999;\n    if (_2997 > 0.0)\n    {\n        _2999 = _2997;\n    }\n    else\n    {\n        _2999 = 1.5 * _2947;\n    }\n    float4 _3019 = float4(world + (n * (_2999 * sqrt(1.0 - (_2952 * _2952)))), 1.0);\n    float _3023 = dot(_2925, _3019);\n    float _3026 = _2935.y;\n    if (_3023 < _3026)\n    {\n        return 1.0;\n    }\n    float2 _3041 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3019), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3019)) / float2(_3023);\n    float _3043 = _3041.x;\n    bool _3046 = _3043 < _2930.x;\n    bool _3055;\n    if (!_3046)\n    {\n        _3055 = _3043 > _2930.z;\n    }\n    else\n    {\n        _3055 = _3046;\n    }\n    bool _3064;\n    if (!_3055)\n    {\n        _3064 = _3041.y < _2930.y;\n    }\n    else\n    {\n        _3064 = _3055;\n    }\n    bool _3073;\n    if (!_3064)\n    {\n        _3073 = _3041.y > _2930.w;\n    }\n    else\n    {\n        _3073 = _3064;\n    }\n    if (_3073)\n    {\n        return 1.0;\n    }\n    float _3079 = _2867.x;\n    float _3081;\n    if (_3079 > 0.0)\n    {\n        _3081 = _3079;\n    }\n    else\n    {\n        _3081 = 1.5 * _2947;\n    }\n    float2 param_9 = _3041;\n    float4 param_10 = _2930;\n    float param_11 = _3023 - (_3081 * (1.0 + (0.5 * _2994)));\n    float param_12 = _2947;\n    float param_13 = 1.0;\n    float param_14 = _2935.z * 0.25;\n    float param_15 = (_2947 * fast::min(_2994, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3026, _2935.z);\n    int param_17 = int(_2862.z + 0.5);\n    float param_18 = _2862.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2376, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2376, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3641 = _714.fa_ct_b.w > 0.5;\n    bool _3647;\n    if (_3641)\n    {\n        _3647 = _714.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3647 = _3641;\n    }\n    bool _3653;\n    if (_3647)\n    {\n        _3653 = _2376.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3653 = _3647;\n    }\n    if (_3653)\n    {\n        int param = (int(_2376.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3665 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3666 = _3665.z;\n        if (_3666 > 0.5)\n        {\n            traced = true;\n            float _3679 = dot(_714.fa_ct_fwd.xyz, world) + _714.fa_ct_fwd.w;\n            float _3685 = ((0.00200000009499490261077880859375 * _3679) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3691 = float4(world, 1.0);\n            float _3696 = dot(_714.fa_ct_vpw, _3691);\n            if (_3696 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3713 = float2(dot(_714.fa_ct_vpx, _3691), dot(_714.fa_ct_vpy, _3691)) / float2(_3696);\n                float _3718 = (_3713.x * 0.5) + 0.5;\n                float _3722;\n                if (_714.fa_ct_a.y > 0.5)\n                {\n                    _3722 = (_3713.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3722 = 0.5 - (_3713.y * 0.5);\n                }\n                bool _3738 = _3718 >= 0.0;\n                bool _3744;\n                if (_3738)\n                {\n                    _3744 = _3718 < 1.0;\n                }\n                else\n                {\n                    _3744 = _3738;\n                }\n                bool _3750;\n                if (_3744)\n                {\n                    _3750 = _3722 >= 0.0;\n                }\n                else\n                {\n                    _3750 = _3744;\n                }\n                bool _3756;\n                if (_3750)\n                {\n                    _3756 = _3722 < 1.0;\n                }\n                else\n                {\n                    _3756 = _3750;\n                }\n                if (_3756)\n                {\n                    int2 _3763 = int2(_714.fa_ct_a.zw);\n                    int2 _3774 = clamp(int2(float2(_3718, _3722) * _714.fa_ct_a.zw), int2(0), _3763 - int2(1));\n                    float _3778;\n                    if (_3666 < 1.5)\n                    {\n                        _3778 = 1.0;\n                    }\n                    else\n                    {\n                        _3778 = (_3666 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3793 = fa_screen_tex.read(uint2(_3774), 0);\n                    bool _3796 = _3793.w > 0.5;\n                    bool _3806;\n                    if (_3796)\n                    {\n                        _3806 = abs(_3679 - _3793.x) <= _3685;\n                    }\n                    else\n                    {\n                        _3806 = _3796;\n                    }\n                    if (_3806)\n                    {\n                        best = mod(floor(_3793.z / _3778), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3774 + int2(-1);\n                        int2 param_2 = _3763;\n                        float param_3 = _3679;\n                        float param_4 = _3685;\n                        float param_5 = _3778;\n                        float param_6 = best;\n                        float _3832 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3832;\n                        int2 param_7 = _3774 + int2(0, -1);\n                        int2 param_8 = _3763;\n                        float param_9 = _3679;\n                        float param_10 = _3685;\n                        float param_11 = _3778;\n                        float param_12 = _3832;\n                        float _3847 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3847;\n                        int2 param_13 = _3774 + int2(1, -1);\n                        int2 param_14 = _3763;\n                        float param_15 = _3679;\n                        float param_16 = _3685;\n                        float param_17 = _3778;\n                        float param_18 = _3847;\n                        float _3862 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3862;\n                        int2 param_19 = _3774 + int2(-1, 0);\n                        int2 param_20 = _3763;\n                        float param_21 = _3679;\n                        float param_22 = _3685;\n                        float param_23 = _3778;\n                        float param_24 = _3862;\n                        float _3877 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3877;\n                        int2 param_25 = _3774 + int2(1, 0);\n                        int2 param_26 = _3763;\n                        float param_27 = _3679;\n                        float param_28 = _3685;\n                        float param_29 = _3778;\n                        float param_30 = _3877;\n                        float _3892 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3892;\n                        int2 param_31 = _3774 + int2(-1, 1);\n                        int2 param_32 = _3763;\n                        float param_33 = _3679;\n                        float param_34 = _3685;\n                        float param_35 = _3778;\n                        float param_36 = _3892;\n                        float _3907 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3907;\n                        int2 param_37 = _3774 + int2(0, 1);\n                        int2 param_38 = _3763;\n                        float param_39 = _3679;\n                        float param_40 = _3685;\n                        float param_41 = _3778;\n                        float param_42 = _3907;\n                        float _3922 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3922;\n                        int2 param_43 = _3774 + int2(1);\n                        int2 param_44 = _3763;\n                        float param_45 = _3679;\n                        float param_46 = _3685;\n                        float param_47 = _3778;\n                        float param_48 = _3922;\n                        float _3937 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3937;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3940 = !traced;\n    bool _3947;\n    if (!_3940)\n    {\n        _3947 = _714.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3947 = _3940;\n    }\n    if (_3947)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _714, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2376, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2376, texture2d<float> fa_screen_tex)\n{\n    bool _6099 = _714.fa_ct_a.x < 0.5;\n    bool _6106;\n    if (!_6099)\n    {\n        _6106 = _2376.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6106 = _6099;\n    }\n    if (_6106)\n    {\n        return 1.0;\n    }\n    int param = (int(_2376.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6119 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6120 = _6119.y;\n    float len = _6120;\n    if (_6120 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6132 = length(world - _714.fa_camera_pos.xyz);\n    float _6141 = 1.0 - smoothstep(0.5 * _714.fa_ct_b.x, _714.fa_ct_b.x, _6132);\n    if (_6141 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6147 = len;\n    float _6150 = fast::min(_6147, 0.89999997615814208984375 * dist);\n    len = _6150;\n    float _6155 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6132);\n    float _6160 = _6155 + (0.5 * _6150);\n    float3 _6166 = world + (gn * _6155);\n    float _6168 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _6229;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6183 = (float(k) + _6168) * 0.083333335816860198974609375;\n        float3 _6191 = _6166 + (l * (_6183 * len));\n        float4 _6197 = float4(_6191, 1.0);\n        float _6202 = dot(_714.fa_ct_vpw, _6197);\n        if (_6202 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6220 = float2(dot(_714.fa_ct_vpx, _6197), dot(_714.fa_ct_vpy, _6197)) / float2(_6202);\n        float _6224 = _6220.x * 0.5;\n        float _6225 = _6224 + 0.5;\n        if (_714.fa_ct_a.y > 0.5)\n        {\n            _6229 = (_6220.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6229 = 0.5 - (_6220.y * 0.5);\n        }\n        bool _6245 = _6225 < 0.0;\n        bool _6252;\n        if (!_6245)\n        {\n            _6252 = _6225 >= 1.0;\n        }\n        else\n        {\n            _6252 = _6245;\n        }\n        bool _6259;\n        if (!_6252)\n        {\n            _6259 = _6229 < 0.0;\n        }\n        else\n        {\n            _6259 = _6252;\n        }\n        bool _6266;\n        if (!_6259)\n        {\n            _6266 = _6229 >= 1.0;\n        }\n        else\n        {\n            _6266 = _6259;\n        }\n        if (_6266)\n        {\n            break;\n        }\n        float4 _6290 = fa_screen_tex.read(uint2(clamp(int2(float2(_6225, _6229) * _714.fa_ct_a.zw), int2(0), int2(_714.fa_ct_a.zw) - int2(1))), 0);\n        if (_6290.w < 0.5)\n        {\n            continue;\n        }\n        float _6308 = (dot(_714.fa_ct_fwd.xyz, _6191) + _714.fa_ct_fwd.w) - _6290.x;\n        if ((_6308 > _6155) && (_6308 < _6160))\n        {\n            occ = fast::max(occ, (1.0 - (_6183 * _6183)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6225, 0.5 - _6224), fast::min(_6229, 1.0 - _6229))));\n        }\n    }\n    return 1.0 - (occ * _6141);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2376, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6970 = fa_baked_keep(param, _714, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6970 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _714, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6996 = fa_light_sample_n(param_2, param_3, param_4, _714, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _11374 = _6996.color;\n    float _11375 = _6996.attenuation;\n    float _11376 = _6996.shadow;\n    bool _6999 = _6996.type == 0;\n    if (_6999 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6996.direction;\n        float _7010 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _714, fa_shadow_smp, gl_FragCoord, _2376, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11376 = _7010;\n        _11374 *= _7010;\n    }\n    else\n    {\n        bool _7021 = _6996.type != 0;\n        bool _7027;\n        if (_7021)\n        {\n            _7027 = _11375 > 0.0;\n        }\n        else\n        {\n            _7027 = _7021;\n        }\n        if (_7027)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _714);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6996.direction;\n            float _7046 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _714, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2376, fa_shadow_tex, fa_screen_tex);\n            _11376 = _7046;\n            _11374 *= _7046;\n        }\n    }\n    bool _7056 = _714.fa_ct_a.x > 0.5;\n    bool _7062;\n    if (_7056)\n    {\n        _7062 = _11375 > 0.0;\n    }\n    else\n    {\n        _7062 = _7056;\n    }\n    if (_7062)\n    {\n        float _7069;\n        if (_6999)\n        {\n            _7069 = 1000000000.0;\n        }\n        else\n        {\n            _7069 = _6996._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6996.direction;\n        float param_18 = _7069;\n        float _7087 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _714, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2376, fa_screen_tex);\n        _11376 *= _7087;\n        _11374 *= _7087;\n    }\n    float _7100 = _11375;\n    float _7101 = _7100 * _6970;\n    _11375 = _7101;\n    float3 _7105 = _11374;\n    float3 _7106 = _7105 * _6970;\n    _11374 = _7106;\n    return LightSample{ _6996.direction, _7106, _7101, _11376, _6996._distance, _6996.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7177 = v - (n * dot(v, n));\n    float3 t = _7177;\n    float _7181 = dot(_7177, _7177);\n    float l2 = _7181;\n    if (_7181 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7191;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7191 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7191 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7191;\n        l2 = dot(_7191, _7191);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7578;\n    if ((j == 0) || (j == 7))\n    {\n        _7578 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7588;\n        if ((j == 3) || (j == 4))\n        {\n            _7588 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7588 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7578 = _7588;\n    }\n    float _7609;\n    if ((j == 1) || (j == 2))\n    {\n        _7609 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7618;\n        if ((j == 5) || (j == 6))\n        {\n            _7618 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7618 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7609 = _7618;\n    }\n    return (pc + (ex * _7578)) + (ey * _7609);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7226 = dot(a, a);\n    float _7230 = dot(b, b);\n    if ((_7226 < 1.0000000195414813782625560981111e-24) || (_7230 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7244 = a * rsqrt(_7226);\n    float3 _7249 = b * rsqrt(_7230);\n    float _7253 = dot(_7244, _7249);\n    float _7256 = abs(_7253);\n    float g = (((((((((((0.0416471660137176513671875 * _7256) - 0.1924748718738555908203125) * _7256) + 0.4179156124591827392578125) * _7256) - 0.616057217121124267578125) * _7256) + 0.777722418308258056640625) * _7256) - 0.999542415142059326171875) * _7256) + 1.570791721343994140625;\n    if (_7253 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7253 * _7253), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7244, _7249) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7313 = a.z > 0.0;\n    bool _7317 = b.z > 0.0;\n    if (_7313 && _7317)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7313 != _7317)\n        {\n            float3 _7352 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7352.z = 0.0;\n            if (_7313)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7352;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7352;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7352;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7352;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7401 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7427 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7453 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7479 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7401;\n    float3 param_1 = _7427;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7427;\n    float3 param_7 = _7453;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7453;\n    float3 param_13 = _7479;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7479;\n    float3 param_19 = _7401;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7647 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7665;\n    for (int k = 0; k < (2 * _7647); k++)\n    {\n        bool _7662 = k >= _7647;\n        if (_7662)\n        {\n            _7665 = k - _7647;\n        }\n        else\n        {\n            _7665 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7647 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7711 = 2 * _7665;\n            int param_4 = _7711 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7711 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7711 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7662));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7759 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7662)\n        {\n            float2 _11644 = sum;\n            _11644.y = _11644.y + _7759;\n            sum = _11644;\n        }\n        else\n        {\n            float2 _11647 = sum;\n            _11647.x = _11647.x + _7759;\n            sum = _11647;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7783 = fa_light_base(param, _714);\n    int param_1 = _7783;\n    int param_2 = _7783 + 1;\n    int param_3 = _7783 + 2;\n    int param_4 = _7783 + 4;\n    float4 _7805 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7783 + 5;\n    float4 _7810 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7783 + 6;\n    float4 _7815 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7816 = _7815.w;\n    float3 _7821 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7823 = _7816 < 1.5;\n    bool _7830;\n    if (_7823)\n    {\n        _7830 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7821) >= 0.0;\n    }\n    else\n    {\n        _7830 = _7823;\n    }\n    if (_7830)\n    {\n        return float3(0.0);\n    }\n    bool _7839 = (_7816 > 0.5) && _7823;\n    float _7843 = _7839 ? 1.0539000034332275390625 : 1.0;\n    float3 _7846 = _7805.xyz;\n    float _7848 = _7805.w;\n    float3 _7854 = _7810.xyz;\n    float _7856 = _7810.w;\n    float3 up = _7854 * (_7856 * _7843);\n    float _7862;\n    if (_7839)\n    {\n        _7862 = (3.1415927410125732421875 * _7848) * _7848;\n    }\n    else\n    {\n        _7862 = (4.0 * _7848) * _7856;\n    }\n    if (_7816 > 1.5)\n    {\n        float3 _7888 = cross(_7846, -_7821);\n        float3 perp = _7888;\n        float _7892 = dot(_7888, _7888);\n        float3 _7895;\n        if (_7892 > 1.0000000133514319600180897396058e-10)\n        {\n            _7895 = perp * rsqrt(_7892);\n        }\n        else\n        {\n            _7895 = _7854;\n        }\n        perp = _7895;\n        up = _7895 * _7856;\n    }\n    float _7916 = fast::max(_7862, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7926 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7926;\n    float3 param_10 = n;\n    float3 param_11 = _7821;\n    float3 param_12 = _7926;\n    float3 param_13 = n;\n    float3 param_14 = _7846 * (_7848 * _7843);\n    float3 param_15 = _7926;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7957 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _7957;\n    float2 param_21 = _7957 + float2(64.0, 0.0);\n    float4 _7967 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7816;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7979 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7979.x) + (((f0 * _7967.x) + ((float3(f90) - f0) * _7967.y)) * _7979.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7821, _7821)) + _7916) / _7916) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _714) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5710 = 1.0 / alpha;\n    return ((2.0 + _5710) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5710)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5745 = fast::max(dot(L.nc, l), 0.0);\n    float _5751 = fast::max(dot(L.nc, h), 0.0);\n    float _5760 = ((_5751 * _5751) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5760) * _5760)) * (0.5 / fast::max(mix((2.0 * _5745) * L.coat_ndv, _5745 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5745)) * _5745;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8016;\n    if (bool(L.sheen_on))\n    {\n        _8016 = L.sheen_scale;\n    }\n    else\n    {\n        _8016 = 1.0;\n    }\n    float3 result = base * (L.keep * _8016);\n    float3 _8029 = fast::normalize(l + v);\n    int param = li;\n    float3 _8040 = fa_light_rgb(param, _714, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8049 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _8029), 0.0);\n        float param_3 = _8049;\n        float param_4 = ndv;\n        result += ((L.sheen * _8040) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8049)) * _8049) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8029;\n        float param_8 = fast::max(dot(v, _8029), 0.0);\n        result += (_8040 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5613 = tdh / at;\n    float _5617 = bdh / ab;\n    float _5629 = ((_5613 * _5613) + (_5617 * _5617)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5629) * _5629);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5813 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5817 = fast::max(_5813 * 0.25, 1.0);\n    float _5839 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5843 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5839) * powr(sqrt(fast::max(1.0 - (_5839 * _5839), 0.0)), _5813)) * (_5813 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5843) * powr(sqrt(fast::max(1.0 - (_5843 * _5843), 0.0)), _5817)) * (_5817 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5890 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5903 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5969 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5969) * _5969);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5903 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5890);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5903;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5903 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5890, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5890));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4875 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4878 = _4875.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4878 * _4878, exp2((-9.27999973297119140625) * ndv)) * _4878) + _4875.y)) + _4875.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4306 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4313 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4320 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4326 = dot(bx.xyz, d);\n    float _4330 = dot(by.xyz, d);\n    float _4334 = dot(bz.xyz, d);\n    float _4340;\n    if (_4326 > 9.9999999747524270787835121154785e-07)\n    {\n        _4340 = (1.0 - _4306) / _4326;\n    }\n    else\n    {\n        float _4354;\n        if (_4326 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4354 = ((-1.0) - _4306) / _4326;\n        }\n        else\n        {\n            _4354 = 1000000015047466219876688855040.0;\n        }\n        _4340 = _4354;\n    }\n    float tx = _4340;\n    float _4371;\n    if (_4330 > 9.9999999747524270787835121154785e-07)\n    {\n        _4371 = (1.0 - _4313) / _4330;\n    }\n    else\n    {\n        float _4384;\n        if (_4330 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4384 = ((-1.0) - _4313) / _4330;\n        }\n        else\n        {\n            _4384 = 1000000015047466219876688855040.0;\n        }\n        _4371 = _4384;\n    }\n    float ty = _4371;\n    float _4400;\n    if (_4334 > 9.9999999747524270787835121154785e-07)\n    {\n        _4400 = (1.0 - _4320) / _4334;\n    }\n    else\n    {\n        float _4413;\n        if (_4334 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4413 = ((-1.0) - _4320) / _4334;\n        }\n        else\n        {\n            _4413 = 1000000015047466219876688855040.0;\n        }\n        _4400 = _4413;\n    }\n    float _4425 = tx;\n    float _4428 = (_4425 > 0.0) ? _4425 : 1000000015047466219876688855040.0;\n    tx = _4428;\n    float _4429 = ty;\n    float _4432 = (_4429 > 0.0) ? _4429 : 1000000015047466219876688855040.0;\n    ty = _4432;\n    float _4442 = fast::min(_4428, fast::min(_4432, (_4400 > 0.0) ? _4400 : 1000000015047466219876688855040.0));\n    if (_4442 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4458 = (fa_world_pos + (d * _4442)) - posw.xyz;\n    float3 _4463;\n    if (dot(_4458, _4458) > 1.0000000133514319600180897396058e-10)\n    {\n        _4463 = fast::normalize(_4458);\n    }\n    else\n    {\n        _4463 = d;\n    }\n    return _4463;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4138;\n    if (lv == 0)\n    {\n        _4138 = 0.0;\n    }\n    else\n    {\n        _4138 = res + 2.0;\n    }\n    float _4148;\n    if (lv == 0)\n    {\n        _4148 = 0.0;\n    }\n    else\n    {\n        _4148 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4138, _4148)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4194;\n    if (res > 64.5)\n    {\n        _4194 = 5.0;\n    }\n    else\n    {\n        _4194 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4209 = fast::clamp(rough, 0.0, 1.0) * (_4194 - 1.0);\n    int _4216 = int(fast::min(floor(_4209), _4194 - 2.0));\n    float _4221 = _4209 - float(_4216);\n    float3 param = d;\n    float2 _4225 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4216;\n    float2 param_4 = _4225;\n    float3 _4235 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4221 < 0.00200000009499490261077880859375)\n    {\n        return _4235;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4216 + 1;\n    float2 param_8 = _4225;\n    return mix(_4235, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4221));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _714, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4489 = (1.0 - _714.fa_rpa_tile.w) - _714.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4493 = _4489 > 0.0005000000237487256526947021484375;\n    bool _4500;\n    if (_4493)\n    {\n        _4500 = _714.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4500 = _4493;\n    }\n    if (_4500)\n    {\n        float _4506 = rough * rough;\n        float _4537 = 0.60000002384185791015625 * _4506;\n        outc = mix(mix(_714.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_714.fa_env_horizon.xyz, _714.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4506)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4537, 0.0500000007450580596923828125 + _4537, d.y))), ((_714.fa_env_sky.xyz + _714.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4506 * 0.60000002384185791015625)) * _4489;\n    }\n    float4 _4601;\n    float4 _4622;\n    float4 _4636;\n    float4 _4650;\n    float4 _4664;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _714.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4489;\n        bool _4591;\n        if (_4493)\n        {\n            _4591 = _714.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4591 = _4493;\n        }\n        bool run = _4591;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4601 = _714.fa_rpa_tile;\n            }\n            else\n            {\n                _4601 = _714.fa_rpb_tile;\n            }\n            origin = _4601.xy;\n            res = _4601.z;\n            wgt = _4601.w;\n            run = _4601.w > 0.0;\n            if (t == 1)\n            {\n                _4622 = _714.fa_rpa_pos;\n            }\n            else\n            {\n                _4622 = _714.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4636 = _714.fa_rpa_bx;\n            }\n            else\n            {\n                _4636 = _714.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4650 = _714.fa_rpa_by;\n            }\n            else\n            {\n                _4650 = _714.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4664 = _714.fa_rpa_bz;\n            }\n            else\n            {\n                _4664 = _714.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4622;\n                float4 param_2 = _4636;\n                float4 param_3 = _4650;\n                float4 param_4 = _4664;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_714);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _714, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5433 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5433, _5433) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5433), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5461;\n            if (L.aniso >= 0.0)\n            {\n                _5461 = L.b;\n            }\n            else\n            {\n                _5461 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5461, v), _5461), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5492 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5492.x) + (float3(L.f90) * _5492.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5562 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5562.x) + _5562.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _714, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _714)\n{\n    return fast::max(floor(_714.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _714)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _714).y;\n    }\n    return float2(_714.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6412 = fa_xm_size(param, _714);\n    int param_1 = k;\n    float2 _6416 = fa_xm_origin(param_1, _714);\n    float2 _6422 = (uv * _6412) - float2(0.5);\n    float2 _6425 = fract(_6422);\n    float2 _6428 = floor(_6422);\n    float2 param_2 = _6412;\n    float2 param_3 = _6416;\n    float2 param_4 = _6428;\n    float2 param_5 = _6412;\n    float2 param_6 = _6416;\n    float2 param_7 = _6428 + float2(1.0, 0.0);\n    float2 param_8 = _6412;\n    float2 param_9 = _6416;\n    float2 param_10 = _6428 + float2(0.0, 1.0);\n    float2 param_11 = _6412;\n    float2 param_12 = _6416;\n    float2 param_13 = _6428 + float2(1.0);\n    float3 _6470 = float3(_6425.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6470), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6470), float3(_6425.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6489 = fast::max(_714.fa_tr_b.w - 1.0, 0.0);\n    float _6493 = fast::clamp(lod, 0.0, _6489);\n    int _6497 = int(floor(_6493));\n    int param = _6497;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _714, fa_shadow_smp, fa_screen_tex);\n    float _6507 = float(_6497);\n    float _6508 = _6493 - _6507;\n    bool _6510 = _6508 > 0.001000000047497451305389404296875;\n    bool _6517;\n    if (_6510)\n    {\n        _6517 = _6507 < _6489;\n    }\n    else\n    {\n        _6517 = _6510;\n    }\n    if (_6517)\n    {\n        int param_2 = _6497 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _714, fa_shadow_smp, fa_screen_tex), float3(_6508));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6543 = fa_env_brdf(param, param_1);\n    float3 _6567 = ((float3(1.0) - fast::clamp((f0 * _6543.x) + (float3(f90) * _6543.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6567;\n    float _6573 = fast::max(s.thickness, 0.0);\n    bool _6578 = _6573 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6578)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6573);\n    }\n    bool _6603 = _714.fa_tr_a.w > 1.5;\n    bool _6609;\n    if (_6603)\n    {\n        _6609 = _714.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6609 = _6603;\n    }\n    bool _6616;\n    if (!_6609)\n    {\n        _6616 = _714.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6616 = _6609;\n    }\n    if (_6616)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6631 = float4(fa_world_pos, 1.0);\n    float _6636 = dot(_714.fa_ct_vpw, _6631);\n    float2 uv0 = float2(0.5);\n    if (_6636 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6654 = float2(dot(_714.fa_ct_vpx, _6631), dot(_714.fa_ct_vpy, _6631)) / float2(_6636);\n        float _6662;\n        if (_714.fa_ct_a.y > 0.5)\n        {\n            _6662 = (_6654.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6662 = 0.5 - (_6654.y * 0.5);\n        }\n        uv0 = float2((_6654.x * 0.5) + 0.5, _6662);\n    }\n    if (_714.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6683 = fa_xm_size(param_2, _714);\n        float2 _6691 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6683);\n        if (fa_screen_tex.read(uint2(int2(_6691)), 0).w > 0.5)\n        {\n            int _6711 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6734 = abs(dx) > _6711;\n                    bool _6742;\n                    if (!_6734)\n                    {\n                        _6742 = abs(dy) > _6711;\n                    }\n                    else\n                    {\n                        _6742 = _6734;\n                    }\n                    if (_6742)\n                    {\n                        continue;\n                    }\n                    float4 _6763 = fa_screen_tex.read(uint2(int2(fast::clamp(_6691 + float2(float(dx), float(dy)), float2(0.0), _6683 - float2(1.0)))), 0);\n                    if (_6763.w > 0.5)\n                    {\n                        acc += _6763.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6567 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6578)\n    {\n        float4 _6811 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6573), 1.0);\n        float _6816 = dot(_714.fa_ct_vpw, _6811);\n        uv = float2(0.5);\n        if (_6816 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6833 = float2(dot(_714.fa_ct_vpx, _6811), dot(_714.fa_ct_vpy, _6811)) / float2(_6816);\n            float _6841;\n            if (_714.fa_ct_a.y > 0.5)\n            {\n                _6841 = (_6833.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6841 = 0.5 - (_6833.y * 0.5);\n            }\n            uv = float2((_6833.x * 0.5) + 0.5, _6841);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_714.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _714, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2376)\n{\n    if (_2376.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3335 = int(_2376.fa_shadow_cfg.x + 0.5);\n    float _3345 = dot(world - _2376.fa_shadow_eye.xyz, _2376.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3350 = _3335 > 0;\n    bool _3359;\n    if (_3350)\n    {\n        int param = _3335 - 1;\n        _3359 = _3345 <= fa_shadow_split_at(param, _2376);\n    }\n    else\n    {\n        _3359 = _3350;\n    }\n    if (_3359)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3365 = _3335 > 1;\n        bool _3372;\n        if (_3365)\n        {\n            _3372 = _3345 > _2376.fa_shadow_split.x;\n        }\n        else\n        {\n            _3372 = _3365;\n        }\n        if (_3372)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3378 = _3335 > 2;\n        bool _3385;\n        if (_3378)\n        {\n            _3385 = _3345 > _2376.fa_shadow_split.y;\n        }\n        else\n        {\n            _3385 = _3378;\n        }\n        if (_3385)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3391 = _3335 > 3;\n        bool _3398;\n        if (_3391)\n        {\n            _3398 = _3345 > _2376.fa_shadow_split.z;\n        }\n        else\n        {\n            _3398 = _3391;\n        }\n        if (_3398)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8172 = int2(frag) & int2(3);\n    int _8175 = _8172.x;\n    int _8178 = _8172.y;\n    int _8179 = _8178 & 1;\n    int _8192 = _8178 >> 1;\n    return (float((4 * ((2 * ((_8175 & 1) ^ _8179)) + _8179)) + ((2 * ((_8175 >> 1) ^ _8192)) + _8192)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _714, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8215 = _714.fa_retro.z > 0.5;\n    if (_8215)\n    {\n        float3 param = c;\n        float3 _8220 = fa_linear_to_srgb(param);\n        c = _8220;\n    }\n    float _8225 = exp2(_714.fa_retro.x) - 1.0;\n    float _8230;\n    if (_714.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8230 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8230 = 0.5;\n    }\n    c = floor((c * _8225) + float3(_8230)) / float3(_8225);\n    if (_8215)\n    {\n        float3 param_2 = c;\n        float3 _8256 = fa_srgb_to_linear(param_2);\n        c = _8256;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _714 [[buffer(1)]], constant fa_shadows& _2376 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _10895 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _10895 = -_10895;\n    }\n    float2 param = in.fa_uv;\n    float2 _10055 = fa_retro_uv(param, _714, gl_FragCoord);\n    float4 _10898 = in.fa_vertex_color;\n    bool _10064 = in.fa_vertex_color.w < (-0.5);\n    if (_10064)\n    {\n        _10898 = float4(1.0);\n    }\n    float3 _10075 = fast::normalize(_714.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _714, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _10895, in.fa_world_tangent, _10055, _10898, _10075, short(gl_FrontFacing) };\n    Surface _10083 = fa_standard_surface(param_2, _714, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10926 = _10083.albedo;\n    float _10927 = _10083.alpha;\n    float3 _10928 = _10083.normal;\n    float _10929 = _10083.metallic;\n    float _10930 = _10083.roughness;\n    float _10931 = _10083.occlusion;\n    float3 _10932 = _10083.emission;\n    float _10933 = _10083.clearcoat;\n    float _10934 = _10083.clearcoat_roughness;\n    float3 _10935 = _10083.sheen_color;\n    float _10936 = _10083.sheen_roughness;\n    float _10937 = _10083.anisotropy;\n    float _10938 = _10083.anisotropy_rotation;\n    float _10939 = _10083.specular;\n    float _10940 = _10083.ior;\n    float3 _10941 = _10083.specular_color;\n    float _10942 = _10083.transmission;\n    float _10943 = _10083.thickness;\n    float3 _10944 = _10083.attenuation_color;\n    float _10945 = _10083.attenuation_distance;\n    float _10946 = _10083.hair;\n    float _10947 = _10083.hair_shift;\n    float _10948 = _10083.hair_secondary_shift;\n    float3 _10949 = _10083.hair_secondary_color;\n    float _10950 = _10083.hair_wrap;\n    float2 _10951 = _10083.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _10895, in.fa_world_tangent, _10055, _10898, _10075, short(gl_FrontFacing) };\n    Surface param_4 = _10083;\n    surface(param_3, param_4);\n    _10926 = param_4.albedo;\n    _10927 = param_4.alpha;\n    _10928 = param_4.normal;\n    _10929 = param_4.metallic;\n    _10930 = param_4.roughness;\n    _10931 = param_4.occlusion;\n    _10932 = param_4.emission;\n    _10933 = param_4.clearcoat;\n    _10934 = param_4.clearcoat_roughness;\n    _10935 = param_4.sheen_color;\n    _10936 = param_4.sheen_roughness;\n    _10937 = param_4.anisotropy;\n    _10938 = param_4.anisotropy_rotation;\n    _10939 = param_4.specular;\n    _10940 = param_4.ior;\n    _10941 = param_4.specular_color;\n    _10942 = param_4.transmission;\n    _10943 = param_4.thickness;\n    _10944 = param_4.attenuation_color;\n    _10945 = param_4.attenuation_distance;\n    _10946 = param_4.hair;\n    _10947 = param_4.hair_shift;\n    _10948 = param_4.hair_secondary_shift;\n    _10949 = param_4.hair_secondary_color;\n    _10950 = param_4.hair_wrap;\n    _10951 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _10895;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _714, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10926 = param_7;\n    _10928 = param_8;\n    if (_714.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _10926, _10927, _10928, _10929, _10930, _10931, _10932, _10933, _10934, _10935, _10936, _10937, _10938, _10939, _10940, _10941, _10942, _10943, _10944, _10945, _10946, _10947, _10948, _10949, _10950, _10951 };\n        float3 param_10 = _10895;\n        fa_apply_weather(param_9, param_10, fa_footprint, _714, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _10926 = param_9.albedo;\n        _10927 = param_9.alpha;\n        _10928 = param_9.normal;\n        _10929 = param_9.metallic;\n        _10930 = param_9.roughness;\n        _10931 = param_9.occlusion;\n        _10932 = param_9.emission;\n        _10933 = param_9.clearcoat;\n        _10934 = param_9.clearcoat_roughness;\n        _10935 = param_9.sheen_color;\n        _10936 = param_9.sheen_roughness;\n        _10937 = param_9.anisotropy;\n        _10938 = param_9.anisotropy_rotation;\n        _10939 = param_9.specular;\n        _10940 = param_9.ior;\n        _10941 = param_9.specular_color;\n        _10942 = param_9.transmission;\n        _10943 = param_9.thickness;\n        _10944 = param_9.attenuation_color;\n        _10945 = param_9.attenuation_distance;\n        _10946 = param_9.hair;\n        _10947 = param_9.hair_shift;\n        _10948 = param_9.hair_secondary_shift;\n        _10949 = param_9.hair_secondary_color;\n        _10950 = param_9.hair_wrap;\n        _10951 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_10064)\n    {\n        float3 _10127;\n        if (_714.fa_retro.z > 0.5)\n        {\n            float3 param_11 = in.fa_vertex_color.xyz;\n            float3 _10133 = fa_srgb_to_linear(param_11);\n            _10127 = _10133;\n        }\n        else\n        {\n            _10127 = in.fa_vertex_color.xyz;\n        }\n        result = _10127;\n    }\n    else\n    {\n        if (_714.fa_emissive.w > 0.5)\n        {\n            result = _10926;\n        }\n        else\n        {\n            float3 _10153 = fast::normalize(_10928);\n            float _10160 = fast::clamp(_10929, 0.0, 1.0);\n            float _10164 = fast::clamp(_10930, 0.0500000007450580596923828125, 1.0);\n            float _10168 = _10164 * _10164;\n            float _10172 = _10168 * _10168;\n            float _10177 = fast::max(dot(_10153, _10075), 9.9999997473787516355514526367188e-05);\n            float _10183 = 1.0 - _10160;\n            float _10184 = fast::clamp(_10942, 0.0, 1.0) * _10183;\n            float3 _10193 = (_10926 * _10183) * (1.0 - _10184);\n            float3 _10200 = mix(float3(0.039999999105930328369140625), _10926, float3(_10160));\n            float3 f0 = _10200;\n            SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _10895, in.fa_world_tangent, _10055, _10898, _10075, short(gl_FrontFacing) };\n            Surface param_13 = Surface{ _10926, _10927, _10928, _10929, _10930, _10931, _10932, _10933, _10934, _10935, _10936, _10937, _10938, _10939, _10940, _10941, _10942, _10943, _10944, _10945, _10946, _10947, _10948, _10949, _10950, _10951 };\n            float3 param_14 = _10153;\n            float3 param_15 = _10075;\n            float param_16 = _10160;\n            float param_17 = _10164;\n            float3 param_18 = _10200;\n            FaLayers _10216 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            float3 param_19 = _10153;\n            float3 lit = (fa_indirect_diffuse(param_19, _714, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10193) * _10931;\n            if (_10216.on)\n            {\n                lit *= _10216.base_scale;\n            }\n            int _10238 = fa_cl_ndir + fa_cl_local;\n            float _10326;\n            for (int ln = 0; ln < _10238; ln++)\n            {\n                int param_20 = ln;\n                int _10251 = fa_cl_light(param_20, _714, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n                int param_21 = _10251;\n                if (fa_baked_keep(param_21, _714, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n                {\n                    continue;\n                }\n                float3 sgn = _10895;\n                bool _10264 = _714.fa_leaf_a.x > 0.0;\n                bool _10271;\n                if (_10264)\n                {\n                    int param_22 = _10251;\n                    _10271 = fa_light_type(param_22, _714, fa_light_tex, fa_shadow_smp) < 2.5;\n                }\n                else\n                {\n                    _10271 = _10264;\n                }\n                if (_10271)\n                {\n                    int param_23 = _10251;\n                    float3 param_24 = in.fa_world_pos;\n                    float3 param_25 = _10895;\n                    sgn = fa_leaf_shadow_normal(param_23, param_24, param_25, _714, fa_light_tex, fa_shadow_smp);\n                }\n                int param_26 = _10251;\n                float3 param_27 = in.fa_world_pos;\n                float3 param_28 = sgn;\n                LightSample _10290 = fa_light_shadowed(param_26, param_27, param_28, fa_rt_slope, _714, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2376, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n                float _10297 = dot(_10153, _10290.direction);\n                float _10298 = fast::max(_10297, 0.0);\n                float _10304 = _10290.attenuation * _10290.shadow;\n                float3 _10309 = fast::normalize(_10290.direction + _10075);\n                float _10314 = fast::max(dot(_10153, _10309), 0.0);\n                float _10319 = fast::max(dot(_10075, _10309), 0.0);\n                if (fa_light_is_area)\n                {\n                    if (_10216.on)\n                    {\n                        _10326 = _10216.f90;\n                    }\n                    else\n                    {\n                        _10326 = 1.0;\n                    }\n                    int param_29 = _10251;\n                    float3 param_30 = in.fa_world_pos;\n                    float3 param_31 = _10153;\n                    float3 param_32 = _10075;\n                    float3 param_33 = _10193;\n                    float3 param_34 = f0;\n                    float param_35 = _10326;\n                    float param_36 = _10164;\n                    float param_37 = _10177;\n                    float param_38 = _10304;\n                    float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, _714, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                    if (_10216.on)\n                    {\n                        FaLayers param_39 = _10216;\n                        float3 param_40 = area;\n                        int param_41 = _10251;\n                        float3 param_42 = _10153;\n                        float3 param_43 = _10075;\n                        float3 param_44 = _10290.direction;\n                        float param_45 = _10177;\n                        float param_46 = _10304;\n                        area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, _714, fa_light_tex, fa_shadow_smp);\n                    }\n                    lit += area;\n                }\n                else\n                {\n                    if (_10216.on)\n                    {\n                        FaLayers param_47 = _10216;\n                        float3 param_48 = _10193;\n                        float3 param_49 = f0;\n                        float3 param_50 = _10153;\n                        float3 param_51 = _10075;\n                        float3 param_52 = _10290.direction;\n                        float3 param_53 = _10309;\n                        float param_54 = _10298;\n                        float param_55 = _10177;\n                        float param_56 = _10314;\n                        float param_57 = _10319;\n                        float param_58 = _10168;\n                        float param_59 = _10172;\n                        int param_60 = _10251;\n                        lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60, _714, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10304));\n                    }\n                    else\n                    {\n                        float _10428 = ((_10314 * _10314) * (_10172 - 1.0)) + 1.0;\n                        int param_61 = _10251;\n                        lit += (((_10193 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10319, 5.0))) * (((_10172 / ((3.1415927410125732421875 * _10428) * _10428)) * (0.5 / fast::max(mix((2.0 * _10298) * _10177, _10298 + _10177, _10168), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10298))) * (fa_light_rgb(param_61, _714, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10298 * _10304));\n                    }\n                }\n                if (_10264 && (!fa_light_is_area))\n                {\n                    float _10496 = fast::clamp(-_10297, 0.0, 1.0);\n                    if (_10496 > 0.0)\n                    {\n                        int param_62 = _10251;\n                        lit += (((_10193 * _714.fa_leaf_b.xyz) * (fa_light_rgb(param_62, _714, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_10304 * _10496) * powr(fast::clamp(dot(_10075, -_10290.direction), 9.9999997473787516355514526367188e-05, 1.0), _714.fa_leaf_a.y)) * _714.fa_leaf_a.x));\n                    }\n                }\n            }\n            FaLayers param_63 = _10216;\n            float3 param_64 = _10153;\n            float3 param_65 = _10075;\n            float3 param_66 = f0;\n            float param_67 = _10164;\n            float param_68 = _10931;\n            lit += fa_layers_ibl(param_63, param_64, param_65, param_66, param_67, param_68, _714, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n            if (_10184 > 0.0)\n            {\n                float _10557;\n                if (_10216.on)\n                {\n                    _10557 = _10216.f90;\n                }\n                else\n                {\n                    _10557 = 1.0;\n                }\n                float _10565;\n                if (_10216.on)\n                {\n                    _10565 = _10216.base_scale;\n                }\n                else\n                {\n                    _10565 = 1.0;\n                }\n                Surface param_69 = Surface{ _10926, _10927, _10928, _10929, _10930, _10931, _10932, _10933, _10934, _10935, _10936, _10937, _10938, _10939, _10940, _10941, _10942, _10943, _10944, _10945, _10946, _10947, _10948, _10949, _10950, _10951 };\n                float3 param_70 = _10153;\n                float3 param_71 = _10075;\n                float param_72 = _10164;\n                float3 param_73 = f0;\n                float param_74 = _10557;\n                float param_75 = _10565;\n                float param_76 = _10184;\n                float param_77 = fa_tr_blend;\n                float3 _10589 = fa_transmitted(param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, param_77, _714, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n                fa_tr_blend = param_77;\n                lit += _10589;\n            }\n            result = lit;\n        }\n    }\n    if (!_10064)\n    {\n        result += _10932;\n    }\n    float3 param_78 = result;\n    float3 param_79 = in.fa_world_pos;\n    result = fa_shadow_debug(param_78, param_79, _2376);\n    bool _10610 = _714.fa_fog.w > 0.0;\n    bool _10617;\n    if (!_10610)\n    {\n        _10617 = _714.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10617 = _10610;\n    }\n    if (_10617)\n    {\n        float3 _10626 = in.fa_world_pos - _714.fa_camera_pos.xyz;\n        float _10632 = dot(_10626, _714.fa_fog_c.xyz);\n        bool _10636 = _714.fa_fog_c.w > 0.5;\n        float _10637;\n        if (_10636)\n        {\n            _10637 = _10632;\n        }\n        else\n        {\n            _10637 = length(_10626);\n        }\n        float _10649 = _10637 - _714.fa_fog_b.x;\n        if (_10649 > 0.0)\n        {\n            float _10658 = _714.fa_fog.w * _10649;\n            float tau = _10658 * _10658;\n            if (_714.fa_fog_b.y > 0.0)\n            {\n                float _10674;\n                if (_10636)\n                {\n                    _10674 = in.fa_world_pos.y - (_714.fa_fog_c.y * _10632);\n                }\n                else\n                {\n                    _10674 = _714.fa_camera_pos.y;\n                }\n                float _10695 = mix(_10674, in.fa_world_pos.y, fast::clamp(_714.fa_fog_b.x / _10637, 0.0, 1.0));\n                float _10699 = in.fa_world_pos.y - _10695;\n                float _10704 = _10695 - _714.fa_fog_b.z;\n                float _10709 = in.fa_world_pos.y - _714.fa_fog_b.z;\n                bool _10712 = _10704 <= 0.0;\n                bool _10713 = !_10712;\n                bool _10719;\n                if (_10713)\n                {\n                    _10719 = _714.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10719 = _10712;\n                }\n                float _10720;\n                if (_10719)\n                {\n                    _10720 = _714.fa_fog_b.y;\n                }\n                else\n                {\n                    _10720 = _714.fa_fog_b.y * exp(-fast::min(_714.fa_fog_b.w * _10704, 80.0));\n                }\n                bool _10747;\n                if (_10713)\n                {\n                    _10747 = _714.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10747 = _10712;\n                }\n                float _10748;\n                if (_10747)\n                {\n                    _10748 = _714.fa_fog_b.y * _10704;\n                }\n                else\n                {\n                    _10748 = (_714.fa_fog_b.y * (1.0 - exp(-fast::min(_714.fa_fog_b.w * _10704, 80.0)))) / _714.fa_fog_b.w;\n                }\n                bool _10773 = _10709 <= 0.0;\n                bool _10780;\n                if (!_10773)\n                {\n                    _10780 = _714.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10780 = _10773;\n                }\n                float _10781;\n                if (_10780)\n                {\n                    _10781 = _714.fa_fog_b.y * _10709;\n                }\n                else\n                {\n                    _10781 = (_714.fa_fog_b.y * (1.0 - exp(-fast::min(_714.fa_fog_b.w * _10709, 80.0)))) / _714.fa_fog_b.w;\n                }\n                float _10808;\n                if (abs(_10699) < 0.001000000047497451305389404296875)\n                {\n                    _10808 = _10720;\n                }\n                else\n                {\n                    _10808 = (_10781 - _10748) / _10699;\n                }\n                tau += (_10649 * fast::max(_10808, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_714.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10637 - _714.fa_retro_b.x) / fast::max(_714.fa_retro_b.y - _714.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _714.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10861 = 1.0 - fa_tr_blend;\n        result /= float3(_10861);\n        _10927 *= _10861;\n    }\n    if (_714.fa_retro.x > 0.0)\n    {\n        float3 param_80 = result;\n        float3 _10878 = fa_retro_depth(param_80, _714, gl_FragCoord);\n        result = _10878;\n    }\n    out.fa_frag_color = float4(result, _10927);\n    return out;\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_64",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_274",
            "msl_buffer_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2376",
            "msl_buffer_n": 7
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
              "msl_texture_n": 6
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
          }
        ]
      }
    },
    "mesh_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _447)\n{\n    int _450 = int(_447.fa_skin_info.y);\n    return (_450 == (-2)) ? fa_anim_header : _450;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _447, thread uint& gl_VertexIndex)\n{\n    int _460 = fa_morph_header(fa_anim_header, _447);\n    if (_460 < 0)\n    {\n        return;\n    }\n    int param = _460;\n    float4 _469 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _475 = min(int(_469.x), 64);\n    int _479 = int(_469.y);\n    int _484 = max(int(_469.z), 1);\n    int _488 = int(_469.w);\n    int _491 = _488 & 1;\n    int _492 = 1 + _491;\n    int _496 = _492 + ((_488 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _479)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _536;\n    for (int i = 0; i < _475; i++)\n    {\n        int param_1 = (_460 + 1) + (i >> 1);\n        float4 _531 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _536 = _531.xy;\n        }\n        else\n        {\n            _536 = _531.zw;\n        }\n        int _554 = ((int(_536.x) * _479) + int(gl_VertexIndex)) * _496;\n        int param_2 = _554;\n        int param_3 = _484;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _536.y);\n        if (shading)\n        {\n            if (_491 != 0)\n            {\n                int param_4 = _554 + 1;\n                int param_5 = _484;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _536.y);\n            }\n            if ((_488 & 2) != 0)\n            {\n                int param_6 = _554 + _492;\n                int param_7 = _484;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _536.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _613 = tangent;\n    float3 _615 = _613.xyz + dt;\n    tangent.x = _615.x;\n    tangent.y = _615.y;\n    tangent.z = _615.z;\n    bool _629;\n    if (shading)\n    {\n        _629 = int(_447.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _629 = shading;\n    }\n    if (_629)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_488 & 2) != 0)\n        {\n            float4 _645 = tangent;\n            float4 _647 = tangent;\n            float4 _652 = tangent;\n            float3 _654 = _652.xyz * rsqrt(fast::max(dot(_645.xyz, _647.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _654.x;\n            tangent.y = _654.y;\n            tangent.z = _654.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _447, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _447, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _96)\n{\n    float3 _225 = cross(model[1].xyz, model[2].xyz);\n    float _229 = (dot(model[0].xyz, _225) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_225 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _229, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _229), texcoord0 * _96.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _96, constant fa_material_vs& _304, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _323 = fast::max(_304.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _327 = length(v.world_normal);\n    if ((_323 <= 0.0) || (_327 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _353 = _96.fa_view_proj * float4(v.world_normal / float3(_327), 0.0);\n    float2 _365 = (_353.xy * clip.w) - (clip.xy * _353.w);\n    float _370 = fast::max(_96.fa_retro.y, 0.001000000047497451305389404296875);\n    _365.x = _365.x * _370;\n    float _378 = length(_365);\n    if (_378 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _392 = ((_365 / float2(_378)) * _323) * 2.0;\n        _392.x = _392.x / _370;\n        float _400 = clip.w;\n        float4 _402 = clip;\n        float2 _404 = _402.xy + (_392 * _400);\n        clip.x = _404.x;\n        clip.y = _404.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _96)\n{\n    bool _104 = _96.fa_retro.x > 0.0;\n    bool _111;\n    if (_104)\n    {\n        _111 = p.w > 0.0;\n    }\n    else\n    {\n        _111 = _104;\n    }\n    if (_111)\n    {\n        float2 _125 = float2(_96.fa_retro.x * _96.fa_retro.y, _96.fa_retro.x) * 0.5;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / float2(_129)) * _125) + float2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _96)\n{\n    float2 _153;\n    if (_96.fa_retro.z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _96, constant fa_material_vs& _304, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _686 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _96);\n    float3 _868 = _686.world_pos;\n    fa_world_pos = _868;\n    fa_world_normal = _686.world_normal;\n    fa_world_tangent = _686.world_tangent;\n    fa_vertex_color = _686.color;\n    float4 clip = _96.fa_view_proj * float4(_868, 1.0);\n    if (_96.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _686;\n        float4 param_7 = clip;\n        float3 param_8 = _868;\n        float4 _728 = fa_outline_hull(param_6, param_7, param_8, _96, _304, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _728;\n        fa_vertex_color = float4(_304.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _739 = fa_retro_snap(param_9, _96);\n    clip = _739;\n    float2 param_10 = _686.uv;\n    float4 param_11 = _739;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _96);\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _96 [[buffer(0)]], constant fa_skin& _447 [[buffer(3)]], constant fa_material_vs& _304 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _447, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _96, _304, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_96",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_304",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_447",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2376",
            "msl_buffer_n": 7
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
              "msl_texture_n": 6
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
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
    "mesh_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _165 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_165 >> 16) & 255), float((_165 >> 8) & 255), float(_165 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _424 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _424) & 65535u);\n    return float((weights[i >> 1] >> _424) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _458)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_458.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _471 = int(_458.fa_skin_layout.x);\n    if (_471 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _488 = as_type<float>(weights[i]);\n            int _501 = base + ((int(joints[i]) + ((_488 < 0.0) ? 256 : 0)) * 3);\n            float _504 = abs(_488);\n            int param = _501;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _504);\n            int param_1 = _501 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _504);\n            int param_2 = _501 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _504);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _471)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _555 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_555 == 0.0)\n            {\n                break;\n            }\n            int _566 = base + (param_6 * 3);\n            total += _555;\n            int param_7 = _566;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _555);\n            int param_8 = _566 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _555);\n            int param_9 = _566 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _555);\n        }\n        if ((_471 < 8) && (total > 0.0))\n        {\n            float4 _604 = float4(total);\n            r0 /= _604;\n            r1 /= _604;\n            r2 /= _604;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _86)\n{\n    float3 _214 = cross(model[1].xyz, model[2].xyz);\n    float _218 = (dot(model[0].xyz, _214) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_214 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _218, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _218), texcoord0 * _86.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _86, constant fa_material_vs& _293, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _312 = fast::max(_293.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _316 = length(v.world_normal);\n    if ((_312 <= 0.0) || (_316 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _342 = _86.fa_view_proj * float4(v.world_normal / float3(_316), 0.0);\n    float2 _354 = (_342.xy * clip.w) - (clip.xy * _342.w);\n    float _359 = fast::max(_86.fa_retro.y, 0.001000000047497451305389404296875);\n    _354.x = _354.x * _359;\n    float _367 = length(_354);\n    if (_367 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _381 = ((_354 / float2(_367)) * _312) * 2.0;\n        _381.x = _381.x / _359;\n        float _389 = clip.w;\n        float4 _391 = clip;\n        float2 _393 = _391.xy + (_381 * _389);\n        clip.x = _393.x;\n        clip.y = _393.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _86)\n{\n    bool _93 = _86.fa_retro.x > 0.0;\n    bool _100;\n    if (_93)\n    {\n        _100 = p.w > 0.0;\n    }\n    else\n    {\n        _100 = _93;\n    }\n    if (_100)\n    {\n        float2 _114 = float2(_86.fa_retro.x * _86.fa_retro.y, _86.fa_retro.x) * 0.5;\n        float4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        float2 _130 = (floor(((_115.xy / float2(_118)) * _114) + float2(0.5)) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _86)\n{\n    float2 _142;\n    if (_86.fa_retro.z > 0.5)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _86, constant fa_material_vs& _293, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _678 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _86);\n    float3 _855 = _678.world_pos;\n    fa_world_pos = _855;\n    fa_world_normal = _678.world_normal;\n    fa_world_tangent = _678.world_tangent;\n    fa_vertex_color = _678.color;\n    float4 clip = _86.fa_view_proj * float4(_855, 1.0);\n    if (_86.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _678;\n        float4 param_7 = clip;\n        float3 param_8 = _855;\n        float4 _720 = fa_outline_hull(param_6, param_7, param_8, _86, _293, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _720;\n        fa_vertex_color = float4(_293.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _731 = fa_retro_snap(param_9, _86);\n    clip = _731;\n    float2 param_10 = _678.uv;\n    float4 param_11 = _731;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _86);\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _86 [[buffer(0)]], constant fa_skin& _458 [[buffer(3)]], constant fa_material_vs& _293 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _813 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _458);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _813;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _86, _293, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_86",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_293",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_458",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2376",
            "msl_buffer_n": 7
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
              "msl_texture_n": 6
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _484)\n{\n    int _709 = int(_484.fa_skin_info.y);\n    return (_709 == (-2)) ? fa_anim_header : _709;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _484, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _719 = fa_morph_header(fa_anim_header, _484);\n    if (_719 < 0)\n    {\n        return;\n    }\n    int param = _719;\n    float4 _728 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _734 = min(int(_728.x), 64);\n    int _738 = int(_728.y);\n    int _743 = max(int(_728.z), 1);\n    int _747 = int(_728.w);\n    int _750 = _747 & 1;\n    int _751 = 1 + _750;\n    int _755 = _751 + ((_747 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _738)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _795;\n    for (int i = 0; i < _734; i++)\n    {\n        int param_1 = (_719 + 1) + (i >> 1);\n        float4 _790 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _795 = _790.xy;\n        }\n        else\n        {\n            _795 = _790.zw;\n        }\n        int _813 = ((int(_795.x) * _738) + int(gl_VertexIndex)) * _755;\n        int param_2 = _813;\n        int param_3 = _743;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _795.y);\n        if (shading)\n        {\n            if (_750 != 0)\n            {\n                int param_4 = _813 + 1;\n                int param_5 = _743;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _795.y);\n            }\n            if ((_747 & 2) != 0)\n            {\n                int param_6 = _813 + _751;\n                int param_7 = _743;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _795.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _872 = tangent;\n    float3 _874 = _872.xyz + dt;\n    tangent.x = _874.x;\n    tangent.y = _874.y;\n    tangent.z = _874.z;\n    bool _888;\n    if (shading)\n    {\n        _888 = int(_484.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _888 = shading;\n    }\n    if (_888)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_747 & 2) != 0)\n        {\n            float4 _904 = tangent;\n            float4 _906 = tangent;\n            float4 _911 = tangent;\n            float3 _913 = _911.xyz * rsqrt(fast::max(dot(_904.xyz, _906.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _913.x;\n            tangent.y = _913.y;\n            tangent.z = _913.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _484, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _484, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _450 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _450) & 65535u);\n    return float((weights[i >> 1] >> _450) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _484)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_484.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _497 = int(_484.fa_skin_layout.x);\n    if (_497 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _514 = as_type<float>(weights[i]);\n            int _527 = base + ((int(joints[i]) + ((_514 < 0.0) ? 256 : 0)) * 3);\n            float _530 = abs(_514);\n            int param = _527;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _530);\n            int param_1 = _527 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _530);\n            int param_2 = _527 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _530);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _497)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _581 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_581 == 0.0)\n            {\n                break;\n            }\n            int _592 = base + (param_6 * 3);\n            total += _581;\n            int param_7 = _592;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _581);\n            int param_8 = _592 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _581);\n            int param_9 = _592 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _581);\n        }\n        if ((_497 < 8) && (total > 0.0))\n        {\n            float4 _630 = float4(total);\n            r0 /= _630;\n            r1 /= _630;\n            r2 /= _630;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _112)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _112.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _112, constant fa_material_vs& _319, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _338 = fast::max(_319.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _342 = length(v.world_normal);\n    if ((_338 <= 0.0) || (_342 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _368 = _112.fa_view_proj * float4(v.world_normal / float3(_342), 0.0);\n    float2 _380 = (_368.xy * clip.w) - (clip.xy * _368.w);\n    float _385 = fast::max(_112.fa_retro.y, 0.001000000047497451305389404296875);\n    _380.x = _380.x * _385;\n    float _393 = length(_380);\n    if (_393 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _407 = ((_380 / float2(_393)) * _338) * 2.0;\n        _407.x = _407.x / _385;\n        float _415 = clip.w;\n        float4 _417 = clip;\n        float2 _419 = _417.xy + (_407 * _415);\n        clip.x = _419.x;\n        clip.y = _419.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _112)\n{\n    bool _119 = _112.fa_retro.x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        float2 _140 = float2(_112.fa_retro.x * _112.fa_retro.y, _112.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _112)\n{\n    float2 _168;\n    if (_112.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _112, constant fa_material_vs& _319, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _945 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _112);\n    float3 _1137 = _945.world_pos;\n    fa_world_pos = _1137;\n    fa_world_normal = _945.world_normal;\n    fa_world_tangent = _945.world_tangent;\n    fa_vertex_color = _945.color;\n    float4 clip = _112.fa_view_proj * float4(_1137, 1.0);\n    if (_112.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _945;\n        float4 param_7 = clip;\n        float3 param_8 = _1137;\n        float4 _987 = fa_outline_hull(param_6, param_7, param_8, _112, _319, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        clip = _987;\n        fa_vertex_color = float4(_319.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _998 = fa_retro_snap(param_9, _112);\n    clip = _998;\n    float2 param_10 = _945.uv;\n    float4 param_11 = _998;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _112);\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _112 [[buffer(0)]], constant fa_skin& _484 [[buffer(3)]], constant fa_material_vs& _319 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _484, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1100 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _484);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1100;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _112, _319, fa_vs_outlineMask, fa_vs_outlineMask_smp, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_112",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_319",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_484",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2376",
            "msl_buffer_n": 7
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
              "msl_texture_n": 6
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
            }
          },
          {
            "texture": {
              "slot": 26,
              "stage": "fragment",
              "name": "fa_lightmap",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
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
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _82)\n{\n    return _82.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _82)\n{\n    float3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _82.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _82, constant fa_material_vs& _295, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _314 = fast::max(_295.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _318 = length(v.world_normal);\n    if ((_314 <= 0.0) || (_318 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _344 = _82.fa_view_proj * float4(v.world_normal / float3(_318), 0.0);\n    float2 _356 = (_344.xy * clip.w) - (clip.xy * _344.w);\n    float _361 = fast::max(_82.fa_retro.y, 0.001000000047497451305389404296875);\n    _356.x = _356.x * _361;\n    float _369 = length(_356);\n    if (_369 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _383 = ((_356 / float2(_369)) * _314) * 2.0;\n        _383.x = _383.x / _361;\n        float _391 = clip.w;\n        float4 _393 = clip;\n        float2 _395 = _393.xy + (_383 * _391);\n        clip.x = _395.x;\n        clip.y = _395.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _82)\n{\n    bool _90 = _82.fa_retro.x > 0.0;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        float2 _111 = float2(_82.fa_retro.x * _82.fa_retro.y, _82.fa_retro.x) * 0.5;\n        float4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        float2 _127 = (floor(((_112.xy / float2(_115)) * _111) + float2(0.5)) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _82)\n{\n    float2 _139;\n    if (_82.fa_retro.z > 0.5)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _82, constant fa_material_vs& _295, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, constant fa_vel_params& _460, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _464;\n    if (has_prev)\n    {\n        _464 = _460.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _464 = has_prev;\n    }\n    fa_vtime = fa_time_now(_82);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _479 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _82);\n    float3 _743 = _479.world_pos;\n    float4 _489 = float4(_743, 1.0);\n    fa_world_pos = _743;\n    fa_world_normal = _479.world_normal;\n    fa_world_tangent = _479.world_tangent;\n    fa_vertex_color = _479.color;\n    float4 clip = _82.fa_view_proj * _489;\n    float3 seen = _743;\n    if (_82.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _479;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _524 = fa_outline_hull(param_6, param_7, param_8, _82, _295, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _524;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _529 = fa_retro_snap(param_9, _82);\n    clip = _529;\n    float2 param_10 = _479.uv;\n    float4 param_11 = _529;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _82);\n    fa_pre_depth = -(_82.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_82.fa_light_vp[0].x, _82.fa_light_vp[1].x, _82.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_82.fa_light_vp[0].y, _82.fa_light_vp[1].y, _82.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_82.fa_light_vp[0].z, _82.fa_light_vp[1].z, _82.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_464)\n    {\n        float4 _593 = float4(position, 1.0);\n        fa_vel_cur = float3((_460.fa_vel_vp * _489).xyw);\n        fa_vel_prev = float3((_460.fa_vel_prev_vp * float4((_743 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _593).xyz) - (model * _593).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _82 [[buffer(0)]], constant fa_vel_params& _460 [[buffer(2)]], constant fa_material_vs& _295 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], sampler fa_vs_outlineMask_smp [[sampler(6)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _82, _295, fa_vs_outlineMask, fa_vs_outlineMask_smp, _460, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _199, thread float4& gl_FragCoord)\n{\n    float2 _205;\n    if (_199.fa_retro_b.z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _199, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param = _199.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _955 = base_t;\n    _955.x = _258.x;\n    _955.y = _258.y;\n    _955.z = _258.z;\n    base_t = _955;\n    float4 _274 = (_955 * _199.fa_base_color) * i.vertex_color;\n    float3 _898 = i.world_normal;\n    float2 _921 = float2(0.0);\n    if (_199.fa_maps.z > 0.5)\n    {\n        float param_4 = _199.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0) - float3(1.0);\n        bool _321 = _199.fa_layers_f.w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _921 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199.fa_maps.x;\n            float3 _963 = _337;\n            _963.x = _339.x;\n            _963.y = _339.y;\n            m = _963;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _963;\n            _898 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_10 = _199.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _966 = mrt;\n    _966.x = _370.x;\n    _966.y = _370.y;\n    _966.z = _370.z;\n    mrt = _966;\n    float4 _402 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_14 = _199.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _903 = _199.fa_layers_a.x;\n    float _904 = _199.fa_layers_a.y;\n    float _907 = _199.fa_layers_a.z;\n    float _906 = _199.fa_layers_b.w;\n    float _909 = _199.fa_layers_c.x;\n    if (_199.fa_layers_c.z > 0.5)\n    {\n        if (mod(_199.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _903 *= _414.y;\n            _904 *= _414.z;\n            _906 *= _402.w;\n        }\n        if (_199.fa_layers_c.z > 1.5)\n        {\n            _907 *= mrt.x;\n            _909 *= mrt.w;\n        }\n    }\n    return Surface{ _274.xyz, _274.w, _898, fast::clamp(_199.fa_pbr.x * _370.z, 0.0, 1.0), fast::clamp(_199.fa_pbr.y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_199.fa_maps.y * (_414.x - 1.0)), _199.fa_emissive.xyz + (_199.fa_model_emissive.xyz * _446), _903, _904, _199.fa_layers_b.xyz, _906, _907, _199.fa_layers_a.w, _909, _199.fa_layers_c.y, _199.fa_layers_d.xyz, _199.fa_tr_a.x, _199.fa_tr_a.y, _199.fa_tr_b.xyz, _199.fa_tr_a.z, _199.fa_layers_e.x, _199.fa_layers_e.y, _199.fa_layers_e.z, _199.fa_layers_f.xyz, _199.fa_layers_e.w, _921 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _199 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _769 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _769 = -_769;\n    }\n    float2 param = in.fa_uv;\n    float2 _616 = fa_retro_uv(param, _199, gl_FragCoord);\n    float3 _626 = fast::normalize(_199.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _769, in.fa_world_tangent, _616, in.fa_vertex_color, _626, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _769, in.fa_world_tangent, _616, in.fa_vertex_color, _626, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _199, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _641 = fast::normalize(param_3.normal);\n    float3 _656 = fast::normalize(float3(dot(in.fa_pre_r0, _641), dot(in.fa_pre_r1, _641), dot(in.fa_pre_r2, _641)));\n    float _668 = _656.z;\n    float2 e = _656.xy / float2((abs(_656.x) + abs(_656.y)) + abs(_668));\n    if (_668 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _711 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _718;\n    if (_711)\n    {\n        _718 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_82",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_295",
            "msl_buffer_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_460",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _473)\n{\n    int _476 = int(_473.fa_skin_info.y);\n    return (_476 == (-2)) ? fa_anim_header : _476;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _473, thread uint& gl_VertexIndex)\n{\n    int _486 = fa_morph_header(fa_anim_header, _473);\n    if (_486 < 0)\n    {\n        return;\n    }\n    int param = _486;\n    float4 _495 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _501 = min(int(_495.x), 64);\n    int _505 = int(_495.y);\n    int _510 = max(int(_495.z), 1);\n    int _514 = int(_495.w);\n    int _517 = _514 & 1;\n    int _518 = 1 + _517;\n    int _522 = _518 + ((_514 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _505)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _562;\n    for (int i = 0; i < _501; i++)\n    {\n        int param_1 = (_486 + 1) + (i >> 1);\n        float4 _557 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _562 = _557.xy;\n        }\n        else\n        {\n            _562 = _557.zw;\n        }\n        int _580 = ((int(_562.x) * _505) + int(gl_VertexIndex)) * _522;\n        int param_2 = _580;\n        int param_3 = _510;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _562.y);\n        if (shading)\n        {\n            if (_517 != 0)\n            {\n                int param_4 = _580 + 1;\n                int param_5 = _510;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _562.y);\n            }\n            if ((_514 & 2) != 0)\n            {\n                int param_6 = _580 + _518;\n                int param_7 = _510;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _562.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _639 = tangent;\n    float3 _641 = _639.xyz + dt;\n    tangent.x = _641.x;\n    tangent.y = _641.y;\n    tangent.z = _641.z;\n    bool _655;\n    if (shading)\n    {\n        _655 = int(_473.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _655 = shading;\n    }\n    if (_655)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_514 & 2) != 0)\n        {\n            float4 _671 = tangent;\n            float4 _673 = tangent;\n            float4 _678 = tangent;\n            float3 _680 = _678.xyz * rsqrt(fast::max(dot(_671.xyz, _673.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _680.x;\n            tangent.y = _680.y;\n            tangent.z = _680.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _473, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _473, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _119, constant fa_material_vs& _330, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _349 = fast::max(_330.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _353 = length(v.world_normal);\n    if ((_349 <= 0.0) || (_353 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _379 = _119.fa_view_proj * float4(v.world_normal / float3(_353), 0.0);\n    float2 _391 = (_379.xy * clip.w) - (clip.xy * _379.w);\n    float _396 = fast::max(_119.fa_retro.y, 0.001000000047497451305389404296875);\n    _391.x = _391.x * _396;\n    float _404 = length(_391);\n    if (_404 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _418 = ((_391 / float2(_404)) * _349) * 2.0;\n        _418.x = _418.x / _396;\n        float _426 = clip.w;\n        float4 _428 = clip;\n        float2 _430 = _428.xy + (_418 * _426);\n        clip.x = _430.x;\n        clip.y = _430.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _126 = _119.fa_retro.x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _147 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        float2 _163 = (floor(((_148.xy / float2(_151)) * _147) + float2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _175;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _707 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _712 = min(int(_707.x), 64);\n    int _716 = int(_707.y);\n    int _721 = max(int(_707.z), 1);\n    int _725 = int(_707.w);\n    int _733 = (1 + (_725 & 1)) + ((_725 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _716)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _764;\n    for (int i = 0; i < _712; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _759 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _764 = _759.xy;\n        }\n        else\n        {\n            _764 = _759.zw;\n        }\n        int param_2 = ((int(_764.x) * _716) + int(gl_VertexIndex)) * _733;\n        int param_3 = _721;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _764.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _473, thread uint& gl_VertexIndex)\n{\n    int _800 = int(_473.fa_skin_info.z);\n    int hp = _800;\n    if (_800 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _473);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _473, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _473, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _119, constant fa_material_vs& _330, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _473, thread uint& gl_VertexIndex, constant fa_vel_params& _909, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _913;\n    if (has_prev)\n    {\n        _913 = _909.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _913 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _928 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1214 = _928.world_pos;\n    float4 _938 = float4(_1214, 1.0);\n    fa_world_pos = _1214;\n    fa_world_normal = _928.world_normal;\n    fa_world_tangent = _928.world_tangent;\n    fa_vertex_color = _928.color;\n    float4 clip = _119.fa_view_proj * _938;\n    float3 seen = _1214;\n    if (_119.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _928;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _973 = fa_outline_hull(param_6, param_7, param_8, _119, _330, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _973;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _978 = fa_retro_snap(param_9, _119);\n    clip = _978;\n    float2 param_10 = _928.uv;\n    float4 param_11 = _978;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _119);\n    fa_pre_depth = -(_119.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_913)\n    {\n        float4 _1041 = float4(position, 1.0);\n        fa_vel_cur = float3((_909.fa_vel_vp * _938).xyw);\n        fa_vel_prev = float3((_909.fa_vel_prev_vp * float4((_1214 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _473, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _1041).xyz) - (model * _1041).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _909 [[buffer(2)]], constant fa_skin& _473 [[buffer(3)]], constant fa_material_vs& _330 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _473, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _119, _330, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_tex, fa_pal_smp, fa_morph_tex, _473, gl_VertexIndex, _909, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_119",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_330",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_473",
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _453 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _453) & 65535u);\n    return float((weights[i >> 1] >> _453) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _487)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_487.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _499 = int(_487.fa_skin_layout.x);\n    if (_499 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _516 = as_type<float>(weights[i]);\n            int _529 = base + ((int(joints[i]) + ((_516 < 0.0) ? 256 : 0)) * 3);\n            float _532 = abs(_516);\n            int param = _529;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _532);\n            int param_1 = _529 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _532);\n            int param_2 = _529 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _532);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _499)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _583 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_583 == 0.0)\n            {\n                break;\n            }\n            int _594 = base + (param_6 * 3);\n            total += _583;\n            int param_7 = _594;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _583);\n            int param_8 = _594 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _583);\n            int param_9 = _594 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _583);\n        }\n        if ((_499 < 8) && (total > 0.0))\n        {\n            float4 _632 = float4(total);\n            r0 /= _632;\n            r1 /= _632;\n            r2 /= _632;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _112)\n{\n    return _112.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _112)\n{\n    float3 _245 = cross(model[1].xyz, model[2].xyz);\n    float _249 = (dot(model[0].xyz, _245) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_245 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _249, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _249), texcoord0 * _112.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _112, constant fa_material_vs& _322, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _341 = fast::max(_322.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _345 = length(v.world_normal);\n    if ((_341 <= 0.0) || (_345 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _371 = _112.fa_view_proj * float4(v.world_normal / float3(_345), 0.0);\n    float2 _383 = (_371.xy * clip.w) - (clip.xy * _371.w);\n    float _388 = fast::max(_112.fa_retro.y, 0.001000000047497451305389404296875);\n    _383.x = _383.x * _388;\n    float _396 = length(_383);\n    if (_396 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _410 = ((_383 / float2(_396)) * _341) * 2.0;\n        _410.x = _410.x / _388;\n        float _418 = clip.w;\n        float4 _420 = clip;\n        float2 _422 = _420.xy + (_410 * _418);\n        clip.x = _422.x;\n        clip.y = _422.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _112)\n{\n    bool _118 = _112.fa_retro.x > 0.0;\n    bool _125;\n    if (_118)\n    {\n        _125 = p.w > 0.0;\n    }\n    else\n    {\n        _125 = _118;\n    }\n    if (_125)\n    {\n        float2 _139 = float2(_112.fa_retro.x * _112.fa_retro.y, _112.fa_retro.x) * 0.5;\n        float4 _140 = p;\n        float _143 = p.w;\n        float _154 = p.w;\n        float2 _155 = (floor(((_140.xy / float2(_143)) * _139) + float2(0.5)) / _139) * _154;\n        p.x = _155.x;\n        p.y = _155.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _112)\n{\n    float2 _167;\n    if (_112.fa_retro.z > 0.5)\n    {\n        _167 = uv * p.w;\n    }\n    else\n    {\n        _167 = uv;\n    }\n    return _167;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _487, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_487.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _717 = int(_487.fa_skin_layout.x);\n    if (_717 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _734 = as_type<float>(weights[i]);\n            int _746 = base + ((int(joints[i]) + ((_734 < 0.0) ? 256 : 0)) * 3);\n            float _749 = abs(_734);\n            int param = _746;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _749);\n            int param_1 = _746 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _749);\n            int param_2 = _746 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _749);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _717)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _800 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_800 == 0.0)\n            {\n                break;\n            }\n            int _811 = base + (param_6 * 3);\n            total += _800;\n            int param_7 = _811;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _800);\n            int param_8 = _811 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _800);\n            int param_9 = _811 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _800);\n        }\n        if ((_717 < 8) && (total > 0.0))\n        {\n            float4 _849 = float4(total);\n            r0 /= _849;\n            r1 /= _849;\n            r2 /= _849;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _487, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1171 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _487, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1171;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _112, constant fa_material_vs& _322, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, sampler fa_pal_smp, constant fa_skin& _487, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _967, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _971;\n    if (has_prev)\n    {\n        _971 = _967.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _971 = has_prev;\n    }\n    fa_vtime = fa_time_now(_112);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _986 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _112);\n    float3 _1276 = _986.world_pos;\n    float4 _996 = float4(_1276, 1.0);\n    fa_world_pos = _1276;\n    fa_world_normal = _986.world_normal;\n    fa_world_tangent = _986.world_tangent;\n    fa_vertex_color = _986.color;\n    float4 clip = _112.fa_view_proj * _996;\n    float3 seen = _1276;\n    if (_112.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _986;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1031 = fa_outline_hull(param_6, param_7, param_8, _112, _322, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _1031;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1036 = fa_retro_snap(param_9, _112);\n    clip = _1036;\n    float2 param_10 = _986.uv;\n    float4 param_11 = _1036;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _112);\n    fa_pre_depth = -(_112.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_112.fa_light_vp[0].x, _112.fa_light_vp[1].x, _112.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_112.fa_light_vp[0].y, _112.fa_light_vp[1].y, _112.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_112.fa_light_vp[0].z, _112.fa_light_vp[1].z, _112.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_971)\n    {\n        float4 _1100 = float4(position, 1.0);\n        fa_vel_cur = float3((_967.fa_vel_vp * _996).xyw);\n        fa_vel_prev = float3((_967.fa_vel_prev_vp * float4((_1276 + (fa_prev_model(fa_pal_smp, _487, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1100).xyz) - (model * _1100).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _112 [[buffer(0)]], constant fa_vel_params& _967 [[buffer(2)]], constant fa_skin& _487 [[buffer(3)]], constant fa_material_vs& _322 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1231 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _487);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1231;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _112, _322, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_smp, _487, fa_prev_pal_tex, _967, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_112",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_322",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_487",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_967",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
              "msl_texture_n": 1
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
              "msl_texture_n": 2
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_material_vs\n{\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _518)\n{\n    int _959 = int(_518.fa_skin_info.y);\n    return (_959 == (-2)) ? fa_anim_header : _959;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _518, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _969 = fa_morph_header(fa_anim_header, _518);\n    if (_969 < 0)\n    {\n        return;\n    }\n    int param = _969;\n    float4 _978 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _984 = min(int(_978.x), 64);\n    int _988 = int(_978.y);\n    int _993 = max(int(_978.z), 1);\n    int _997 = int(_978.w);\n    int _1000 = _997 & 1;\n    int _1001 = 1 + _1000;\n    int _1005 = _1001 + ((_997 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _988)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _1045;\n    for (int i = 0; i < _984; i++)\n    {\n        int param_1 = (_969 + 1) + (i >> 1);\n        float4 _1040 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1045 = _1040.xy;\n        }\n        else\n        {\n            _1045 = _1040.zw;\n        }\n        int _1063 = ((int(_1045.x) * _988) + int(gl_VertexIndex)) * _1005;\n        int param_2 = _1063;\n        int param_3 = _993;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1045.y);\n        if (shading)\n        {\n            if (_1000 != 0)\n            {\n                int param_4 = _1063 + 1;\n                int param_5 = _993;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _1045.y);\n            }\n            if ((_997 & 2) != 0)\n            {\n                int param_6 = _1063 + _1001;\n                int param_7 = _993;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _1045.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1122 = tangent;\n    float3 _1124 = _1122.xyz + dt;\n    tangent.x = _1124.x;\n    tangent.y = _1124.y;\n    tangent.z = _1124.z;\n    bool _1138;\n    if (shading)\n    {\n        _1138 = int(_518.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1138 = shading;\n    }\n    if (_1138)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_997 & 2) != 0)\n        {\n            float4 _1154 = tangent;\n            float4 _1156 = tangent;\n            float4 _1161 = tangent;\n            float3 _1163 = _1161.xyz * rsqrt(fast::max(dot(_1154.xyz, _1156.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1163.x;\n            tangent.y = _1163.y;\n            tangent.z = _1163.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _518, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _518, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _484 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _484) & 65535u);\n    return float((weights[i >> 1] >> _484) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _518)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_518.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _530 = int(_518.fa_skin_layout.x);\n    if (_530 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _547 = as_type<float>(weights[i]);\n            int _560 = base + ((int(joints[i]) + ((_547 < 0.0) ? 256 : 0)) * 3);\n            float _563 = abs(_547);\n            int param = _560;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _563);\n            int param_1 = _560 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _563);\n            int param_2 = _560 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _563);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _530)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _614 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_614 == 0.0)\n            {\n                break;\n            }\n            int _625 = base + (param_6 * 3);\n            total += _614;\n            int param_7 = _625;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _614);\n            int param_8 = _625 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _614);\n            int param_9 = _625 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _614);\n        }\n        if ((_530 < 8) && (total > 0.0))\n        {\n            float4 _663 = float4(total);\n            r0 /= _663;\n            r1 /= _663;\n            r2 /= _663;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _143)\n{\n    return _143.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _143)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _143.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread float4& clip, thread const float3& world, constant fa_mesh_vs_params& _143, constant fa_material_vs& _353, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp)\n{\n    float _372 = fast::max(_353.outlineWidth, 0.0) * fa_vs_outlineMask.sample(fa_vs_outlineMask_smp, v.uv, level(0.0)).y;\n    float _376 = length(v.world_normal);\n    if ((_372 <= 0.0) || (_376 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    float4 _402 = _143.fa_view_proj * float4(v.world_normal / float3(_376), 0.0);\n    float2 _414 = (_402.xy * clip.w) - (clip.xy * _402.w);\n    float _419 = fast::max(_143.fa_retro.y, 0.001000000047497451305389404296875);\n    _414.x = _414.x * _419;\n    float _427 = length(_414);\n    if (_427 > 9.9999999392252902907785028219223e-09)\n    {\n        float2 _441 = ((_414 / float2(_427)) * _372) * 2.0;\n        _441.x = _441.x / _419;\n        float _449 = clip.w;\n        float4 _451 = clip;\n        float2 _453 = _451.xy + (_441 * _449);\n        clip.x = _453.x;\n        clip.y = _453.y;\n    }\n    return clip;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _143)\n{\n    bool _149 = _143.fa_retro.x > 0.0;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _170 = float2(_143.fa_retro.x * _143.fa_retro.y, _143.fa_retro.x) * 0.5;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / float2(_174)) * _170) + float2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _143)\n{\n    float2 _198;\n    if (_143.fa_retro.z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _518, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_518.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _748 = int(_518.fa_skin_layout.x);\n    if (_748 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _765 = as_type<float>(weights[i]);\n            int _777 = base + ((int(joints[i]) + ((_765 < 0.0) ? 256 : 0)) * 3);\n            float _780 = abs(_765);\n            int param = _777;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _780);\n            int param_1 = _777 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _780);\n            int param_2 = _777 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _780);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _748)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _831 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_831 == 0.0)\n            {\n                break;\n            }\n            int _842 = base + (param_6 * 3);\n            total += _831;\n            int param_7 = _842;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _831);\n            int param_8 = _842 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _831);\n            int param_9 = _842 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _831);\n        }\n        if ((_748 < 8) && (total > 0.0))\n        {\n            float4 _880 = float4(total);\n            r0 /= _880;\n            r1 /= _880;\n            r2 /= _880;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1190 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1195 = min(int(_1190.x), 64);\n    int _1199 = int(_1190.y);\n    int _1204 = max(int(_1190.z), 1);\n    int _1208 = int(_1190.w);\n    int _1216 = (1 + (_1208 & 1)) + ((_1208 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1199)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1247;\n    for (int i = 0; i < _1195; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1242 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1247 = _1242.xy;\n        }\n        else\n        {\n            _1247 = _1242.zw;\n        }\n        int param_2 = ((int(_1247.x) * _1199) + int(gl_VertexIndex)) * _1216;\n        int param_3 = _1204;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1247.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _518, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1283 = int(_518.fa_skin_info.z);\n    int hp = _1283;\n    if (_1283 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _518);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _518, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1590 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _518, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1590) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _518, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _143, constant fa_material_vs& _353, texture2d<float> fa_vs_outlineMask, sampler fa_vs_outlineMask_smp, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _518, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1387, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1391;\n    if (has_prev)\n    {\n        _1391 = _1387.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1391 = has_prev;\n    }\n    fa_vtime = fa_time_now(_143);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1406 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _143);\n    float3 _1713 = _1406.world_pos;\n    float4 _1416 = float4(_1713, 1.0);\n    fa_world_pos = _1713;\n    fa_world_normal = _1406.world_normal;\n    fa_world_tangent = _1406.world_tangent;\n    fa_vertex_color = _1406.color;\n    float4 clip = _143.fa_view_proj * _1416;\n    float3 seen = _1713;\n    if (_143.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _1406;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1451 = fa_outline_hull(param_6, param_7, param_8, _143, _353, fa_vs_outlineMask, fa_vs_outlineMask_smp);\n        seen = param_8;\n        clip = _1451;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1456 = fa_retro_snap(param_9, _143);\n    clip = _1456;\n    float2 param_10 = _1406.uv;\n    float4 param_11 = _1456;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _143);\n    fa_pre_depth = -(_143.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_143.fa_light_vp[0].x, _143.fa_light_vp[1].x, _143.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143.fa_light_vp[0].y, _143.fa_light_vp[1].y, _143.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143.fa_light_vp[0].z, _143.fa_light_vp[1].z, _143.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1391)\n    {\n        float4 _1519 = float4(position, 1.0);\n        fa_vel_cur = float3((_1387.fa_vel_vp * _1416).xyw);\n        fa_vel_prev = float3((_1387.fa_vel_prev_vp * float4((_1713 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _518, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1519).xyz) - (model * _1519).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _143 [[buffer(0)]], constant fa_vel_params& _1387 [[buffer(2)]], constant fa_skin& _518 [[buffer(3)]], constant fa_material_vs& _353 [[buffer(4)]], texture2d<float> fa_vs_outlineMask [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], texture2d<float> fa_morph_tex [[texture(3)]], sampler fa_vs_outlineMask_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _518, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1672 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _518);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1672;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _143, _353, fa_vs_outlineMask, fa_vs_outlineMask_smp, fa_pal_tex, fa_pal_smp, _518, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1387, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_143",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_353",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_518",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1387",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
              "msl_texture_n": 1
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
              "msl_texture_n": 2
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
              "msl_texture_n": 3
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 11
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6
          },
          {
            "slot": 3,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11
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
          }
        ]
      },
      "fsFrom": "prepass"
    }
  },
  "outline": true
}
