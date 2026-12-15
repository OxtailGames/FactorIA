{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "14911ea5853d7589e5a4aa9c397a8a56377cc5d02d84e86220e3280e5445d13c",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "vertexAttributes": [
    "color1",
    "uv1"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _207 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _207, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _207), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _71 = _62.fa_retro.x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        float2 _92 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        float2 _108 = (floor(((_93.xy / float2(_96)) * _92) + float2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _120;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _290 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float2 _450 = _290.uv;\n    VertexData param_6 = _290;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _450 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _62.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _323 = fa_retro_snap(param_7, _62);\n    float2 param_8 = _450;\n    float4 param_9 = _323;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _62);\n    gl_Position = _323;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3((in.fa_attr_uv1 * _62.fa_lm_so.xy) + _62.fa_lm_so.zw, float(_62.fa_lm_so.x > 0.0));\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _4972 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _700, thread float4& gl_FragCoord)\n{\n    float2 _8116;\n    if (_700.fa_retro_b.z > 0.5)\n    {\n        _8116 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8116 = uv;\n    }\n    return _8116;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1638 = _700.fa_cl_info.x < 0.0;\n    bool _1645;\n    if (!_1638)\n    {\n        _1645 = _700.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1645 = _1638;\n    }\n    bool _1653;\n    if (!_1645)\n    {\n        _1653 = _700.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1653 = _1645;\n    }\n    bool _1660;\n    if (!_1653)\n    {\n        _1660 = _700.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1660 = _1653;\n    }\n    bool _1667;\n    if (!_1660)\n    {\n        _1667 = _700.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1667 = _1660;\n    }\n    if (_1667)\n    {\n        return float4(0.0);\n    }\n    float4 _1677 = float4(world_pos, 1.0);\n    float _1683 = dot(_700.fa_cl_vpw, _1677);\n    if (!(_1683 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1705 = float2(dot(_700.fa_cl_vpx, _1677), dot(_700.fa_cl_vpy, _1677)) / float2(_1683);\n    int _1709 = int(_700.fa_cl_grid.x);\n    int _1713 = int(_700.fa_cl_grid.y);\n    int param = (int(_700.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_700.fa_cl_fwd.xyz, world_pos) + _700.fa_cl_fwd.w, _700.fa_cl_grid.w) / _700.fa_cl_grid.w) * _700.fa_cl_grid.z)), 0, int(_700.fa_cl_info.y) - 1) * _1713) + clamp(int(floor(((_1705.y * 0.5) + 0.5) * _700.fa_cl_grid.y)), 0, _1713 - 1)) * _1709)) + clamp(int(floor(((_1705.x * 0.5) + 0.5) * _700.fa_cl_grid.x)), 0, _1709 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1789 = fa_cluster_texel(param, _700, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1789.x), int(_1789.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6901 = dot(_700.fa_ct_fwd.xyz, world_pos) + _700.fa_ct_fwd.w;\n    float _6904 = fwidth(_6901);\n    bool _6907 = _700.fa_ct_b.y > 0.5;\n    bool _6914;\n    if (!_6907)\n    {\n        _6914 = _700.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6914 = _6907;\n    }\n    if (_6914)\n    {\n        fa_rt_slope = fast::min(1.5 * _6904, 0.100000001490116119384765625 * _6901);\n    }\n    fa_cl_ndir = int(_700.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6930 = fa_cluster_lookup(param, _700, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6930.x;\n    fa_cl_local = _6930.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8100 = fa_linear_to_srgb(param);\n        c = _8100;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8108 = fa_srgb_to_linear(param_1);\n            c = _8108;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _583;\n    if (bool(i.front_facing))\n    {\n        _583 = i.world_normal;\n    }\n    else\n    {\n        _583 = -i.world_normal;\n    }\n    float3 _607 = fast::normalize(i.world_tangent.xyz - (_583 * dot(_583, i.world_tangent.xyz)));\n    float3 _634 = fast::normalize(((_607 * m.x) + ((cross(_583, _607) * i.world_tangent.w) * m.y)) + (_583 * m.z));\n    float3 _637;\n    if (bool(i.front_facing))\n    {\n        _637 = _634;\n    }\n    else\n    {\n        _637 = -_634;\n    }\n    return _637;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _700, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_700.fa_env_horizon.w));\n    float param = _700.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8248 = fa_tex_fix(param_2, param_3);\n    float4 _11456 = base_t;\n    _11456.x = _8248.x;\n    _11456.y = _8248.y;\n    _11456.z = _8248.z;\n    base_t = _11456;\n    float4 _8262 = (_11456 * _700.fa_base_color) * i.vertex_color;\n    float3 _11183 = i.world_normal;\n    float2 _11206 = float2(0.0);\n    if (_700.fa_maps.z > 0.5)\n    {\n        float param_4 = _700.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_700.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8297 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8297 * 2.0) - float3(1.0);\n        bool _8304 = _700.fa_layers_f.w > 0.5;\n        bool _8311;\n        if (_8304)\n        {\n            _8311 = _700.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8311 = _8304;\n        }\n        if (_8311)\n        {\n            _11206 = m.xy;\n        }\n        else\n        {\n            float3 _8320 = m;\n            float2 _8322 = _8320.xy * _700.fa_maps.x;\n            float3 _11464 = _8320;\n            _11464.x = _8322.x;\n            _11464.y = _8322.y;\n            m = _11464;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11464;\n            _11183 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_700.fa_env_horizon.w));\n    float param_10 = _700.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8352 = fa_tex_fix(param_12, param_13);\n    float4 _11467 = mrt;\n    _11467.x = _8352.x;\n    _11467.y = _8352.y;\n    _11467.z = _8352.z;\n    mrt = _11467;\n    float4 _8382 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_700.fa_env_horizon.w));\n    float param_14 = _700.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8382.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8393 = fa_tex_fix(param_16, param_17);\n    float param_18 = _700.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_700.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8425 = fa_tex_fix(param_20, param_21);\n    float _11188 = _700.fa_layers_a.x;\n    float _11189 = _700.fa_layers_a.y;\n    float _11192 = _700.fa_layers_a.z;\n    float _11191 = _700.fa_layers_b.w;\n    float _11194 = _700.fa_layers_c.x;\n    if (_700.fa_layers_c.z > 0.5)\n    {\n        if (mod(_700.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11188 *= _8393.y;\n            _11189 *= _8393.z;\n            _11191 *= _8382.w;\n        }\n        if (_700.fa_layers_c.z > 1.5)\n        {\n            _11192 *= mrt.x;\n            _11194 *= mrt.w;\n        }\n    }\n    return Surface{ _8262.xyz, _8262.w, _11183, fast::clamp(_700.fa_pbr.x * _8352.z, 0.0, 1.0), fast::clamp(_700.fa_pbr.y * _8352.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_700.fa_maps.y * (_8393.x - 1.0)), _700.fa_emissive.xyz + (_700.fa_model_emissive.xyz * _8425), _11188, _11189, _700.fa_layers_b.xyz, _11191, _11192, _700.fa_layers_a.w, _11194, _700.fa_layers_c.y, _700.fa_layers_d.xyz, _700.fa_tr_a.x, _700.fa_tr_a.y, _700.fa_tr_b.xyz, _700.fa_tr_a.z, _700.fa_layers_e.x, _700.fa_layers_e.y, _700.fa_layers_e.z, _700.fa_layers_f.xyz, _700.fa_layers_e.w, _11206 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1869 = rect.zw - rect.xy;\n    float2 _1873 = _1869 * atlas;\n    float2 _1877 = ddx * _1873;\n    float2 _1881 = ddy * _1873;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1869)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1877, _1877), dot(_1881, _1881)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1914 = _700.fa_counts.y < 0.5;\n    bool _1921;\n    if (!_1914)\n    {\n        _1921 = _700.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1921 = _1914;\n    }\n    if (_1921)\n    {\n        return;\n    }\n    float3 _1927 = dfdx(world_pos);\n    float3 _1930 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1934 = fa_cluster_texel(param, _700, fa_light_tex, fa_shadow_smp);\n    int _1938 = int(_1934.w);\n    if (_1938 < 1)\n    {\n        return;\n    }\n    int _1948 = int(_700.fa_counts.y + 0.5);\n    int param_1 = _1948;\n    float4 _1952 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1955 = _1952.yz;\n    int _1959 = int(_1952.w);\n    int param_2 = _1948 + 1;\n    float4 _1964 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1965 = _1964.x;\n    int _1971 = int(_700.fa_counts.w + 0.5) - 1;\n    int _1975 = int(_1934.z);\n    float3 _2240;\n    for (int k = 0; k < _1938; k++)\n    {\n        int _1988 = _1975 + k;\n        int param_3 = _1959 + (_1988 >> 2);\n        int _2005 = (_1948 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1988 & 3]) * 7);\n        int param_4 = _2005 + 6;\n        float4 _2010 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2010.w + 0.5) >> _1971) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2005;\n        float4 _2025 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2005 + 1;\n        float4 _2030 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2005 + 2;\n        float4 _2035 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2038 = _2025.xyz;\n        float _2043 = dot(_2038, world_pos) + _2025.w;\n        float3 _2045 = _2030.xyz;\n        float _2050 = dot(_2045, world_pos) + _2030.w;\n        float3 _2052 = _2035.xyz;\n        float _2057 = dot(_2052, world_pos) + _2035.w;\n        bool _2062 = abs(_2043) > 0.5;\n        bool _2070;\n        if (!_2062)\n        {\n            _2070 = abs(_2050) > 0.5;\n        }\n        else\n        {\n            _2070 = _2062;\n        }\n        bool _2078;\n        if (!_2070)\n        {\n            _2078 = abs(_2057) > 0.5;\n        }\n        else\n        {\n            _2078 = _2070;\n        }\n        if (_2078)\n        {\n            continue;\n        }\n        float _2093 = fast::clamp(dot(geo_normal, fast::normalize(_2052)) * _2010.z, 0.0, 1.0);\n        if (_2093 <= 0.0)\n        {\n            continue;\n        }\n        float _2113 = (fast::clamp((0.5 - abs(_2057)) * 10.0, 0.0, 1.0) * _2093) * _2010.x;\n        float2 _2121 = float2(_2043 + 0.5, 0.5 - _2050);\n        float2 _2131 = float2(dot(_2038, _1927), dot(_2045, _1927));\n        float2 _2141 = float2(dot(_2038, _1930), dot(_2045, _1930));\n        int param_8 = _2005 + 5;\n        float4 _2146 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2005 + 3;\n        float4 _2151 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2005 + 4;\n        float4 _2156 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2146.xyz;\n        bool _2166 = _2151.z > _2151.x;\n        if (_2166)\n        {\n            float4 param_11 = _2151;\n            float2 param_12 = _2121;\n            float2 param_13 = _1955;\n            float2 param_14 = _2131;\n            float2 param_15 = _2141;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1965 > 0.5) && (_1965 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2192 = fa_dc_to_linear(param_16);\n                float4 _11283 = tx;\n                _11283.x = _2192.x;\n                _11283.y = _2192.y;\n                _11283.z = _2192.z;\n                tx = _11283;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2113 * tex_a) * _2146.w, 0.0, 1.0)));\n        if (_2156.z > _2156.x)\n        {\n            float4 param_17 = _2156;\n            float2 param_18 = _2121;\n            float2 param_19 = _1955;\n            float2 param_20 = _2131;\n            float2 param_21 = _2141;\n            float4 _2236 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1965 > 1.5)\n            {\n                float3 param_22 = _2236.xyz;\n                float3 _2246 = fa_dc_to_srgb(param_22);\n                _2240 = _2246;\n            }\n            else\n            {\n                _2240 = _2236.xyz;\n            }\n            float3 _2255 = (_2240 * 2.0) - float3(1.0);\n            float2 _2260 = _2255.xy * _2010.y;\n            float3 _2282 = (fast::normalize(_2038) * _2260.x) + (fast::normalize(_2045) * _2260.y);\n            float3 _2285 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2285, fast::normalize((_2285 * fast::max(_2255.z, 0.0500000007450580596923828125)) + (_2282 - (_2285 * dot(_2285, _2282)))), float3(fast::clamp(_2113 * (_2166 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8703 = ix < org.x;\n    bool _8712;\n    if (!_8703)\n    {\n        _8712 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8712 = _8703;\n    }\n    bool _8720;\n    if (!_8712)\n    {\n        _8720 = iz < org.y;\n    }\n    else\n    {\n        _8720 = _8712;\n    }\n    bool _8729;\n    if (!_8720)\n    {\n        _8729 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8729 = _8720;\n    }\n    if (_8729)\n    {\n        return 0.0;\n    }\n    int _8739 = ((ix & 31) * 32) + (iz & 31);\n    int _8744 = base + (_8739 >> 2);\n    float4 _8755 = fa_light_tex.read(uint2(int2(_8744 & 1023, _8744 >> 10)), 0);\n    int _8758 = _8739 & 3;\n    float _8762;\n    if (_8758 == 0)\n    {\n        _8762 = _8755.x;\n    }\n    else\n    {\n        float _8770;\n        if (_8758 == 1)\n        {\n            _8770 = _8755.y;\n        }\n        else\n        {\n            float _8778;\n            if (_8758 == 2)\n            {\n                _8778 = _8755.z;\n            }\n            else\n            {\n                _8778 = _8755.w;\n            }\n            _8770 = _8778;\n        }\n        _8762 = _8770;\n    }\n    return float(y < (_8762 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_700.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8808 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8813 = _8808.xz - float2(0.5);\n    float2 _8816 = floor(_8813);\n    float2 _8820 = _8813 - _8816;\n    int _8824 = int(_8816.x);\n    int _8828 = int(_8816.y);\n    int _8832 = int(_700.fa_weather3.x);\n    int2 _8840 = int2(int(_700.fa_weather3.y), int(_700.fa_weather3.z));\n    int param = _8824;\n    int param_1 = _8828;\n    float _8848 = _8808.y;\n    float param_2 = _8848;\n    int param_3 = _8832;\n    int2 param_4 = _8840;\n    int _8856 = _8824 + 1;\n    int param_5 = _8856;\n    int param_6 = _8828;\n    float param_7 = _8848;\n    int param_8 = _8832;\n    int2 param_9 = _8840;\n    int _8870 = _8828 + 1;\n    int param_10 = _8824;\n    int param_11 = _8870;\n    float param_12 = _8848;\n    int param_13 = _8832;\n    int2 param_14 = _8840;\n    int param_15 = _8856;\n    int param_16 = _8870;\n    float param_17 = _8848;\n    int param_18 = _8832;\n    int2 param_19 = _8840;\n    float _8900 = _8820.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _8900), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _8900), _8820.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8541 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8551 = _8541 + float3(dot(_8541, _8541.yzx + float3(33.3300018310546875)));\n    return fract((_8551.x + _8551.y) * _8551.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p)\n{\n    float2 _8565 = floor(p);\n    float2 _8568 = fract(p);\n    float2 _8576 = (_8568 * _8568) * (float2(3.0) - (_8568 * 2.0));\n    float2 param = _8565;\n    float2 param_1 = _8565 + float2(1.0, 0.0);\n    float _8585 = _8576.x;\n    float2 param_2 = _8565 + float2(0.0, 1.0);\n    float2 param_3 = _8565 + float2(1.0);\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8585), mix(fa_hash21(param_2), fa_hash21(param_3), _8585), _8576.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, constant fa_mesh_fs_params& _700)\n{\n    float2 _8605 = xz * 3.0;\n    float2 _8608 = floor(_8605);\n    float2 param = _8608 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8626 = fract(_8605) - float2(0.5);\n    float2 param_1 = _8608 + float2(3.0);\n    float2 param_2 = _8608 + float2(29.0);\n    float2 _8644 = _8626 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8608 + float2(17.0);\n    float _8656 = fract((_700.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8659 = length(_8644);\n    float _8664 = _8659 - (_8656 * 0.3499999940395355224609375);\n    return (_8644 / float2(fast::max(_8659, 9.9999997473787516355514526367188e-05))) * (sin(_8664 * 70.0) * (((1.0 - _8656) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8664)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8626.x), abs(_8626.y)))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _8916 = fast::clamp(_700.fa_weather.x, 0.0, 1.0);\n    float wet = _8916;\n    float _8920 = fast::clamp(_700.fa_weather.y, 0.0, 1.0);\n    float snow = _8920;\n    float _8924 = fast::clamp(_700.fa_weather.w, 0.0, 1.0);\n    float pud = _8924;\n    if (((_8916 <= 0.0) && (_8920 <= 0.0)) && (_8924 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8940 = 1.0 - fa_shelter(param, _700, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _8942 = wet;\n    float _8943 = _8942 * _8940;\n    wet = _8943;\n    float _8945 = snow;\n    float _8946 = _8945 * _8940;\n    snow = _8946;\n    float _8948 = pud;\n    float _8949 = _8948 * _8940;\n    pud = _8949;\n    if (((_8943 <= 0.0) && (_8946 <= 0.0)) && (_8949 <= 0.0))\n    {\n        return;\n    }\n    float3 _8964 = s.normal;\n    float _8968 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8964).y);\n    float _8971 = s.metallic;\n    float _8973 = 1.0 - fast::clamp(_8971, 0.0, 1.0);\n    float _8977 = 1.0 - _8968;\n    float _8978 = wet * _8977;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8978) * _8973));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8978);\n    float _9001 = (0.300000011920928955078125 * _8978) * _8973;\n    if (_9001 > s.clearcoat)\n    {\n        s.clearcoat = _9001;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9014;\n    if (pud > 0.0)\n    {\n        _9014 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9014 = 0.0;\n    }\n    if (_9014 > 0.0)\n    {\n        float2 param_1 = fa_world_pos.xz * 0.4000000059604644775390625;\n        float2 param_2 = (fa_world_pos.xz * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float _9060 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1) * 0.64999997615814208984375) + (fa_vnoise(param_2) * 0.3499999940395355224609375))) * _9014) * _8977;\n        if (_9060 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9060));\n            float _9075 = fast::clamp(_700.fa_weather2.x, 0.0, 1.0);\n            if (_9075 > 0.0)\n            {\n                float2 param_3 = fa_world_pos.xz;\n                float param_4 = _9075;\n                float2 _9085 = fa_ripples(param_3, param_4, _700);\n                n += (float3(_9085.x, 0.0, _9085.y) * _9060);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9060));\n            s.metallic *= (1.0 - _9060);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9060);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9060);\n            s.clearcoat = fast::max(s.clearcoat, _9060);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_700.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8968 * 0.949999988079071044921875));\n    s.metallic *= _8977;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8968);\n    s.clearcoat *= _8977;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4897 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4905 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4908 = int(_4897);\n    int _4911 = int(_4905);\n    float _4921 = _4905 - float(_4911);\n    int _4976 = (_4908 * 9) + _4911;\n    int _4996 = ((_4908 + 1) * 9) + _4911;\n    return mix(mix(_4972[_4976], _4972[_4976 + 1], _4921), mix(_4972[_4996], _4972[_4996 + 1], _4921), _4897 - float(_4908));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11092 = false;\n    float _11093 = 1.0;\n    float _11094 = 1.0;\n    float _11095 = 1.0;\n    float _11096 = 0.0;\n    float _11097 = 0.0;\n    float _11098 = 0.0;\n    float _11099 = 0.0;\n    float _11101 = 1.0;\n    bool _11102 = false;\n    float3 _11103 = float3(0.0);\n    float _11104 = 1.0;\n    float _11105 = 1.0;\n    float _11106 = 1.0;\n    float _11107 = 0.0;\n    float _11108 = 0.0;\n    float3 _11109 = float3(1.0, 0.0, 0.0);\n    float3 _11110 = float3(0.0, 0.0, 1.0);\n    float _11111 = 1.0;\n    float _11112 = 1.0;\n    bool _11113 = false;\n    float _11114 = 0.0;\n    float3 _11115 = float3(1.0, 0.0, 0.0);\n    float _11116 = 0.0;\n    float _11117 = 0.0;\n    float3 _11118 = float3(1.0);\n    float _11119 = 0.0;\n    float _5056 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5060 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5065 = (_5056 != 1.0) || (_5060 != 1.5);\n    bool _5074;\n    if (!_5065)\n    {\n        _5074 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5074 = _5065;\n    }\n    if (_5074)\n    {\n        float _5082 = (_5060 - 1.0) / (_5060 + 1.0);\n        f0 = mix(fast::min(float3(_5082 * _5082) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5056, s.albedo, float3(metallic));\n        _11093 = mix(_5056, 1.0, metallic);\n        _11092 = true;\n    }\n    float _5109 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5109 > 0.0)\n    {\n        float _5117 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11096 = _5109;\n        _11097 = _5117;\n        float _5124 = _5117 * _5117;\n        _11098 = _5124;\n        _11099 = _5124 * _5124;\n        float _5136 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11101 = _5136;\n        _11094 = 1.0 - (_5109 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5136, 0.0, 1.0), 5.0))));\n        _11092 = true;\n    }\n    float3 _5155 = fast::max(s.sheen_color, float3(0.0));\n    float _5164 = fast::max(_5155.x, fast::max(_5155.y, _5155.z));\n    if (_5164 > 0.0)\n    {\n        float _5172 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11102 = true;\n        _11103 = _5155;\n        _11104 = _5172;\n        _11105 = _5172 * _5172;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5172;\n        float _5189 = fa_sheen_albedo(param, param_1);\n        _11107 = _5189;\n        _11106 = 1.0 - fast::min(_5164 * _5189, 1.0);\n        _11092 = true;\n    }\n    _11095 = _11094 * _11106;\n    float _5208 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5208 != 0.0)\n    {\n        float3 _5223 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5223;\n        if (dot(_5223, _5223) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5239 = t;\n        float3 _5240 = fast::normalize(_5239);\n        t = _5240;\n        float3 _5265 = fast::normalize((_5240 * cos(s.anisotropy_rotation)) + ((cross(n, _5240) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11109 = _5265;\n        _11110 = cross(n, _5265);\n        float _5275 = roughness * roughness;\n        float _5281 = mix(_5275, 1.0, _5208 * _5208);\n        bool _5283 = _5208 > 0.0;\n        _11111 = _5283 ? _5281 : _5275;\n        _11112 = _5283 ? _5275 : _5281;\n        _11108 = _5208;\n        _11092 = true;\n    }\n    float _5300 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5300 > 0.0)\n    {\n        float3 _5315 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5315;\n        if (dot(_5315, _5315) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5330 = t_1;\n        float3 _5331 = fast::normalize(_5330);\n        t_1 = _5331;\n        float3 _5340 = cross(n, _5331) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11115 = fast::normalize((t_1 * s.hair_flow.x) + (_5340 * s.hair_flow.y));\n        }\n        else\n        {\n            _11115 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5340 * sin(s.anisotropy_rotation)));\n        }\n        _11113 = true;\n        _11114 = _5300;\n        _11116 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11117 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11118 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11119 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5300;\n        _11092 = true;\n    }\n    return FaLayers{ short(_11092), _11093, _11094, _11095, _11096, _11097, _11098, _11099, i.world_normal, _11101, short(_11102), _11103, _11104, _11105, _11106, _11107, _11108, _11109, _11110, _11111, _11112, short(_11113), _11114, _11115, _11116, _11117, _11118, _11119 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _700, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_700.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4052 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4052;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _700)\n{\n    return 1.0 + (3.0 * fast::clamp(_700.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _700, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4708 = (1.0 - _700.fa_rpa_tile.w) - _700.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4713 = _700.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4708 > 0.0005000000237487256526947021484375)\n    {\n        if (_4713)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _700.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _700, fa_env_smp, fa_probe_atlas) * _4708;\n            }\n        }\n        else\n        {\n            amb = _700.fa_ambient.xyz * _4708;\n        }\n    }\n    bool _4764 = _700.fa_rpa_tile.w > 0.0;\n    if (_4764)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _700.fa_rpa_tile.xy;\n            float param_4 = _700.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _700, fa_env_smp, fa_probe_atlas) * _700.fa_rpa_tile.w);\n        }\n    }\n    bool _4795 = _700.fa_rpb_tile.w > 0.0;\n    if (_4795)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _700.fa_rpb_tile.xy;\n            float param_7 = _700.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _700, fa_env_smp, fa_probe_atlas) * _700.fa_rpb_tile.w);\n        }\n    }\n    if ((_4713 || _4764) || _4795)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_700);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4072 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4075 = _4072.x;\n    float _4077 = _4072.z;\n    float2 e = float2(_4075, _4077);\n    if (_4072.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4077)) * ((_4075 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4075)) * ((_4077 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9174 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9179 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9184 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9189 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9192 = _9189.z < 0.5;\n    bool _9200;\n    if (!_9192)\n    {\n        _9200 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9200 = _9192;\n    }\n    if (_9200)\n    {\n        return float3(0.0);\n    }\n    float _9207 = fast::max(_9174.w, 9.9999997473787516355514526367188e-05);\n    float3 _9210 = _9179.xyz;\n    float3 _9214 = _9174.xyz;\n    float3 _9218 = (fa_world_pos - _9214) / float3(_9207);\n    float3 _9227 = fast::min(_9218 + float3(0.5), (_9210 - float3(0.5)) - _9218);\n    float _9236 = fast::min(_9227.x, fast::min(_9227.y, _9227.z));\n    if (!(_9236 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9251 = _9210 - float3(1.0);\n    float3 _9252 = fast::clamp(_9218, float3(0.0), _9251);\n    float3 _9260 = fast::min(floor(_9252), fast::max(_9210 - float3(2.0), float3(0.0)));\n    float3 _9264 = _9252 - _9260;\n    float3 _9275 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9207));\n    int _9280 = int(_9184.y + 0.5);\n    float _9285 = 0.3257350027561187744140625 * n.y;\n    float _9289 = 0.3257350027561187744140625 * n.z;\n    float _9293 = 0.3257350027561187744140625 * n.x;\n    float _9300 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9307 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9316 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9323 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9336 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9343 = 8 + int(_9189.w);\n    float _9370;\n    float _9383;\n    float _9397;\n    for (int k = 0; k < _9343; k++)\n    {\n        float _9356 = float(k & 1);\n        float _9360 = float((k >> 1) & 1);\n        float _9364 = float((k >> 2) & 1);\n        if (_9356 > 0.5)\n        {\n            _9370 = _9264.x;\n        }\n        else\n        {\n            _9370 = 1.0 - _9264.x;\n        }\n        if (_9360 > 0.5)\n        {\n            _9383 = _9264.y;\n        }\n        else\n        {\n            _9383 = 1.0 - _9264.y;\n        }\n        if (_9364 > 0.5)\n        {\n            _9397 = _9264.z;\n        }\n        else\n        {\n            _9397 = 1.0 - _9264.z;\n        }\n        float _9407 = (_9370 * _9383) * _9397;\n        if (!(_9407 > 0.0))\n        {\n            continue;\n        }\n        float3 _9420 = fast::min(_9260 + float3(_9356, _9360, _9364), _9251);\n        int _9440 = int(((_9184.x + _9420.x) + (_9179.x * (_9420.y + (_9179.y * _9420.z)))) + 0.5);\n        float2 _9455 = float2(float(_9440 % _9280) * 10.0, 1024.0 + (float(_9440 / _9280) * 11.0));\n        float2 param_4 = _9455 + float2(9.5, 10.5);\n        float4 _9463 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9466 = _9463.y < 0.5;\n        bool _9475;\n        if (!_9466)\n        {\n            _9475 = _9463.x > _9189.y;\n        }\n        else\n        {\n            _9475 = _9466;\n        }\n        if (_9475)\n        {\n            continue;\n        }\n        float3 _9487 = _9275 - (_9214 + (_9420 * _9207));\n        float _9490 = length(_9487);\n        float3 _9496 = _9487 / float3(fast::max(_9490, 9.9999997473787516355514526367188e-05));\n        float _9506 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9496, n) + 1.0) * 0.5);\n        float w = _9407 * (_9506 * _9506);\n        float3 param_5 = _9496;\n        float2 param_6 = (_9455 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9525 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9532 = _9490 / fast::max(_9184.z, 9.9999997473787516355514526367188e-05);\n        float _9535 = _9525.x;\n        if (_9532 > _9535)\n        {\n            float _9548 = fast::max(_9525.y - (_9535 * _9535), 0.0);\n            float _9553 = _9532 - _9535;\n            float _9562 = _9548 / fast::max(_9548 + (_9553 * _9553), 9.9999999600419720025001879548654e-13);\n            w *= ((_9562 * _9562) * _9562);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9455 + float2(0.5, 10.5);\n        float2 param_8 = _9455 + float2(1.5, 10.5);\n        float2 param_9 = _9455 + float2(2.5, 10.5);\n        float2 param_10 = _9455 + float2(3.5, 10.5);\n        float2 param_11 = _9455 + float2(4.5, 10.5);\n        float2 param_12 = _9455 + float2(5.5, 10.5);\n        float2 param_13 = _9455 + float2(6.5, 10.5);\n        float2 param_14 = _9455 + float2(7.5, 10.5);\n        float2 param_15 = _9455 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9285)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9289)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9293)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9300)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9307)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9316)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9323)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9336)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9236 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9686;\n    if (_700.fa_gi.z > 0.5)\n    {\n        _9686 = _9189.x;\n    }\n    else\n    {\n        _9686 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9184.w * _9686);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _9710 = fast::normalize(_700.fa_camera_pos.xyz - fa_world_pos);\n    int _9715 = int(_700.fa_gi.x + 0.5);\n    int _9720 = int(_700.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9720) && (k < 8); k++)\n    {\n        int param = _9715 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9710;\n        float3 _9745 = fa_gi_grid(param, param_1, param_2, param_3, _700, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9750 = param_3 * left;\n        acc += (_9745 * _9750);\n        left -= _9750;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_700.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9779 = fa_gi_light(param, param_1, _700, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9779;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _700, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_700.fa_gi_px.x > 0.5)\n    {\n        float4 _9821 = float4(fa_world_pos, 1.0);\n        float2 _9840 = float2(dot(_700.fa_ct_vpx, _9821), dot(_700.fa_ct_vpy, _9821)) / float2(fast::max(dot(_700.fa_ct_vpw, _9821), 9.9999997473787516355514526367188e-05));\n        float _9849;\n        if (_700.fa_ct_a.y > 0.5)\n        {\n            _9849 = (_9840.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9849 = 0.5 - (_9840.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_9840.x * 0.5) + 0.5, _9849) * _700.fa_ct_a.zw), int2(0), int2(_700.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_700.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _700.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _700, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_700.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _700, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_700.fa_cl_info.x) + int(_700.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _700, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _700)\n{\n    return li * ((_700.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _700) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6871;\n    if (fa_lm.z > 0.5)\n    {\n        _6871 = 0.0;\n    }\n    else\n    {\n        _6871 = 1.0 - fast::clamp(_700.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6882 = _6871 < 1.0;\n    bool _6888;\n    if (_6882)\n    {\n        int param = li;\n        _6888 = fa_light_baked(param, _700, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6888 = _6882;\n    }\n    return _6888 ? _6871 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _700) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _887 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _900 = (c - (ru * hx)) - p;\n        float3 _906 = ru * (2.0 * hx);\n        float _912 = fast::max(dot(_906, _906), 9.9999999392252902907785028219223e-09);\n        float _916 = dot(_900, _906);\n        float t = fast::clamp((-_916) / _912, 0.0, 1.0);\n        if (_887)\n        {\n            float _931 = dot(r, _906);\n            float _937 = _912 - (_931 * _931);\n            if (abs(_937) > (9.9999997473787516355514526367188e-06 * _912))\n            {\n                t = fast::clamp(((dot(r, _900) * _931) - _916) / _937, 0.0, 1.0);\n            }\n        }\n        return (p + _900) + (_906 * t);\n    }\n    float3 q = p;\n    float _969 = dot(r, axis);\n    bool _977;\n    if (_887)\n    {\n        _977 = abs(_969) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _977 = _887;\n    }\n    if (_977)\n    {\n        float _987 = dot(c - p, axis) / _969;\n        if (_987 > 0.0)\n        {\n            q = p + (r * _987);\n        }\n    }\n    float3 _1000 = q - c;\n    float2 xy = float2(dot(_1000, ru), dot(_1000, uu));\n    if (shape > 0.5)\n    {\n        float _1015 = length(xy);\n        if (_1015 > hx)\n        {\n            xy *= (hx / _1015);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _649 = abs(d);\n    float _651 = _649.x;\n    float _653 = _649.y;\n    bool _654 = _651 >= _653;\n    bool _662;\n    if (_654)\n    {\n        _662 = _651 >= _649.z;\n    }\n    else\n    {\n        _662 = _654;\n    }\n    int _663;\n    if (_662)\n    {\n        _663 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _677;\n        if (_653 >= _649.z)\n        {\n            _677 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _677 = (d.z > 0.0) ? 4 : 5;\n        }\n        _663 = _677;\n    }\n    return _663;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _807 = dot(d, right);\n    float _811 = dot(d, up);\n    float _822;\n    if (((_807 * _807) + (_811 * _811)) > 1.0000000133514319600180897396058e-10)\n    {\n        _822 = precise::atan2(_811, _807) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _822 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_822 - floor(_822)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1053 = fa_light_base(param, _700);\n    bool _1057 = _700.fa_ambient.w > 4.5;\n    int param_1 = _1053;\n    float4 _1061 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1053 + 1;\n    float4 _1066 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1069 = _1066.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1081 = _1057 && (_1069 > 2.5);\n    fa_light_is_area = _1081;\n    bool _1083 = _1069 < 0.5;\n    float3 l;\n    if (_1083)\n    {\n        l = fast::normalize(_1061.xyz);\n        if (_1057)\n        {\n            int param_3 = _1053 + 6;\n            float4 _1097 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1097.z > 0.5)\n            {\n                int param_4 = _1053 + 4;\n                float4 _1107 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1053 + 5;\n                float4 _1112 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1097.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1107.xyz) * _1107.w, (-dot(world_pos, _1112.xyz)) * _1112.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1142 = _1061.xyz;\n        float3 _1144 = _1142 - world_pos;\n        float3 to_light = _1144;\n        float _1147 = length(_1144);\n        float reach = _1147;\n        bool front = true;\n        if (_1081)\n        {\n            int param_8 = _1053 + 7;\n            reach = fast::max(_1147 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1053 + 4;\n            float4 _1171 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1053 + 5;\n            float4 _1176 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1053 + 6;\n            float4 _1181 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1182 = _1181.w;\n            int param_12 = _1053 + 2;\n            float3 _1189 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1191 = _1182 > 1.5;\n            bool _1199;\n            if (!_1191)\n            {\n                _1199 = dot(_1189, to_light) < 0.0;\n            }\n            else\n            {\n                _1199 = _1191;\n            }\n            front = _1199;\n            float3 r = float3(0.0);\n            float3 _1208 = _700.fa_camera_pos.xyz - world_pos;\n            bool _1212 = dot(n, n) > 0.5;\n            bool _1220;\n            if (_1212)\n            {\n                _1220 = dot(_1208, _1208) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1220 = _1212;\n            }\n            if (_1220)\n            {\n                r = reflect(-fast::normalize(_1208), fast::normalize(n));\n            }\n            float3 param_13 = _1142;\n            float3 param_14 = _1189;\n            float3 param_15 = _1171.xyz;\n            float3 param_16 = _1176.xyz;\n            float param_17 = _1171.w;\n            float param_18 = _1176.w;\n            float param_19 = _1182;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1256 = length(to_light);\n        dist = _1256;\n        l = to_light / float3(fast::max(_1256, 9.9999997473787516355514526367188e-05));\n        float _1270 = reach / fast::max(_1061.w, 0.001000000047497451305389404296875);\n        float _1276 = fast::clamp(1.0 - (_1270 * _1270), 0.0, 1.0);\n        float _1278;\n        if (front)\n        {\n            _1278 = _1276 * _1276;\n        }\n        else\n        {\n            _1278 = 0.0;\n        }\n        atten = _1278;\n        bool _1289 = _1069 < 2.5;\n        if ((_1069 > 1.5) && _1289)\n        {\n            int param_22 = _1053 + 2;\n            float4 _1297 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1307 = _1297.w;\n            int param_23 = _1053 + 3;\n            float4 _1312 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1313 = _1312.x;\n            float cos_inner = _1313;\n            if (_1313 > 1.5)\n            {\n                cos_inner = mix(_1307, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1307, cos_inner, dot(-l, fast::normalize(_1297.xyz)));\n        }\n        if (_1057 && (_1069 < 1.5))\n        {\n            int param_24 = _1053 + 6;\n            float4 _1337 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1337.z > 0.5)\n            {\n                float3 _1345 = -to_light;\n                int param_25 = _1053 + 4;\n                int param_26 = _1053 + 5;\n                float3 _1359 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1363 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1372 = float3(dot(_1345, _1359), dot(_1345, _1363), dot(_1345, cross(_1359, _1363)));\n                float3 param_27 = _1372;\n                int _1376 = fa_cube_face(param_27);\n                int param_28 = _1376;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1403 = float2(dot(_1372, cross(param_29, param_30)), dot(_1372, param_30)) / float2(fast::max(dot(_1372, param_29), 9.9999997473787516355514526367188e-05));\n                int _1407 = _1376 / 3;\n                float2 param_31 = _1337.xy + (float2(float(_1376 - (_1407 * 3)), float(_1407)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1403.x), 0.5 - (0.5 * _1403.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1053 + 7;\n            float4 _1437 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1437.z > 0.5)\n            {\n                int param_34 = _1053 + 2;\n                int param_35 = _1053 + 4;\n                int param_36 = _1053 + 5;\n                float2 param_37 = _1437.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1057 && _1289)\n            {\n                int param_42 = _1053 + 6;\n                float4 _1484 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1053 + 7;\n                float4 _1489 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1492 = _1484.z > 0.5;\n                bool _1499;\n                if (!_1492)\n                {\n                    _1499 = _1489.z > 0.5;\n                }\n                else\n                {\n                    _1499 = _1492;\n                }\n                if (_1499)\n                {\n                    int param_44 = _1053 + 2;\n                    float4 _1506 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1510 = fast::normalize(_1506.xyz);\n                    int param_45 = _1053 + 4;\n                    float4 _1515 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1053 + 5;\n                    float4 _1520 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1492)\n                    {\n                        float3 _1528 = -to_light;\n                        float _1535 = _1506.w;\n                        float _1551 = 0.5 / fast::max(dot(_1528, _1510) * (sqrt(fast::max(1.0 - (_1535 * _1535), 0.0)) / fast::max(_1535, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1484.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1528, _1515.xyz) * _1551), 0.5 - (dot(_1528, _1520.xyz) * _1551));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1489.z > 0.5)\n                    {\n                        float2 param_49 = _1489.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1510;\n                        float3 param_52 = _1515.xyz;\n                        float3 param_53 = _1520.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11080 = _1066.xyz * atten;\n    if (_1057)\n    {\n        _11080 *= fa_light_tint;\n    }\n    int _1620;\n    if (_1083)\n    {\n        _1620 = 0;\n    }\n    else\n    {\n        _1620 = ((_1069 > 1.5) && (_1069 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11080, atten, 1.0, dist, _1620 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2362)\n{\n    float _2352;\n    if (i == 0)\n    {\n        _2352 = _2362.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2368;\n        if (i == 1)\n        {\n            _2368 = _2362.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2376;\n            if (i == 2)\n            {\n                _2376 = _2362.fa_shadow_split.z;\n            }\n            else\n            {\n                _2376 = _2362.fa_shadow_split.w;\n            }\n            _2368 = _2376;\n        }\n        _2352 = _2368;\n    }\n    return _2352;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2409 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2413;\n    if (conv.x < 0.5)\n    {\n        _2413 = _2409;\n    }\n    else\n    {\n        _2413 = (conv.y * conv.z) / (conv.z - (_2409 * (conv.z - conv.y)));\n    }\n    return _2413;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2362, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2459 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2465 = float2(cos(_2459), sin(_2459));\n    float2 dir = _2465;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2474;\n        if (k < 0.0)\n        {\n            _2474 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2474 = k;\n        }\n        float _2493 = fast::clamp((_2474 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2512 = sqrt((float(i) + 0.5) * 0.0625) * _2493;\n            float2 param_3 = uv + (dir * (_2362.fa_shadow_bias.zw * _2512));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2526 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2526 < (zr - (_2512 * plane)))\n            {\n                sum += _2526;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2554 = sum / cnt;\n        float _2564;\n        if (k < 0.0)\n        {\n            _2564 = (-k) / fast::max(_2554, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2564 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2554, 0.0) * unit) * _2564) / texel_m, 1.5, 16.0);\n        dir = _2465;\n    }\n    float lit = 0.0;\n    int _2590 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2590; i_1++)\n    {\n        float _2609 = sqrt((float(i_1) + 0.5) / float(_2590)) * radius;\n        float2 param_7 = uv + (dir * (_2362.fa_shadow_bias.zw * _2609));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2609 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2590);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2362, texture2d<float> fa_shadow_tex)\n{\n    float _2655 = fast::max(_2362.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2660 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2666 = sqrt(1.0 - (_2660 * _2660));\n    float _2674 = fast::min(_2666 / fast::max(_2660, 0.20000000298023223876953125), 4.0);\n    float _2679;\n    if (_2362.fa_shadow_bias.y > 0.0)\n    {\n        _2679 = _2362.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2679 = 1.5 * _2362.fa_shadow_info[ci].x;\n    }\n    float4 _2704 = _2362.fa_shadow_mat[ci] * float4(world + (n * (_2679 * _2666)), 1.0);\n    float _2711 = _2704.x;\n    bool _2714 = _2711 < _2362.fa_shadow_rect[ci].x;\n    bool _2723;\n    if (!_2714)\n    {\n        _2723 = _2711 > _2362.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2723 = _2714;\n    }\n    bool _2732;\n    if (!_2723)\n    {\n        _2732 = _2704.y < _2362.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2732 = _2723;\n    }\n    bool _2741;\n    if (!_2732)\n    {\n        _2741 = _2704.y > _2362.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2741 = _2732;\n    }\n    bool _2748;\n    if (!_2741)\n    {\n        _2748 = _2704.z > 1.0;\n    }\n    else\n    {\n        _2748 = _2741;\n    }\n    if (_2748)\n    {\n        return -1.0;\n    }\n    float _2756;\n    if (_2362.fa_shadow_bias.x > 0.0)\n    {\n        _2756 = _2362.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2756 = 1.5 * _2362.fa_shadow_info[ci].x;\n    }\n    float2 param = _2704.xy;\n    float4 param_1 = _2362.fa_shadow_rect[ci];\n    float param_2 = _2704.z - ((_2756 * (1.0 + (0.5 * _2674))) / _2655);\n    float param_3 = _2362.fa_shadow_info[ci].x;\n    float param_4 = _2655;\n    float param_5 = _2655 * 0.25;\n    float param_6 = ((_2362.fa_shadow_info[ci].x * fast::min(_2674, 3.0)) * 0.5) / _2655;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2362.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2362.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2362, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _700, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2362, texture2d<float> fa_shadow_tex)\n{\n    if (_700.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3134 = int(_2362.fa_shadow_cfg.x + 0.5);\n    if (_3134 < 1)\n    {\n        return 1.0;\n    }\n    float _3149 = dot(world - _2362.fa_shadow_eye.xyz, _2362.fa_shadow_fwd.xyz);\n    int param = _3134 - 1;\n    if (_3149 > fa_shadow_split_at(param, _2362))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3161 = _3134 > 1;\n    bool _3168;\n    if (_3161)\n    {\n        _3168 = _3149 > _2362.fa_shadow_split.x;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    if (_3168)\n    {\n        ci = 1;\n    }\n    bool _3172 = _3134 > 2;\n    bool _3179;\n    if (_3172)\n    {\n        _3179 = _3149 > _2362.fa_shadow_split.y;\n    }\n    else\n    {\n        _3179 = _3172;\n    }\n    if (_3179)\n    {\n        ci = 2;\n    }\n    bool _3183 = _3134 > 3;\n    bool _3190;\n    if (_3183)\n    {\n        _3190 = _3149 > _2362.fa_shadow_split.z;\n    }\n    else\n    {\n        _3190 = _3183;\n    }\n    if (_3190)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3201 = min(_3134, 4);\n    float _3242;\n    for (int c = ci; c < _3201; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3221 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2362, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3221;\n            break;\n        }\n        if (_3221 < 0.0)\n        {\n            continue;\n        }\n        s = _3221;\n        ci = c;\n        if (_2362.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3242 = fa_shadow_split_at(param_5, _2362);\n            }\n            else\n            {\n                _3242 = _2362.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3261 = _2362.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2362) - _3242, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3149 - (fa_shadow_split_at(param_7, _2362) - _3261)) / _3261, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3293;\n        if ((ci + 1) < _3134)\n        {\n            _3293 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3293 = 1.0;\n        }\n        s = mix(s, _3293, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _700, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2362, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3401 = _700.fa_ct_b.y > 0.5;\n    bool _3407;\n    if (_3401)\n    {\n        _3407 = _700.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3407 = _3401;\n    }\n    if (_3407)\n    {\n        float _3421 = dot(_700.fa_ct_fwd.xyz, fa_world_pos) + _700.fa_ct_fwd.w;\n        float4 _3429 = float4(fa_world_pos, 1.0);\n        float _3435 = dot(_700.fa_ct_vpw, _3429);\n        if (_3435 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3454 = float2(dot(_700.fa_ct_vpx, _3429), dot(_700.fa_ct_vpy, _3429)) / float2(_3435);\n            float _3459 = (_3454.x * 0.5) + 0.5;\n            float _3463;\n            if (_700.fa_ct_a.y > 0.5)\n            {\n                _3463 = (_3454.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3463 = 0.5 - (_3454.y * 0.5);\n            }\n            bool _3479 = _3459 >= 0.0;\n            bool _3485;\n            if (_3479)\n            {\n                _3485 = _3459 < 1.0;\n            }\n            else\n            {\n                _3485 = _3479;\n            }\n            bool _3491;\n            if (_3485)\n            {\n                _3491 = _3463 >= 0.0;\n            }\n            else\n            {\n                _3491 = _3485;\n            }\n            bool _3497;\n            if (_3491)\n            {\n                _3497 = _3463 < 1.0;\n            }\n            else\n            {\n                _3497 = _3491;\n            }\n            if (_3497)\n            {\n                float4 _3522 = fa_screen_tex.read(uint2(clamp(int2(float2(_3459, _3463) * _700.fa_ct_a.zw), int2(0), int2(_700.fa_ct_a.zw) - int2(1))), 0);\n                bool _3525 = _3522.w > 0.5;\n                bool _3541;\n                if (_3525)\n                {\n                    _3541 = abs(_3421 - _3522.x) <= (((0.00200000009499490261077880859375 * _3421) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3541 = _3525;\n                }\n                if (_3541)\n                {\n                    rt_hit = true;\n                    rt_vis = _3522.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3548 = !rt_hit;\n    bool _3555;\n    if (!_3548)\n    {\n        _3555 = _700.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3555 = _3548;\n    }\n    if (_3555)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _700, fa_shadow_smp, gl_FragCoord, _2362, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3571;\n        if (_700.fa_ct_b.z > 0.5)\n        {\n            _3571 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3571 = rt_vis;\n        }\n        return _3571;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3594 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3597 = _3594.w > 0.5;\n    bool _3607;\n    if (_3597)\n    {\n        _3607 = abs(d - _3594.x) <= tol;\n    }\n    else\n    {\n        _3607 = _3597;\n    }\n    if (_3607)\n    {\n        best = fast::min(best, mod(floor(_3594.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2362, texture2d<float> fa_shadow_tex)\n{\n    bool _2814 = _700.fa_pbr.z < 0.5;\n    bool _2821;\n    if (!_2814)\n    {\n        _2821 = _2362.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2821 = _2814;\n    }\n    if (_2821)\n    {\n        return 1.0;\n    }\n    int param = (int(_2362.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2834 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2835 = _2834.x;\n    if (_2835 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2844 = int(_2835 + 0.5);\n    int param_1 = _2844;\n    float4 _2848 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2844 + 1;\n    float4 _2853 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2856 = _2848.y;\n    if (_2856 > 0.0)\n    {\n        float _2873 = 1.0 - smoothstep(0.75 * _2856, _2856, length(world - _2362.fa_shadow_eye.xyz));\n        fade = _2873;\n        if (_2873 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2848.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2897 = (_2844 + 2) + (face * 6);\n    int param_4 = _2897;\n    int param_5 = _2897 + 1;\n    int param_6 = _2897 + 3;\n    float4 _2911 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2897 + 4;\n    float4 _2916 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2897 + 5;\n    float4 _2921 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2933 = _2921.x * fast::max(dot(_2911, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2938 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2961 = fast::clamp(dot(n, _2911.xyz), -1.0, 1.0);\n    float _2980 = fast::min(sqrt(1.0 - (_2961 * _2961)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2911, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2983 = _2853.y;\n    float _2985;\n    if (_2983 > 0.0)\n    {\n        _2985 = _2983;\n    }\n    else\n    {\n        _2985 = 1.5 * _2933;\n    }\n    float4 _3005 = float4(world + (n * (_2985 * sqrt(1.0 - (_2938 * _2938)))), 1.0);\n    float _3009 = dot(_2911, _3005);\n    float _3012 = _2921.y;\n    if (_3009 < _3012)\n    {\n        return 1.0;\n    }\n    float2 _3027 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3005), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3005)) / float2(_3009);\n    float _3029 = _3027.x;\n    bool _3032 = _3029 < _2916.x;\n    bool _3041;\n    if (!_3032)\n    {\n        _3041 = _3029 > _2916.z;\n    }\n    else\n    {\n        _3041 = _3032;\n    }\n    bool _3050;\n    if (!_3041)\n    {\n        _3050 = _3027.y < _2916.y;\n    }\n    else\n    {\n        _3050 = _3041;\n    }\n    bool _3059;\n    if (!_3050)\n    {\n        _3059 = _3027.y > _2916.w;\n    }\n    else\n    {\n        _3059 = _3050;\n    }\n    if (_3059)\n    {\n        return 1.0;\n    }\n    float _3065 = _2853.x;\n    float _3067;\n    if (_3065 > 0.0)\n    {\n        _3067 = _3065;\n    }\n    else\n    {\n        _3067 = 1.5 * _2933;\n    }\n    float2 param_9 = _3027;\n    float4 param_10 = _2916;\n    float param_11 = _3009 - (_3067 * (1.0 + (0.5 * _2980)));\n    float param_12 = _2933;\n    float param_13 = 1.0;\n    float param_14 = _2921.z * 0.25;\n    float param_15 = (_2933 * fast::min(_2980, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3012, _2921.z);\n    int param_17 = int(_2848.z + 0.5);\n    float param_18 = _2848.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2362, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2362, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3627 = _700.fa_ct_b.w > 0.5;\n    bool _3633;\n    if (_3627)\n    {\n        _3633 = _700.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3633 = _3627;\n    }\n    bool _3639;\n    if (_3633)\n    {\n        _3639 = _2362.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3639 = _3633;\n    }\n    if (_3639)\n    {\n        int param = (int(_2362.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3651 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3652 = _3651.z;\n        if (_3652 > 0.5)\n        {\n            traced = true;\n            float _3665 = dot(_700.fa_ct_fwd.xyz, world) + _700.fa_ct_fwd.w;\n            float _3671 = ((0.00200000009499490261077880859375 * _3665) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3677 = float4(world, 1.0);\n            float _3682 = dot(_700.fa_ct_vpw, _3677);\n            if (_3682 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3699 = float2(dot(_700.fa_ct_vpx, _3677), dot(_700.fa_ct_vpy, _3677)) / float2(_3682);\n                float _3704 = (_3699.x * 0.5) + 0.5;\n                float _3708;\n                if (_700.fa_ct_a.y > 0.5)\n                {\n                    _3708 = (_3699.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3708 = 0.5 - (_3699.y * 0.5);\n                }\n                bool _3724 = _3704 >= 0.0;\n                bool _3730;\n                if (_3724)\n                {\n                    _3730 = _3704 < 1.0;\n                }\n                else\n                {\n                    _3730 = _3724;\n                }\n                bool _3736;\n                if (_3730)\n                {\n                    _3736 = _3708 >= 0.0;\n                }\n                else\n                {\n                    _3736 = _3730;\n                }\n                bool _3742;\n                if (_3736)\n                {\n                    _3742 = _3708 < 1.0;\n                }\n                else\n                {\n                    _3742 = _3736;\n                }\n                if (_3742)\n                {\n                    int2 _3749 = int2(_700.fa_ct_a.zw);\n                    int2 _3760 = clamp(int2(float2(_3704, _3708) * _700.fa_ct_a.zw), int2(0), _3749 - int2(1));\n                    float _3764;\n                    if (_3652 < 1.5)\n                    {\n                        _3764 = 1.0;\n                    }\n                    else\n                    {\n                        _3764 = (_3652 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3779 = fa_screen_tex.read(uint2(_3760), 0);\n                    bool _3782 = _3779.w > 0.5;\n                    bool _3792;\n                    if (_3782)\n                    {\n                        _3792 = abs(_3665 - _3779.x) <= _3671;\n                    }\n                    else\n                    {\n                        _3792 = _3782;\n                    }\n                    if (_3792)\n                    {\n                        best = mod(floor(_3779.z / _3764), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3760 + int2(-1);\n                        int2 param_2 = _3749;\n                        float param_3 = _3665;\n                        float param_4 = _3671;\n                        float param_5 = _3764;\n                        float param_6 = best;\n                        float _3818 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3818;\n                        int2 param_7 = _3760 + int2(0, -1);\n                        int2 param_8 = _3749;\n                        float param_9 = _3665;\n                        float param_10 = _3671;\n                        float param_11 = _3764;\n                        float param_12 = _3818;\n                        float _3833 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3833;\n                        int2 param_13 = _3760 + int2(1, -1);\n                        int2 param_14 = _3749;\n                        float param_15 = _3665;\n                        float param_16 = _3671;\n                        float param_17 = _3764;\n                        float param_18 = _3833;\n                        float _3848 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3848;\n                        int2 param_19 = _3760 + int2(-1, 0);\n                        int2 param_20 = _3749;\n                        float param_21 = _3665;\n                        float param_22 = _3671;\n                        float param_23 = _3764;\n                        float param_24 = _3848;\n                        float _3863 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3863;\n                        int2 param_25 = _3760 + int2(1, 0);\n                        int2 param_26 = _3749;\n                        float param_27 = _3665;\n                        float param_28 = _3671;\n                        float param_29 = _3764;\n                        float param_30 = _3863;\n                        float _3878 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3878;\n                        int2 param_31 = _3760 + int2(-1, 1);\n                        int2 param_32 = _3749;\n                        float param_33 = _3665;\n                        float param_34 = _3671;\n                        float param_35 = _3764;\n                        float param_36 = _3878;\n                        float _3893 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3893;\n                        int2 param_37 = _3760 + int2(0, 1);\n                        int2 param_38 = _3749;\n                        float param_39 = _3665;\n                        float param_40 = _3671;\n                        float param_41 = _3764;\n                        float param_42 = _3893;\n                        float _3908 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3908;\n                        int2 param_43 = _3760 + int2(1);\n                        int2 param_44 = _3749;\n                        float param_45 = _3665;\n                        float param_46 = _3671;\n                        float param_47 = _3764;\n                        float param_48 = _3908;\n                        float _3923 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3923;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3926 = !traced;\n    bool _3933;\n    if (!_3926)\n    {\n        _3933 = _700.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3933 = _3926;\n    }\n    if (_3933)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _700, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2362, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2362, texture2d<float> fa_screen_tex)\n{\n    bool _6085 = _700.fa_ct_a.x < 0.5;\n    bool _6092;\n    if (!_6085)\n    {\n        _6092 = _2362.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6092 = _6085;\n    }\n    if (_6092)\n    {\n        return 1.0;\n    }\n    int param = (int(_2362.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6105 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6106 = _6105.y;\n    float len = _6106;\n    if (_6106 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6118 = length(world - _700.fa_camera_pos.xyz);\n    float _6127 = 1.0 - smoothstep(0.5 * _700.fa_ct_b.x, _700.fa_ct_b.x, _6118);\n    if (_6127 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6133 = len;\n    float _6136 = fast::min(_6133, 0.89999997615814208984375 * dist);\n    len = _6136;\n    float _6141 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6118);\n    float _6146 = _6141 + (0.5 * _6136);\n    float3 _6152 = world + (gn * _6141);\n    float _6154 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _6215;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6169 = (float(k) + _6154) * 0.083333335816860198974609375;\n        float3 _6177 = _6152 + (l * (_6169 * len));\n        float4 _6183 = float4(_6177, 1.0);\n        float _6188 = dot(_700.fa_ct_vpw, _6183);\n        if (_6188 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6206 = float2(dot(_700.fa_ct_vpx, _6183), dot(_700.fa_ct_vpy, _6183)) / float2(_6188);\n        float _6210 = _6206.x * 0.5;\n        float _6211 = _6210 + 0.5;\n        if (_700.fa_ct_a.y > 0.5)\n        {\n            _6215 = (_6206.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6215 = 0.5 - (_6206.y * 0.5);\n        }\n        bool _6231 = _6211 < 0.0;\n        bool _6238;\n        if (!_6231)\n        {\n            _6238 = _6211 >= 1.0;\n        }\n        else\n        {\n            _6238 = _6231;\n        }\n        bool _6245;\n        if (!_6238)\n        {\n            _6245 = _6215 < 0.0;\n        }\n        else\n        {\n            _6245 = _6238;\n        }\n        bool _6252;\n        if (!_6245)\n        {\n            _6252 = _6215 >= 1.0;\n        }\n        else\n        {\n            _6252 = _6245;\n        }\n        if (_6252)\n        {\n            break;\n        }\n        float4 _6276 = fa_screen_tex.read(uint2(clamp(int2(float2(_6211, _6215) * _700.fa_ct_a.zw), int2(0), int2(_700.fa_ct_a.zw) - int2(1))), 0);\n        if (_6276.w < 0.5)\n        {\n            continue;\n        }\n        float _6294 = (dot(_700.fa_ct_fwd.xyz, _6177) + _700.fa_ct_fwd.w) - _6276.x;\n        if ((_6294 > _6141) && (_6294 < _6146))\n        {\n            occ = fast::max(occ, (1.0 - (_6169 * _6169)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6211, 0.5 - _6210), fast::min(_6215, 1.0 - _6215))));\n        }\n    }\n    return 1.0 - (occ * _6127);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2362, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6956 = fa_baked_keep(param, _700, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6956 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _700, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6982 = fa_light_sample_n(param_2, param_3, param_4, _700, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _11163 = _6982.color;\n    float _11164 = _6982.attenuation;\n    float _11165 = _6982.shadow;\n    bool _6985 = _6982.type == 0;\n    if (_6985 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6982.direction;\n        float _6996 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _700, fa_shadow_smp, gl_FragCoord, _2362, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11165 = _6996;\n        _11163 *= _6996;\n    }\n    else\n    {\n        bool _7007 = _6982.type != 0;\n        bool _7013;\n        if (_7007)\n        {\n            _7013 = _11164 > 0.0;\n        }\n        else\n        {\n            _7013 = _7007;\n        }\n        if (_7013)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _700);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6982.direction;\n            float _7032 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _700, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2362, fa_shadow_tex, fa_screen_tex);\n            _11165 = _7032;\n            _11163 *= _7032;\n        }\n    }\n    bool _7042 = _700.fa_ct_a.x > 0.5;\n    bool _7048;\n    if (_7042)\n    {\n        _7048 = _11164 > 0.0;\n    }\n    else\n    {\n        _7048 = _7042;\n    }\n    if (_7048)\n    {\n        float _7055;\n        if (_6985)\n        {\n            _7055 = 1000000000.0;\n        }\n        else\n        {\n            _7055 = _6982._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6982.direction;\n        float param_18 = _7055;\n        float _7073 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _700, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2362, fa_screen_tex);\n        _11165 *= _7073;\n        _11163 *= _7073;\n    }\n    float _7086 = _11164;\n    float _7087 = _7086 * _6956;\n    _11164 = _7087;\n    float3 _7091 = _11163;\n    float3 _7092 = _7091 * _6956;\n    _11163 = _7092;\n    return LightSample{ _6982.direction, _7092, _7087, _11165, _6982._distance, _6982.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7126 = v - (n * dot(v, n));\n    float3 t = _7126;\n    float _7130 = dot(_7126, _7126);\n    float l2 = _7130;\n    if (_7130 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7140;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7140 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7140 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7140;\n        l2 = dot(_7140, _7140);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7527;\n    if ((j == 0) || (j == 7))\n    {\n        _7527 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7537;\n        if ((j == 3) || (j == 4))\n        {\n            _7537 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7537 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7527 = _7537;\n    }\n    float _7558;\n    if ((j == 1) || (j == 2))\n    {\n        _7558 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7567;\n        if ((j == 5) || (j == 6))\n        {\n            _7567 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7567 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7558 = _7567;\n    }\n    return (pc + (ex * _7527)) + (ey * _7558);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7175 = dot(a, a);\n    float _7179 = dot(b, b);\n    if ((_7175 < 1.0000000195414813782625560981111e-24) || (_7179 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7193 = a * rsqrt(_7175);\n    float3 _7198 = b * rsqrt(_7179);\n    float _7202 = dot(_7193, _7198);\n    float _7205 = abs(_7202);\n    float g = (((((((((((0.0416471660137176513671875 * _7205) - 0.1924748718738555908203125) * _7205) + 0.4179156124591827392578125) * _7205) - 0.616057217121124267578125) * _7205) + 0.777722418308258056640625) * _7205) - 0.999542415142059326171875) * _7205) + 1.570791721343994140625;\n    if (_7202 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7202 * _7202), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7193, _7198) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7262 = a.z > 0.0;\n    bool _7266 = b.z > 0.0;\n    if (_7262 && _7266)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7262 != _7266)\n        {\n            float3 _7301 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7301.z = 0.0;\n            if (_7262)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7301;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7301;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7301;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7301;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7350 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7376 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7402 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7428 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7350;\n    float3 param_1 = _7376;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7376;\n    float3 param_7 = _7402;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7402;\n    float3 param_13 = _7428;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7428;\n    float3 param_19 = _7350;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7596 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7614;\n    for (int k = 0; k < (2 * _7596); k++)\n    {\n        bool _7611 = k >= _7596;\n        if (_7611)\n        {\n            _7614 = k - _7596;\n        }\n        else\n        {\n            _7614 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7596 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7660 = 2 * _7614;\n            int param_4 = _7660 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7660 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7660 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7611));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7708 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7611)\n        {\n            float2 _11433 = sum;\n            _11433.y = _11433.y + _7708;\n            sum = _11433;\n        }\n        else\n        {\n            float2 _11436 = sum;\n            _11436.x = _11436.x + _7708;\n            sum = _11436;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7732 = fa_light_base(param, _700);\n    int param_1 = _7732;\n    int param_2 = _7732 + 1;\n    int param_3 = _7732 + 2;\n    int param_4 = _7732 + 4;\n    float4 _7754 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7732 + 5;\n    float4 _7759 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7732 + 6;\n    float4 _7764 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7765 = _7764.w;\n    float3 _7770 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7772 = _7765 < 1.5;\n    bool _7779;\n    if (_7772)\n    {\n        _7779 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7770) >= 0.0;\n    }\n    else\n    {\n        _7779 = _7772;\n    }\n    if (_7779)\n    {\n        return float3(0.0);\n    }\n    bool _7788 = (_7765 > 0.5) && _7772;\n    float _7792 = _7788 ? 1.0539000034332275390625 : 1.0;\n    float3 _7795 = _7754.xyz;\n    float _7797 = _7754.w;\n    float3 _7803 = _7759.xyz;\n    float _7805 = _7759.w;\n    float3 up = _7803 * (_7805 * _7792);\n    float _7811;\n    if (_7788)\n    {\n        _7811 = (3.1415927410125732421875 * _7797) * _7797;\n    }\n    else\n    {\n        _7811 = (4.0 * _7797) * _7805;\n    }\n    if (_7765 > 1.5)\n    {\n        float3 _7837 = cross(_7795, -_7770);\n        float3 perp = _7837;\n        float _7841 = dot(_7837, _7837);\n        float3 _7844;\n        if (_7841 > 1.0000000133514319600180897396058e-10)\n        {\n            _7844 = perp * rsqrt(_7841);\n        }\n        else\n        {\n            _7844 = _7803;\n        }\n        perp = _7844;\n        up = _7844 * _7805;\n    }\n    float _7865 = fast::max(_7811, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7875 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7875;\n    float3 param_10 = n;\n    float3 param_11 = _7770;\n    float3 param_12 = _7875;\n    float3 param_13 = n;\n    float3 param_14 = _7795 * (_7797 * _7792);\n    float3 param_15 = _7875;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7906 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _7906;\n    float2 param_21 = _7906 + float2(64.0, 0.0);\n    float4 _7916 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7765;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7928 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7928.x) + (((f0 * _7916.x) + ((float3(f90) - f0) * _7916.y)) * _7928.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7770, _7770)) + _7865) / _7865) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _700) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5696 = 1.0 / alpha;\n    return ((2.0 + _5696) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5696)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5731 = fast::max(dot(L.nc, l), 0.0);\n    float _5737 = fast::max(dot(L.nc, h), 0.0);\n    float _5746 = ((_5737 * _5737) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5746) * _5746)) * (0.5 / fast::max(mix((2.0 * _5731) * L.coat_ndv, _5731 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5731)) * _5731;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _700, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7965;\n    if (bool(L.sheen_on))\n    {\n        _7965 = L.sheen_scale;\n    }\n    else\n    {\n        _7965 = 1.0;\n    }\n    float3 result = base * (L.keep * _7965);\n    float3 _7978 = fast::normalize(l + v);\n    int param = li;\n    float3 _7989 = fa_light_rgb(param, _700, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _7998 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _7978), 0.0);\n        float param_3 = _7998;\n        float param_4 = ndv;\n        result += ((L.sheen * _7989) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7998)) * _7998) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7978;\n        float param_8 = fast::max(dot(v, _7978), 0.0);\n        result += (_7989 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5599 = tdh / at;\n    float _5603 = bdh / ab;\n    float _5615 = ((_5599 * _5599) + (_5603 * _5603)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5615) * _5615);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5799 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5803 = fast::max(_5799 * 0.25, 1.0);\n    float _5825 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5829 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5825) * powr(sqrt(fast::max(1.0 - (_5825 * _5825), 0.0)), _5799)) * (_5799 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5829) * powr(sqrt(fast::max(1.0 - (_5829 * _5829), 0.0)), _5803)) * (_5803 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5876 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5889 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5955 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5955) * _5955);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5889 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5876);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5889;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5889 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5876, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5876));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4861 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4864 = _4861.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4864 * _4864, exp2((-9.27999973297119140625) * ndv)) * _4864) + _4861.y)) + _4861.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4292 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4299 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4306 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4312 = dot(bx.xyz, d);\n    float _4316 = dot(by.xyz, d);\n    float _4320 = dot(bz.xyz, d);\n    float _4326;\n    if (_4312 > 9.9999999747524270787835121154785e-07)\n    {\n        _4326 = (1.0 - _4292) / _4312;\n    }\n    else\n    {\n        float _4340;\n        if (_4312 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4340 = ((-1.0) - _4292) / _4312;\n        }\n        else\n        {\n            _4340 = 1000000015047466219876688855040.0;\n        }\n        _4326 = _4340;\n    }\n    float tx = _4326;\n    float _4357;\n    if (_4316 > 9.9999999747524270787835121154785e-07)\n    {\n        _4357 = (1.0 - _4299) / _4316;\n    }\n    else\n    {\n        float _4370;\n        if (_4316 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4370 = ((-1.0) - _4299) / _4316;\n        }\n        else\n        {\n            _4370 = 1000000015047466219876688855040.0;\n        }\n        _4357 = _4370;\n    }\n    float ty = _4357;\n    float _4386;\n    if (_4320 > 9.9999999747524270787835121154785e-07)\n    {\n        _4386 = (1.0 - _4306) / _4320;\n    }\n    else\n    {\n        float _4399;\n        if (_4320 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4399 = ((-1.0) - _4306) / _4320;\n        }\n        else\n        {\n            _4399 = 1000000015047466219876688855040.0;\n        }\n        _4386 = _4399;\n    }\n    float _4411 = tx;\n    float _4414 = (_4411 > 0.0) ? _4411 : 1000000015047466219876688855040.0;\n    tx = _4414;\n    float _4415 = ty;\n    float _4418 = (_4415 > 0.0) ? _4415 : 1000000015047466219876688855040.0;\n    ty = _4418;\n    float _4428 = fast::min(_4414, fast::min(_4418, (_4386 > 0.0) ? _4386 : 1000000015047466219876688855040.0));\n    if (_4428 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4444 = (fa_world_pos + (d * _4428)) - posw.xyz;\n    float3 _4449;\n    if (dot(_4444, _4444) > 1.0000000133514319600180897396058e-10)\n    {\n        _4449 = fast::normalize(_4444);\n    }\n    else\n    {\n        _4449 = d;\n    }\n    return _4449;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4124;\n    if (lv == 0)\n    {\n        _4124 = 0.0;\n    }\n    else\n    {\n        _4124 = res + 2.0;\n    }\n    float _4134;\n    if (lv == 0)\n    {\n        _4134 = 0.0;\n    }\n    else\n    {\n        _4134 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4124, _4134)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4180;\n    if (res > 64.5)\n    {\n        _4180 = 5.0;\n    }\n    else\n    {\n        _4180 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4195 = fast::clamp(rough, 0.0, 1.0) * (_4180 - 1.0);\n    int _4202 = int(fast::min(floor(_4195), _4180 - 2.0));\n    float _4207 = _4195 - float(_4202);\n    float3 param = d;\n    float2 _4211 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4202;\n    float2 param_4 = _4211;\n    float3 _4221 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4207 < 0.00200000009499490261077880859375)\n    {\n        return _4221;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4202 + 1;\n    float2 param_8 = _4211;\n    return mix(_4221, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4207));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _700, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4475 = (1.0 - _700.fa_rpa_tile.w) - _700.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4479 = _4475 > 0.0005000000237487256526947021484375;\n    bool _4486;\n    if (_4479)\n    {\n        _4486 = _700.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4486 = _4479;\n    }\n    if (_4486)\n    {\n        float _4492 = rough * rough;\n        float _4523 = 0.60000002384185791015625 * _4492;\n        outc = mix(mix(_700.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_700.fa_env_horizon.xyz, _700.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4492)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4523, 0.0500000007450580596923828125 + _4523, d.y))), ((_700.fa_env_sky.xyz + _700.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4492 * 0.60000002384185791015625)) * _4475;\n    }\n    float4 _4587;\n    float4 _4608;\n    float4 _4622;\n    float4 _4636;\n    float4 _4650;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _700.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4475;\n        bool _4577;\n        if (_4479)\n        {\n            _4577 = _700.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4577 = _4479;\n        }\n        bool run = _4577;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4587 = _700.fa_rpa_tile;\n            }\n            else\n            {\n                _4587 = _700.fa_rpb_tile;\n            }\n            origin = _4587.xy;\n            res = _4587.z;\n            wgt = _4587.w;\n            run = _4587.w > 0.0;\n            if (t == 1)\n            {\n                _4608 = _700.fa_rpa_pos;\n            }\n            else\n            {\n                _4608 = _700.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4622 = _700.fa_rpa_bx;\n            }\n            else\n            {\n                _4622 = _700.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4636 = _700.fa_rpa_by;\n            }\n            else\n            {\n                _4636 = _700.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4650 = _700.fa_rpa_bz;\n            }\n            else\n            {\n                _4650 = _700.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4608;\n                float4 param_2 = _4622;\n                float4 param_3 = _4636;\n                float4 param_4 = _4650;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_700);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _700, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5419 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5419, _5419) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5419), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5447;\n            if (L.aniso >= 0.0)\n            {\n                _5447 = L.b;\n            }\n            else\n            {\n                _5447 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5447, v), _5447), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5478 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5478.x) + (float3(L.f90) * _5478.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5548 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5548.x) + _5548.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _700, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _700)\n{\n    return fast::max(floor(_700.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _700)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _700).y;\n    }\n    return float2(_700.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _700, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6398 = fa_xm_size(param, _700);\n    int param_1 = k;\n    float2 _6402 = fa_xm_origin(param_1, _700);\n    float2 _6408 = (uv * _6398) - float2(0.5);\n    float2 _6411 = fract(_6408);\n    float2 _6414 = floor(_6408);\n    float2 param_2 = _6398;\n    float2 param_3 = _6402;\n    float2 param_4 = _6414;\n    float2 param_5 = _6398;\n    float2 param_6 = _6402;\n    float2 param_7 = _6414 + float2(1.0, 0.0);\n    float2 param_8 = _6398;\n    float2 param_9 = _6402;\n    float2 param_10 = _6414 + float2(0.0, 1.0);\n    float2 param_11 = _6398;\n    float2 param_12 = _6402;\n    float2 param_13 = _6414 + float2(1.0);\n    float3 _6456 = float3(_6411.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6456), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6456), float3(_6411.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _700, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6475 = fast::max(_700.fa_tr_b.w - 1.0, 0.0);\n    float _6479 = fast::clamp(lod, 0.0, _6475);\n    int _6483 = int(floor(_6479));\n    int param = _6483;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _700, fa_shadow_smp, fa_screen_tex);\n    float _6493 = float(_6483);\n    float _6494 = _6479 - _6493;\n    bool _6496 = _6494 > 0.001000000047497451305389404296875;\n    bool _6503;\n    if (_6496)\n    {\n        _6503 = _6493 < _6475;\n    }\n    else\n    {\n        _6503 = _6496;\n    }\n    if (_6503)\n    {\n        int param_2 = _6483 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _700, fa_shadow_smp, fa_screen_tex), float3(_6494));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _700, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6529 = fa_env_brdf(param, param_1);\n    float3 _6553 = ((float3(1.0) - fast::clamp((f0 * _6529.x) + (float3(f90) * _6529.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6553;\n    float _6559 = fast::max(s.thickness, 0.0);\n    bool _6564 = _6559 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6564)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6559);\n    }\n    bool _6589 = _700.fa_tr_a.w > 1.5;\n    bool _6595;\n    if (_6589)\n    {\n        _6595 = _700.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6595 = _6589;\n    }\n    bool _6602;\n    if (!_6595)\n    {\n        _6602 = _700.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6602 = _6595;\n    }\n    if (_6602)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6617 = float4(fa_world_pos, 1.0);\n    float _6622 = dot(_700.fa_ct_vpw, _6617);\n    float2 uv0 = float2(0.5);\n    if (_6622 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6640 = float2(dot(_700.fa_ct_vpx, _6617), dot(_700.fa_ct_vpy, _6617)) / float2(_6622);\n        float _6648;\n        if (_700.fa_ct_a.y > 0.5)\n        {\n            _6648 = (_6640.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6648 = 0.5 - (_6640.y * 0.5);\n        }\n        uv0 = float2((_6640.x * 0.5) + 0.5, _6648);\n    }\n    if (_700.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6669 = fa_xm_size(param_2, _700);\n        float2 _6677 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6669);\n        if (fa_screen_tex.read(uint2(int2(_6677)), 0).w > 0.5)\n        {\n            int _6697 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6720 = abs(dx) > _6697;\n                    bool _6728;\n                    if (!_6720)\n                    {\n                        _6728 = abs(dy) > _6697;\n                    }\n                    else\n                    {\n                        _6728 = _6720;\n                    }\n                    if (_6728)\n                    {\n                        continue;\n                    }\n                    float4 _6749 = fa_screen_tex.read(uint2(int2(fast::clamp(_6677 + float2(float(dx), float(dy)), float2(0.0), _6669 - float2(1.0)))), 0);\n                    if (_6749.w > 0.5)\n                    {\n                        acc += _6749.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6553 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6564)\n    {\n        float4 _6797 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6559), 1.0);\n        float _6802 = dot(_700.fa_ct_vpw, _6797);\n        uv = float2(0.5);\n        if (_6802 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6819 = float2(dot(_700.fa_ct_vpx, _6797), dot(_700.fa_ct_vpy, _6797)) / float2(_6802);\n            float _6827;\n            if (_700.fa_ct_a.y > 0.5)\n            {\n                _6827 = (_6819.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6827 = 0.5 - (_6819.y * 0.5);\n            }\n            uv = float2((_6819.x * 0.5) + 0.5, _6827);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_700.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _700, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2362)\n{\n    if (_2362.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3321 = int(_2362.fa_shadow_cfg.x + 0.5);\n    float _3331 = dot(world - _2362.fa_shadow_eye.xyz, _2362.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3336 = _3321 > 0;\n    bool _3345;\n    if (_3336)\n    {\n        int param = _3321 - 1;\n        _3345 = _3331 <= fa_shadow_split_at(param, _2362);\n    }\n    else\n    {\n        _3345 = _3336;\n    }\n    if (_3345)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3351 = _3321 > 1;\n        bool _3358;\n        if (_3351)\n        {\n            _3358 = _3331 > _2362.fa_shadow_split.x;\n        }\n        else\n        {\n            _3358 = _3351;\n        }\n        if (_3358)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3364 = _3321 > 2;\n        bool _3371;\n        if (_3364)\n        {\n            _3371 = _3331 > _2362.fa_shadow_split.y;\n        }\n        else\n        {\n            _3371 = _3364;\n        }\n        if (_3371)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3377 = _3321 > 3;\n        bool _3384;\n        if (_3377)\n        {\n            _3384 = _3331 > _2362.fa_shadow_split.z;\n        }\n        else\n        {\n            _3384 = _3377;\n        }\n        if (_3384)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8132 = int2(frag) & int2(3);\n    int _8135 = _8132.x;\n    int _8138 = _8132.y;\n    int _8139 = _8138 & 1;\n    int _8152 = _8138 >> 1;\n    return (float((4 * ((2 * ((_8135 & 1) ^ _8139)) + _8139)) + ((2 * ((_8135 >> 1) ^ _8152)) + _8152)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _700, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8175 = _700.fa_retro.z > 0.5;\n    if (_8175)\n    {\n        float3 param = c;\n        float3 _8180 = fa_linear_to_srgb(param);\n        c = _8180;\n    }\n    float _8185 = exp2(_700.fa_retro.x) - 1.0;\n    float _8190;\n    if (_700.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8190 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8190 = 0.5;\n    }\n    c = floor((c * _8185) + float3(_8190)) / float3(_8185);\n    if (_8175)\n    {\n        float3 param_2 = c;\n        float3 _8216 = fa_srgb_to_linear(param_2);\n        c = _8216;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _700 [[buffer(1)]], constant fa_shadows& _2362 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    fa_inst_load();\n    float3 _10684 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _10684 = -_10684;\n    }\n    float2 param = in.fa_uv;\n    float2 _9954 = fa_retro_uv(param, _700, gl_FragCoord);\n    float3 _9964 = fast::normalize(_700.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _700, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _10684, in.fa_world_tangent, _9954, in.fa_vertex_color, _9964, short(gl_FrontFacing) };\n    Surface _9972 = fa_standard_surface(param_2, _700, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10715 = _9972.albedo;\n    float _10716 = _9972.alpha;\n    float3 _10717 = _9972.normal;\n    float _10718 = _9972.metallic;\n    float _10719 = _9972.roughness;\n    float _10720 = _9972.occlusion;\n    float3 _10721 = _9972.emission;\n    float _10722 = _9972.clearcoat;\n    float _10723 = _9972.clearcoat_roughness;\n    float3 _10724 = _9972.sheen_color;\n    float _10725 = _9972.sheen_roughness;\n    float _10726 = _9972.anisotropy;\n    float _10727 = _9972.anisotropy_rotation;\n    float _10728 = _9972.specular;\n    float _10729 = _9972.ior;\n    float3 _10730 = _9972.specular_color;\n    float _10731 = _9972.transmission;\n    float _10732 = _9972.thickness;\n    float3 _10733 = _9972.attenuation_color;\n    float _10734 = _9972.attenuation_distance;\n    float _10735 = _9972.hair;\n    float _10736 = _9972.hair_shift;\n    float _10737 = _9972.hair_secondary_shift;\n    float3 _10738 = _9972.hair_secondary_color;\n    float _10739 = _9972.hair_wrap;\n    float2 _10740 = _9972.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _10684, in.fa_world_tangent, _9954, in.fa_vertex_color, _9964, short(gl_FrontFacing) };\n    Surface param_4 = _9972;\n    surface(param_3, param_4);\n    _10715 = param_4.albedo;\n    _10716 = param_4.alpha;\n    _10717 = param_4.normal;\n    _10718 = param_4.metallic;\n    _10719 = param_4.roughness;\n    _10720 = param_4.occlusion;\n    _10721 = param_4.emission;\n    _10722 = param_4.clearcoat;\n    _10723 = param_4.clearcoat_roughness;\n    _10724 = param_4.sheen_color;\n    _10725 = param_4.sheen_roughness;\n    _10726 = param_4.anisotropy;\n    _10727 = param_4.anisotropy_rotation;\n    _10728 = param_4.specular;\n    _10729 = param_4.ior;\n    _10730 = param_4.specular_color;\n    _10731 = param_4.transmission;\n    _10732 = param_4.thickness;\n    _10733 = param_4.attenuation_color;\n    _10734 = param_4.attenuation_distance;\n    _10735 = param_4.hair;\n    _10736 = param_4.hair_shift;\n    _10737 = param_4.hair_secondary_shift;\n    _10738 = param_4.hair_secondary_color;\n    _10739 = param_4.hair_wrap;\n    _10740 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _10684;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _700, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10715 = param_7;\n    _10717 = param_8;\n    if (_700.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _10715, _10716, _10717, _10718, _10719, _10720, _10721, _10722, _10723, _10724, _10725, _10726, _10727, _10728, _10729, _10730, _10731, _10732, _10733, _10734, _10735, _10736, _10737, _10738, _10739, _10740 };\n        float3 param_10 = _10684;\n        fa_apply_weather(param_9, param_10, _700, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _10715 = param_9.albedo;\n        _10716 = param_9.alpha;\n        _10717 = param_9.normal;\n        _10718 = param_9.metallic;\n        _10719 = param_9.roughness;\n        _10720 = param_9.occlusion;\n        _10721 = param_9.emission;\n        _10722 = param_9.clearcoat;\n        _10723 = param_9.clearcoat_roughness;\n        _10724 = param_9.sheen_color;\n        _10725 = param_9.sheen_roughness;\n        _10726 = param_9.anisotropy;\n        _10727 = param_9.anisotropy_rotation;\n        _10728 = param_9.specular;\n        _10729 = param_9.ior;\n        _10730 = param_9.specular_color;\n        _10731 = param_9.transmission;\n        _10732 = param_9.thickness;\n        _10733 = param_9.attenuation_color;\n        _10734 = param_9.attenuation_distance;\n        _10735 = param_9.hair;\n        _10736 = param_9.hair_shift;\n        _10737 = param_9.hair_secondary_shift;\n        _10738 = param_9.hair_secondary_color;\n        _10739 = param_9.hair_wrap;\n        _10740 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_700.fa_emissive.w > 0.5)\n    {\n        result = _10715;\n    }\n    else\n    {\n        float3 _10024 = fast::normalize(_10717);\n        float _10031 = fast::clamp(_10718, 0.0, 1.0);\n        float _10035 = fast::clamp(_10719, 0.0500000007450580596923828125, 1.0);\n        float _10039 = _10035 * _10035;\n        float _10043 = _10039 * _10039;\n        float _10048 = fast::max(dot(_10024, _9964), 9.9999997473787516355514526367188e-05);\n        float _10054 = 1.0 - _10031;\n        float _10055 = fast::clamp(_10731, 0.0, 1.0) * _10054;\n        float3 _10064 = (_10715 * _10054) * (1.0 - _10055);\n        float3 _10071 = mix(float3(0.039999999105930328369140625), _10715, float3(_10031));\n        float3 f0 = _10071;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _10684, in.fa_world_tangent, _9954, in.fa_vertex_color, _9964, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _10715, _10716, _10717, _10718, _10719, _10720, _10721, _10722, _10723, _10724, _10725, _10726, _10727, _10728, _10729, _10730, _10731, _10732, _10733, _10734, _10735, _10736, _10737, _10738, _10739, _10740 };\n        float3 param_13 = _10024;\n        float3 param_14 = _9964;\n        float param_15 = _10031;\n        float param_16 = _10035;\n        float3 param_17 = _10071;\n        FaLayers _10087 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10024;\n        float3 lit = (fa_indirect_diffuse(param_18, _700, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10064) * _10720;\n        if (_10087.on)\n        {\n            lit *= _10087.base_scale;\n        }\n        int _10109 = fa_cl_ndir + fa_cl_local;\n        float _10174;\n        for (int ln = 0; ln < _10109; ln++)\n        {\n            int param_19 = ln;\n            int _10122 = fa_cl_light(param_19, _700, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _10122;\n            if (fa_baked_keep(param_20, _700, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _10122;\n            float3 param_22 = in.fa_world_pos;\n            float3 param_23 = _10684;\n            LightSample _10138 = fa_light_shadowed(param_21, param_22, param_23, fa_rt_slope, _700, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2362, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _10146 = fast::max(dot(_10024, _10138.direction), 0.0);\n            float _10152 = _10138.attenuation * _10138.shadow;\n            float3 _10157 = fast::normalize(_10138.direction + _9964);\n            float _10162 = fast::max(dot(_10024, _10157), 0.0);\n            float _10167 = fast::max(dot(_9964, _10157), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10087.on)\n                {\n                    _10174 = _10087.f90;\n                }\n                else\n                {\n                    _10174 = 1.0;\n                }\n                int param_24 = _10122;\n                float3 param_25 = in.fa_world_pos;\n                float3 param_26 = _10024;\n                float3 param_27 = _9964;\n                float3 param_28 = _10064;\n                float3 param_29 = f0;\n                float param_30 = _10174;\n                float param_31 = _10035;\n                float param_32 = _10048;\n                float param_33 = _10152;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33, _700, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_10087.on)\n                {\n                    FaLayers param_34 = _10087;\n                    float3 param_35 = area;\n                    int param_36 = _10122;\n                    float3 param_37 = _10024;\n                    float3 param_38 = _9964;\n                    float3 param_39 = _10138.direction;\n                    float param_40 = _10048;\n                    float param_41 = _10152;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, _700, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10087.on)\n                {\n                    FaLayers param_42 = _10087;\n                    float3 param_43 = _10064;\n                    float3 param_44 = f0;\n                    float3 param_45 = _10024;\n                    float3 param_46 = _9964;\n                    float3 param_47 = _10138.direction;\n                    float3 param_48 = _10157;\n                    float param_49 = _10146;\n                    float param_50 = _10048;\n                    float param_51 = _10162;\n                    float param_52 = _10167;\n                    float param_53 = _10039;\n                    float param_54 = _10043;\n                    int param_55 = _10122;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55, _700, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10152));\n                }\n                else\n                {\n                    float _10276 = ((_10162 * _10162) * (_10043 - 1.0)) + 1.0;\n                    int param_56 = _10122;\n                    lit += (((_10064 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10167, 5.0))) * (((_10043 / ((3.1415927410125732421875 * _10276) * _10276)) * (0.5 / fast::max(mix((2.0 * _10146) * _10048, _10146 + _10048, _10039), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10146))) * (fa_light_rgb(param_56, _700, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10146 * _10152));\n                }\n            }\n        }\n        FaLayers param_57 = _10087;\n        float3 param_58 = _10024;\n        float3 param_59 = _9964;\n        float3 param_60 = f0;\n        float param_61 = _10035;\n        float param_62 = _10720;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62, _700, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_10055 > 0.0)\n        {\n            float _10355;\n            if (_10087.on)\n            {\n                _10355 = _10087.f90;\n            }\n            else\n            {\n                _10355 = 1.0;\n            }\n            float _10363;\n            if (_10087.on)\n            {\n                _10363 = _10087.base_scale;\n            }\n            else\n            {\n                _10363 = 1.0;\n            }\n            Surface param_63 = Surface{ _10715, _10716, _10717, _10718, _10719, _10720, _10721, _10722, _10723, _10724, _10725, _10726, _10727, _10728, _10729, _10730, _10731, _10732, _10733, _10734, _10735, _10736, _10737, _10738, _10739, _10740 };\n            float3 param_64 = _10024;\n            float3 param_65 = _9964;\n            float param_66 = _10035;\n            float3 param_67 = f0;\n            float param_68 = _10355;\n            float param_69 = _10363;\n            float param_70 = _10055;\n            float param_71 = fa_tr_blend;\n            float3 _10387 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71, _700, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_71;\n            lit += _10387;\n        }\n        result = lit;\n    }\n    float3 _10394 = result;\n    float3 _10395 = _10394 + _10721;\n    result = _10395;\n    float3 param_72 = _10395;\n    float3 param_73 = in.fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73, _2362);\n    bool _10404 = _700.fa_fog.w > 0.0;\n    bool _10411;\n    if (!_10404)\n    {\n        _10411 = _700.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10411 = _10404;\n    }\n    if (_10411)\n    {\n        float3 _10420 = in.fa_world_pos - _700.fa_camera_pos.xyz;\n        float _10426 = dot(_10420, _700.fa_fog_c.xyz);\n        bool _10430 = _700.fa_fog_c.w > 0.5;\n        float _10431;\n        if (_10430)\n        {\n            _10431 = _10426;\n        }\n        else\n        {\n            _10431 = length(_10420);\n        }\n        float _10443 = _10431 - _700.fa_fog_b.x;\n        if (_10443 > 0.0)\n        {\n            float _10452 = _700.fa_fog.w * _10443;\n            float tau = _10452 * _10452;\n            if (_700.fa_fog_b.y > 0.0)\n            {\n                float _10468;\n                if (_10430)\n                {\n                    _10468 = in.fa_world_pos.y - (_700.fa_fog_c.y * _10426);\n                }\n                else\n                {\n                    _10468 = _700.fa_camera_pos.y;\n                }\n                float _10489 = mix(_10468, in.fa_world_pos.y, fast::clamp(_700.fa_fog_b.x / _10431, 0.0, 1.0));\n                float _10493 = in.fa_world_pos.y - _10489;\n                float _10498 = _10489 - _700.fa_fog_b.z;\n                float _10503 = in.fa_world_pos.y - _700.fa_fog_b.z;\n                bool _10506 = _10498 <= 0.0;\n                bool _10507 = !_10506;\n                bool _10513;\n                if (_10507)\n                {\n                    _10513 = _700.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10513 = _10506;\n                }\n                float _10514;\n                if (_10513)\n                {\n                    _10514 = _700.fa_fog_b.y;\n                }\n                else\n                {\n                    _10514 = _700.fa_fog_b.y * exp(-fast::min(_700.fa_fog_b.w * _10498, 80.0));\n                }\n                bool _10541;\n                if (_10507)\n                {\n                    _10541 = _700.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10541 = _10506;\n                }\n                float _10542;\n                if (_10541)\n                {\n                    _10542 = _700.fa_fog_b.y * _10498;\n                }\n                else\n                {\n                    _10542 = (_700.fa_fog_b.y * (1.0 - exp(-fast::min(_700.fa_fog_b.w * _10498, 80.0)))) / _700.fa_fog_b.w;\n                }\n                bool _10567 = _10503 <= 0.0;\n                bool _10574;\n                if (!_10567)\n                {\n                    _10574 = _700.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10574 = _10567;\n                }\n                float _10575;\n                if (_10574)\n                {\n                    _10575 = _700.fa_fog_b.y * _10503;\n                }\n                else\n                {\n                    _10575 = (_700.fa_fog_b.y * (1.0 - exp(-fast::min(_700.fa_fog_b.w * _10503, 80.0)))) / _700.fa_fog_b.w;\n                }\n                float _10602;\n                if (abs(_10493) < 0.001000000047497451305389404296875)\n                {\n                    _10602 = _10514;\n                }\n                else\n                {\n                    _10602 = (_10575 - _10542) / _10493;\n                }\n                tau += (_10443 * fast::max(_10602, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_700.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10431 - _700.fa_retro_b.x) / fast::max(_700.fa_retro_b.y - _700.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _700.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10655 = 1.0 - fa_tr_blend;\n        result /= float3(_10655);\n        _10716 *= _10655;\n    }\n    if (_700.fa_retro.x > 0.0)\n    {\n        float3 param_74 = result;\n        float3 _10672 = fa_retro_depth(param_74, _700, gl_FragCoord);\n        result = _10672;\n    }\n    out.fa_frag_color = float4(result, _10716);\n    return out;\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_62",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2362",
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
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 11,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _340, thread uint& gl_VertexIndex)\n{\n    int _343 = int(_340.fa_skin_info.y);\n    if (_343 < 0)\n    {\n        return;\n    }\n    int param = _343;\n    float4 _352 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _358 = min(int(_352.x), 64);\n    int _362 = int(_352.y);\n    int _367 = max(int(_352.z), 1);\n    int _371 = int(_352.w);\n    int _374 = _371 & 1;\n    int _375 = 1 + _374;\n    int _379 = _375 + ((_371 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _362)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _419;\n    for (int i = 0; i < _358; i++)\n    {\n        int param_1 = (_343 + 1) + (i >> 1);\n        float4 _414 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _419 = _414.xy;\n        }\n        else\n        {\n            _419 = _414.zw;\n        }\n        int _437 = ((int(_419.x) * _362) + int(gl_VertexIndex)) * _379;\n        int param_2 = _437;\n        int param_3 = _367;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _419.y);\n        if (shading)\n        {\n            if (_374 != 0)\n            {\n                int param_4 = _437 + 1;\n                int param_5 = _367;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _419.y);\n            }\n            if ((_371 & 2) != 0)\n            {\n                int param_6 = _437 + _375;\n                int param_7 = _367;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _419.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _496 = tangent;\n    float3 _498 = _496.xyz + dt;\n    tangent.x = _498.x;\n    tangent.y = _498.y;\n    tangent.z = _498.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _340, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _340, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _87)\n{\n    float3 _226 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _226) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_226 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * _87.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _87)\n{\n    bool _95 = _87.fa_retro.x > 0.0;\n    bool _102;\n    if (_95)\n    {\n        _102 = p.w > 0.0;\n    }\n    else\n    {\n        _102 = _95;\n    }\n    if (_102)\n    {\n        float2 _116 = float2(_87.fa_retro.x * _87.fa_retro.y, _87.fa_retro.x) * 0.5;\n        float4 _117 = p;\n        float _120 = p.w;\n        float _131 = p.w;\n        float2 _132 = (floor(((_117.xy / float2(_120)) * _116) + float2(0.5)) / _116) * _131;\n        p.x = _132.x;\n        p.y = _132.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _87)\n{\n    float2 _144;\n    if (_87.fa_retro.z > 0.5)\n    {\n        _144 = uv * p.w;\n    }\n    else\n    {\n        _144 = uv;\n    }\n    return _144;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _87, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _530 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _87);\n    float2 _706 = _530.uv;\n    VertexData param_6 = _530;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _706 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _87.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _563 = fa_retro_snap(param_7, _87);\n    float2 param_8 = _706;\n    float4 param_9 = _563;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _87);\n    gl_Position = _563;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _87 [[buffer(0)]], constant fa_skin& _340 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _340, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _87, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3((in.fa_attr_uv1 * _87.fa_lm_so.xy) + _87.fa_lm_so.zw, float(_87.fa_lm_so.x > 0.0));\n    return out;\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_87",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_340",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2362",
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
    "mesh_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _154 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_154 >> 16) & 255), float((_154 >> 8) & 255), float(_154 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _321)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_321.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _350 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _350;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _350 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _350 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _74)\n{\n    float3 _213 = cross(model[1].xyz, model[2].xyz);\n    float _217 = (dot(model[0].xyz, _213) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_213 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _217, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _217), texcoord0 * _74.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _74)\n{\n    bool _82 = _74.fa_retro.x > 0.0;\n    bool _89;\n    if (_82)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _82;\n    }\n    if (_89)\n    {\n        float2 _103 = float2(_74.fa_retro.x * _74.fa_retro.y, _74.fa_retro.x) * 0.5;\n        float4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        float2 _119 = (floor(((_104.xy / float2(_107)) * _103) + float2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _74)\n{\n    float2 _131;\n    if (_74.fa_retro.z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _74, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _444 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _74);\n    float2 _601 = _444.uv;\n    VertexData param_6 = _444;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _601 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _74.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _477 = fa_retro_snap(param_7, _74);\n    float2 param_8 = _601;\n    float4 param_9 = _477;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _74);\n    gl_Position = _477;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _74 [[buffer(0)]], constant fa_skin& _321 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _563 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _321);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _563;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _74, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_74",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_321",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2362",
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _340, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _468 = int(_340.fa_skin_info.y);\n    if (_468 < 0)\n    {\n        return;\n    }\n    int param = _468;\n    float4 _477 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _483 = min(int(_477.x), 64);\n    int _487 = int(_477.y);\n    int _492 = max(int(_477.z), 1);\n    int _496 = int(_477.w);\n    int _499 = _496 & 1;\n    int _500 = 1 + _499;\n    int _504 = _500 + ((_496 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _487)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _544;\n    for (int i = 0; i < _483; i++)\n    {\n        int param_1 = (_468 + 1) + (i >> 1);\n        float4 _539 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _544 = _539.xy;\n        }\n        else\n        {\n            _544 = _539.zw;\n        }\n        int _562 = ((int(_544.x) * _487) + int(gl_VertexIndex)) * _504;\n        int param_2 = _562;\n        int param_3 = _492;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _544.y);\n        if (shading)\n        {\n            if (_499 != 0)\n            {\n                int param_4 = _562 + 1;\n                int param_5 = _492;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _544.y);\n            }\n            if ((_496 & 2) != 0)\n            {\n                int param_6 = _562 + _500;\n                int param_7 = _492;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _544.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _621 = tangent;\n    float3 _623 = _621.xyz + dt;\n    tangent.x = _623.x;\n    tangent.y = _623.y;\n    tangent.z = _623.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _340, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _340, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _340)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_340.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _369 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _369;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _369 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _369 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _232 = cross(model[1].xyz, model[2].xyz);\n    float _236 = (dot(model[0].xyz, _232) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_232 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _236, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _236), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _101 = _93.fa_retro.x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / float2(_126)) * _122) + float2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _150;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float2 _827 = _655.uv;\n    VertexData param_6 = _655;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _827 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _93.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _688 = fa_retro_snap(param_7, _93);\n    float2 param_8 = _827;\n    float4 param_9 = _688;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _93);\n    gl_Position = _688;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _340 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _340, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _794 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _340);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _794;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _93, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_93",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_340",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_700",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2362",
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
    "prepass": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _80)\n{\n    return _80.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _80)\n{\n    float3 _224 = cross(model[1].xyz, model[2].xyz);\n    float _228 = (dot(model[0].xyz, _224) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_224 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _228, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _228), texcoord0 * _80.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _80)\n{\n    bool _88 = _80.fa_retro.x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        float2 _109 = float2(_80.fa_retro.x * _80.fa_retro.y, _80.fa_retro.x) * 0.5;\n        float4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        float2 _125 = (floor(((_110.xy / float2(_113)) * _109) + float2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _80)\n{\n    float2 _137;\n    if (_80.fa_retro.z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _80, thread float4& vertex_color1, thread float2& vertex_uv1, constant fa_vel_params& _354, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _358;\n    if (has_prev)\n    {\n        _358 = _354.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _358 = has_prev;\n    }\n    fa_vtime = fa_time_now(_80);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _80);\n    float2 _626 = _373.uv;\n    VertexData param_6 = _373;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _626 = param_6.uv;\n    float4 _388 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _80.fa_view_proj * _388;\n    float4 _409 = fa_retro_snap(param_7, _80);\n    float2 param_8 = _626;\n    float4 param_9 = _409;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _80);\n    fa_pre_depth = -(_80.fa_light_vp * _388).z;\n    fa_pre_r0 = float3(_80.fa_light_vp[0].x, _80.fa_light_vp[1].x, _80.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_80.fa_light_vp[0].y, _80.fa_light_vp[1].y, _80.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_80.fa_light_vp[0].z, _80.fa_light_vp[1].z, _80.fa_light_vp[2].z);\n    gl_Position = _409;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_358)\n    {\n        fa_vtime.x = _354.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _80);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_354.fa_vel_vp * _388).xyw);\n        fa_vel_prev = float3((_354.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _80 [[buffer(0)]], constant fa_vel_params& _354 [[buffer(2)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _80, vertex_color1, vertex_uv1, _354, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _208, thread float4& gl_FragCoord)\n{\n    float2 _214;\n    if (_208.fa_retro_b.z > 0.5)\n    {\n        _214 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _214 = uv;\n    }\n    return _214;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _61;\n    if (bool(i.front_facing))\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = fast::normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = fast::normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (bool(i.front_facing))\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _208, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_208.fa_env_horizon.w));\n    float param = _208.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _266 = fa_tex_fix(param_2, param_3);\n    float4 _946 = base_t;\n    _946.x = _266.x;\n    _946.y = _266.y;\n    _946.z = _266.z;\n    base_t = _946;\n    float4 _281 = (_946 * _208.fa_base_color) * i.vertex_color;\n    float3 _889 = i.world_normal;\n    float2 _912 = float2(0.0);\n    if (_208.fa_maps.z > 0.5)\n    {\n        float param_4 = _208.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_208.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _320 = fa_tex_fix(param_6, param_7);\n        float3 m = (_320 * 2.0) - float3(1.0);\n        bool _327 = _208.fa_layers_f.w > 0.5;\n        bool _334;\n        if (_327)\n        {\n            _334 = _208.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _334 = _327;\n        }\n        if (_334)\n        {\n            _912 = m.xy;\n        }\n        else\n        {\n            float3 _343 = m;\n            float2 _345 = _343.xy * _208.fa_maps.x;\n            float3 _954 = _343;\n            _954.x = _345.x;\n            _954.y = _345.y;\n            m = _954;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _954;\n            _889 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_208.fa_env_horizon.w));\n    float param_10 = _208.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _376 = fa_tex_fix(param_12, param_13);\n    float4 _957 = mrt;\n    _957.x = _376.x;\n    _957.y = _376.y;\n    _957.z = _376.z;\n    mrt = _957;\n    float4 _408 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_208.fa_env_horizon.w));\n    float param_14 = _208.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _408.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _420 = fa_tex_fix(param_16, param_17);\n    float param_18 = _208.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_208.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _452 = fa_tex_fix(param_20, param_21);\n    float _894 = _208.fa_layers_a.x;\n    float _895 = _208.fa_layers_a.y;\n    float _898 = _208.fa_layers_a.z;\n    float _897 = _208.fa_layers_b.w;\n    float _900 = _208.fa_layers_c.x;\n    if (_208.fa_layers_c.z > 0.5)\n    {\n        if (mod(_208.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _894 *= _420.y;\n            _895 *= _420.z;\n            _897 *= _408.w;\n        }\n        if (_208.fa_layers_c.z > 1.5)\n        {\n            _898 *= mrt.x;\n            _900 *= mrt.w;\n        }\n    }\n    return Surface{ _281.xyz, _281.w, _889, fast::clamp(_208.fa_pbr.x * _376.z, 0.0, 1.0), fast::clamp(_208.fa_pbr.y * _376.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_208.fa_maps.y * (_420.x - 1.0)), _208.fa_emissive.xyz + (_208.fa_model_emissive.xyz * _452), _894, _895, _208.fa_layers_b.xyz, _897, _898, _208.fa_layers_a.w, _900, _208.fa_layers_c.y, _208.fa_layers_d.xyz, _208.fa_tr_a.x, _208.fa_tr_a.y, _208.fa_tr_b.xyz, _208.fa_tr_a.z, _208.fa_layers_e.x, _208.fa_layers_e.y, _208.fa_layers_e.z, _208.fa_layers_f.xyz, _208.fa_layers_e.w, _912 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _208 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    fa_inst_load();\n    float3 _760 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _760 = -_760;\n    }\n    float2 param = in.fa_uv;\n    float2 _612 = fa_retro_uv(param, _208, gl_FragCoord);\n    float3 _622 = fast::normalize(_208.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _760, in.fa_world_tangent, _612, in.fa_vertex_color, _622, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _760, in.fa_world_tangent, _612, in.fa_vertex_color, _622, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _208, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _637 = fast::normalize(param_3.normal);\n    float3 _652 = fast::normalize(float3(dot(in.fa_pre_r0, _637), dot(in.fa_pre_r1, _637), dot(in.fa_pre_r2, _637)));\n    float _664 = _652.z;\n    float2 e = _652.xy / float2((abs(_652.x) + abs(_652.y)) + abs(_664));\n    if (_664 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _707 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _714;\n    if (_707)\n    {\n        _714 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _714 = _707;\n    }\n    if (_714)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_80",
            "msl_buffer_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_354",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_208",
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
          }
        ],
        "samplers": [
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _365, thread uint& gl_VertexIndex)\n{\n    int _368 = int(_365.fa_skin_info.y);\n    if (_368 < 0)\n    {\n        return;\n    }\n    int param = _368;\n    float4 _377 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _383 = min(int(_377.x), 64);\n    int _387 = int(_377.y);\n    int _392 = max(int(_377.z), 1);\n    int _396 = int(_377.w);\n    int _399 = _396 & 1;\n    int _400 = 1 + _399;\n    int _404 = _400 + ((_396 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _387)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _444;\n    for (int i = 0; i < _383; i++)\n    {\n        int param_1 = (_368 + 1) + (i >> 1);\n        float4 _439 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _444 = _439.xy;\n        }\n        else\n        {\n            _444 = _439.zw;\n        }\n        int _462 = ((int(_444.x) * _387) + int(gl_VertexIndex)) * _404;\n        int param_2 = _462;\n        int param_3 = _392;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _444.y);\n        if (shading)\n        {\n            if (_399 != 0)\n            {\n                int param_4 = _462 + 1;\n                int param_5 = _392;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _444.y);\n            }\n            if ((_396 & 2) != 0)\n            {\n                int param_6 = _462 + _400;\n                int param_7 = _392;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _444.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _521 = tangent;\n    float3 _523 = _521.xyz + dt;\n    tangent.x = _523.x;\n    tangent.y = _523.y;\n    tangent.z = _523.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _365, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _365, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _110)\n{\n    return _110.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _110)\n{\n    float3 _252 = cross(model[1].xyz, model[2].xyz);\n    float _256 = (dot(model[0].xyz, _252) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_252 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _256, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _256), texcoord0 * _110.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _110)\n{\n    bool _117 = _110.fa_retro.x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        float2 _138 = float2(_110.fa_retro.x * _110.fa_retro.y, _110.fa_retro.x) * 0.5;\n        float4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        float2 _154 = (floor(((_139.xy / float2(_142)) * _138) + float2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _110)\n{\n    float2 _166;\n    if (_110.fa_retro.z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _550 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _555 = min(int(_550.x), 64);\n    int _559 = int(_550.y);\n    int _564 = max(int(_550.z), 1);\n    int _568 = int(_550.w);\n    int _576 = (1 + (_568 & 1)) + ((_568 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _559)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _607;\n    for (int i = 0; i < _555; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _602 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _607 = _602.xy;\n        }\n        else\n        {\n            _607 = _602.zw;\n        }\n        int param_2 = ((int(_607.x) * _559) + int(gl_VertexIndex)) * _576;\n        int param_3 = _564;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _607.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _365, thread uint& gl_VertexIndex)\n{\n    int _643 = int(_365.fa_skin_info.z);\n    if (_643 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _643;\n    int param_1 = int(_365.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _365, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, fa_morph_tex, _365, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _110, thread float4& vertex_color1, thread float2& vertex_uv1, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _365, thread uint& gl_VertexIndex, constant fa_vel_params& _749, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _753;\n    if (has_prev)\n    {\n        _753 = _749.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _753 = has_prev;\n    }\n    fa_vtime = fa_time_now(_110);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _768 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _110);\n    float2 _1037 = _768.uv;\n    VertexData param_6 = _768;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _1037 = param_6.uv;\n    float4 _783 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _110.fa_view_proj * _783;\n    float4 _804 = fa_retro_snap(param_7, _110);\n    float2 param_8 = _1037;\n    float4 param_9 = _804;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _110);\n    fa_pre_depth = -(_110.fa_light_vp * _783).z;\n    fa_pre_r0 = float3(_110.fa_light_vp[0].x, _110.fa_light_vp[1].x, _110.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_110.fa_light_vp[0].y, _110.fa_light_vp[1].y, _110.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_110.fa_light_vp[0].z, _110.fa_light_vp[1].z, _110.fa_light_vp[2].z);\n    gl_Position = _804;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_753)\n    {\n        fa_vtime.x = _749.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, fa_morph_tex, _365, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _110);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_749.fa_vel_vp * _783).xyw);\n        fa_vel_prev = float3((_749.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _110 [[buffer(0)]], constant fa_vel_params& _749 [[buffer(2)]], constant fa_skin& _365 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _365, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _110, vertex_color1, vertex_uv1, fa_pal_tex, fa_pal_smp, fa_morph_tex, _365, gl_VertexIndex, _749, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_365",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_749",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_208",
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _349)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_349.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _377 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _377;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _377 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _377 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _100)\n{\n    return _100.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _100)\n{\n    float3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _246 = (dot(model[0].xyz, _242) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _246, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _246), texcoord0 * _100.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _100)\n{\n    bool _107 = _100.fa_retro.x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_100.fa_retro.x * _100.fa_retro.y, _100.fa_retro.x) * 0.5;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / float2(_132)) * _128) + float2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _100)\n{\n    float2 _156;\n    if (_100.fa_retro.z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _349, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_349.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _497 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _497;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _497 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _497 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _349, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _831 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _349, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _831;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _100, thread float4& vertex_color1, thread float2& vertex_uv1, sampler fa_pal_smp, constant fa_skin& _349, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _635, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _639;\n    if (has_prev)\n    {\n        _639 = _635.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _639 = has_prev;\n    }\n    fa_vtime = fa_time_now(_100);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _654 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _100);\n    float2 _932 = _654.uv;\n    VertexData param_6 = _654;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _932 = param_6.uv;\n    float4 _669 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _100.fa_view_proj * _669;\n    float4 _690 = fa_retro_snap(param_7, _100);\n    float2 param_8 = _932;\n    float4 param_9 = _690;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _100);\n    fa_pre_depth = -(_100.fa_light_vp * _669).z;\n    fa_pre_r0 = float3(_100.fa_light_vp[0].x, _100.fa_light_vp[1].x, _100.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_100.fa_light_vp[0].y, _100.fa_light_vp[1].y, _100.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_100.fa_light_vp[0].z, _100.fa_light_vp[1].z, _100.fa_light_vp[2].z);\n    gl_Position = _690;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_639)\n    {\n        fa_vtime.x = _635.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _349, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _100);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_635.fa_vel_vp * _669).xyw);\n        fa_vel_prev = float3((_635.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _100 [[buffer(0)]], constant fa_vel_params& _635 [[buffer(2)]], constant fa_skin& _349 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _891 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _349);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _891;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _100, vertex_color1, vertex_uv1, fa_pal_smp, _349, fa_prev_pal_tex, _635, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 15,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_100",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_349",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_635",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_208",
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _203 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_203 >> 16) & 255), float((_203 >> 8) & 255), float(_203 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _620 = int(_373.fa_skin_info.y);\n    if (_620 < 0)\n    {\n        return;\n    }\n    int param = _620;\n    float4 _629 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _635 = min(int(_629.x), 64);\n    int _639 = int(_629.y);\n    int _644 = max(int(_629.z), 1);\n    int _648 = int(_629.w);\n    int _651 = _648 & 1;\n    int _652 = 1 + _651;\n    int _656 = _652 + ((_648 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _639)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _696;\n    for (int i = 0; i < _635; i++)\n    {\n        int param_1 = (_620 + 1) + (i >> 1);\n        float4 _691 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _696 = _691.xy;\n        }\n        else\n        {\n            _696 = _691.zw;\n        }\n        int _714 = ((int(_696.x) * _639) + int(gl_VertexIndex)) * _656;\n        int param_2 = _714;\n        int param_3 = _644;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _696.y);\n        if (shading)\n        {\n            if (_651 != 0)\n            {\n                int param_4 = _714 + 1;\n                int param_5 = _644;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _696.y);\n            }\n            if ((_648 & 2) != 0)\n            {\n                int param_6 = _714 + _652;\n                int param_7 = _644;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _696.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _773 = tangent;\n    float3 _775 = _773.xyz + dt;\n    tangent.x = _775.x;\n    tangent.y = _775.y;\n    tangent.z = _775.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _373, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_373.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _401 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _401;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _401 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _401 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _124)\n{\n    return _124.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _124)\n{\n    float3 _266 = cross(model[1].xyz, model[2].xyz);\n    float _270 = (dot(model[0].xyz, _266) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_266 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _270, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _270), texcoord0 * _124.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _124)\n{\n    bool _131 = _124.fa_retro.x > 0.0;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        float2 _152 = float2(_124.fa_retro.x * _124.fa_retro.y, _124.fa_retro.x) * 0.5;\n        float4 _153 = p;\n        float _156 = p.w;\n        float _167 = p.w;\n        float2 _168 = (floor(((_153.xy / float2(_156)) * _152) + float2(0.5)) / _152) * _167;\n        p.x = _168.x;\n        p.y = _168.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _124)\n{\n    float2 _180;\n    if (_124.fa_retro.z > 0.5)\n    {\n        _180 = uv * p.w;\n    }\n    else\n    {\n        _180 = uv;\n    }\n    return _180;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_373.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _521 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _521;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _521 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _521 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _802 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _807 = min(int(_802.x), 64);\n    int _811 = int(_802.y);\n    int _816 = max(int(_802.z), 1);\n    int _820 = int(_802.w);\n    int _828 = (1 + (_820 & 1)) + ((_820 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _811)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _859;\n    for (int i = 0; i < _807; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _854 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _859 = _854.xy;\n        }\n        else\n        {\n            _859 = _854.zw;\n        }\n        int param_2 = ((int(_859.x) * _811) + int(gl_VertexIndex)) * _828;\n        int param_3 = _816;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _859.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _895 = int(_373.fa_skin_info.z);\n    if (_895 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _895;\n    int param_1 = int(_373.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1191 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _373, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1191) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, _373, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _124, thread float4& vertex_color1, thread float2& vertex_uv1, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _996, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1000;\n    if (has_prev)\n    {\n        _1000 = _996.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1000 = has_prev;\n    }\n    fa_vtime = fa_time_now(_124);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1015 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _124);\n    float2 _1310 = _1015.uv;\n    VertexData param_6 = _1015;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _1310 = param_6.uv;\n    float4 _1030 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _124.fa_view_proj * _1030;\n    float4 _1051 = fa_retro_snap(param_7, _124);\n    float2 param_8 = _1310;\n    float4 param_9 = _1051;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _124);\n    fa_pre_depth = -(_124.fa_light_vp * _1030).z;\n    fa_pre_r0 = float3(_124.fa_light_vp[0].x, _124.fa_light_vp[1].x, _124.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_124.fa_light_vp[0].y, _124.fa_light_vp[1].y, _124.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_124.fa_light_vp[0].z, _124.fa_light_vp[1].z, _124.fa_light_vp[2].z);\n    gl_Position = _1051;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1000)\n    {\n        fa_vtime.x = _996.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, _373, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _124);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_996.fa_vel_vp * _1030).xyw);\n        fa_vel_prev = float3((_996.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _124 [[buffer(0)]], constant fa_vel_params& _996 [[buffer(2)]], constant fa_skin& _373 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _373, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1273 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _373);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1273;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _124, vertex_color1, vertex_uv1, fa_pal_tex, fa_pal_smp, _373, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _996, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "type": "vec2",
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
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 15,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_124",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_373",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_996",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_208",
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _175)\n{\n    float3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * _175.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _175 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _175);\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    out.gl_Position = _175.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
      "fs": "#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nfragment main0_out main0(float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    out.fa_frag_color = float4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec2",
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
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_175",
            "msl_buffer_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _79 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_79 >> 16) & 255), float((_79 >> 8) & 255), float(_79 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _262, thread uint& gl_VertexIndex)\n{\n    int _266 = int(_262.fa_skin_info.y);\n    if (_266 < 0)\n    {\n        return;\n    }\n    int param = _266;\n    float4 _275 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _281 = min(int(_275.x), 64);\n    int _285 = int(_275.y);\n    int _290 = max(int(_275.z), 1);\n    int _294 = int(_275.w);\n    int _297 = _294 & 1;\n    int _298 = 1 + _297;\n    int _302 = _298 + ((_294 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _285)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _342;\n    for (int i = 0; i < _281; i++)\n    {\n        int param_1 = (_266 + 1) + (i >> 1);\n        float4 _337 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _342 = _337.xy;\n        }\n        else\n        {\n            _342 = _337.zw;\n        }\n        int _360 = ((int(_342.x) * _285) + int(gl_VertexIndex)) * _302;\n        int param_2 = _360;\n        int param_3 = _290;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _342.y);\n        if (shading)\n        {\n            if (_297 != 0)\n            {\n                int param_4 = _360 + 1;\n                int param_5 = _290;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _342.y);\n            }\n            if ((_294 & 2) != 0)\n            {\n                int param_6 = _360 + _298;\n                int param_7 = _290;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _342.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _419 = tangent;\n    float3 _421 = _419.xyz + dt;\n    tangent.x = _421.x;\n    tangent.y = _421.y;\n    tangent.z = _421.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _262, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _262, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _198)\n{\n    float3 _138 = cross(model[1].xyz, model[2].xyz);\n    float _143 = (dot(model[0].xyz, _138) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_138 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _143, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _143), texcoord0 * _198.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _198 [[buffer(0)]], constant fa_skin& _262 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 p = in.fa_position;\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _262, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _198);\n    vertex0(param_9, vertex_color1, vertex_uv1);\n    out.gl_Position = _198.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 6,
            "type": "vec2",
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
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_198",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_262",
            "msl_buffer_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _243)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_243.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _273 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _273;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _273 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _273 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _66 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_66 >> 16) & 255), float((_66 >> 8) & 255), float(_66 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _185)\n{\n    float3 _125 = cross(model[1].xyz, model[2].xyz);\n    float _130 = (dot(model[0].xyz, _125) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_125 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _130, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _130), texcoord0 * _185.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _185 [[buffer(0)]], constant fa_skin& _243 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _425 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _243);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _425;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _185);\n    vertex0(param_9, vertex_color1, vertex_uv1);\n    out.gl_Position = _185.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec2",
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
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_185",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_243",
            "msl_buffer_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _262)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_262.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _292 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _292;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _292 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _292 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _262, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _391 = int(_262.fa_skin_info.y);\n    if (_391 < 0)\n    {\n        return;\n    }\n    int param = _391;\n    float4 _400 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _406 = min(int(_400.x), 64);\n    int _410 = int(_400.y);\n    int _415 = max(int(_400.z), 1);\n    int _419 = int(_400.w);\n    int _422 = _419 & 1;\n    int _423 = 1 + _422;\n    int _427 = _423 + ((_419 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _410)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _467;\n    for (int i = 0; i < _406; i++)\n    {\n        int param_1 = (_391 + 1) + (i >> 1);\n        float4 _462 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _410) + int(gl_VertexIndex)) * _427;\n        int param_2 = _485;\n        int param_3 = _415;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _467.y);\n        if (shading)\n        {\n            if (_422 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _415;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _467.y);\n            }\n            if ((_419 & 2) != 0)\n            {\n                int param_6 = _485 + _423;\n                int param_7 = _415;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _544 = tangent;\n    float3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _262, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _262, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _204)\n{\n    float3 _144 = cross(model[1].xyz, model[2].xyz);\n    float _149 = (dot(model[0].xyz, _144) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_144 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _149, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _149), texcoord0 * _204.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _204 [[buffer(0)]], constant fa_skin& _262 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _636 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _262);\n    float3 p = in.fa_position;\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _262, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _636;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _204);\n    vertex0(param_12, vertex_color1, vertex_uv1);\n    out.gl_Position = _204.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
            "base_type": "Float"
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float"
          },
          {
            "slot": 8,
            "type": "vec2",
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
            "type": "vec2",
            "base_type": "Float"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_204",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_262",
            "msl_buffer_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
