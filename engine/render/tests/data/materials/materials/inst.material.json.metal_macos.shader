{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "14911ea5853d7589e5a4aa9c397a8a56377cc5d02d84e86220e3280e5445d13c",
  "slang": "metal_macos",
  "params": [
    "boost"
  ],
  "textures": [],
  "instanced": [
    {
      "name": "raise",
      "vec4": 0,
      "offset": 0,
      "components": 1
    },
    {
      "name": "tint",
      "vec4": 1,
      "offset": 0,
      "components": 4
    }
  ],
  "instanceVec4": 2,
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _150 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_150 >> 16) & 255), float((_150 >> 8) & 255), float(_150 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _68)\n{\n    float3 _211 = cross(model[1].xyz, model[2].xyz);\n    float _215 = (dot(model[0].xyz, _211) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_211 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _215, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _215), texcoord0 * _68.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _68)\n{\n    bool _77 = _68.fa_retro.x > 0.0;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_68.fa_retro.x * _68.fa_retro.y, _68.fa_retro.x) * 0.5;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / float2(_102)) * _98) + float2(0.5)) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _68)\n{\n    float2 _126;\n    if (_68.fa_retro.z > 0.5)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _68, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _300 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _68);\n    float2 _457 = _300.uv;\n    VertexData param_6 = _300;\n    vertex0(param_6, raise);\n    _457 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _68.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _333 = fa_retro_snap(param_7, _68);\n    float2 param_8 = _457;\n    float4 param_9 = _333;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _68);\n    gl_Position = _333;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _68 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _68, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _4978 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _706, thread float4& gl_FragCoord)\n{\n    float2 _8140;\n    if (_706.fa_retro_b.z > 0.5)\n    {\n        _8140 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8140 = uv;\n    }\n    return _8140;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1644 = _706.fa_cl_info.x < 0.0;\n    bool _1651;\n    if (!_1644)\n    {\n        _1651 = _706.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1651 = _1644;\n    }\n    bool _1659;\n    if (!_1651)\n    {\n        _1659 = _706.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1659 = _1651;\n    }\n    bool _1666;\n    if (!_1659)\n    {\n        _1666 = _706.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1666 = _1659;\n    }\n    bool _1673;\n    if (!_1666)\n    {\n        _1673 = _706.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1673 = _1666;\n    }\n    if (_1673)\n    {\n        return float4(0.0);\n    }\n    float4 _1683 = float4(world_pos, 1.0);\n    float _1689 = dot(_706.fa_cl_vpw, _1683);\n    if (!(_1689 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1711 = float2(dot(_706.fa_cl_vpx, _1683), dot(_706.fa_cl_vpy, _1683)) / float2(_1689);\n    int _1715 = int(_706.fa_cl_grid.x);\n    int _1719 = int(_706.fa_cl_grid.y);\n    int param = (int(_706.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_706.fa_cl_fwd.xyz, world_pos) + _706.fa_cl_fwd.w, _706.fa_cl_grid.w) / _706.fa_cl_grid.w) * _706.fa_cl_grid.z)), 0, int(_706.fa_cl_info.y) - 1) * _1719) + clamp(int(floor(((_1711.y * 0.5) + 0.5) * _706.fa_cl_grid.y)), 0, _1719 - 1)) * _1715)) + clamp(int(floor(((_1711.x * 0.5) + 0.5) * _706.fa_cl_grid.x)), 0, _1715 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1795 = fa_cluster_texel(param, _706, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1795.x), int(_1795.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6907 = dot(_706.fa_ct_fwd.xyz, world_pos) + _706.fa_ct_fwd.w;\n    float _6910 = fwidth(_6907);\n    bool _6913 = _706.fa_ct_b.y > 0.5;\n    bool _6920;\n    if (!_6913)\n    {\n        _6920 = _706.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6920 = _6913;\n    }\n    if (_6920)\n    {\n        fa_rt_slope = fast::min(1.5 * _6910, 0.100000001490116119384765625 * _6907);\n    }\n    fa_cl_ndir = int(_706.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6936 = fa_cluster_lookup(param, _706, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6936.x;\n    fa_cl_local = _6936.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8124 = fa_linear_to_srgb(param);\n        c = _8124;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8132 = fa_srgb_to_linear(param_1);\n            c = _8132;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _589;\n    if (bool(i.front_facing))\n    {\n        _589 = i.world_normal;\n    }\n    else\n    {\n        _589 = -i.world_normal;\n    }\n    float3 _613 = fast::normalize(i.world_tangent.xyz - (_589 * dot(_589, i.world_tangent.xyz)));\n    float3 _640 = fast::normalize(((_613 * m.x) + ((cross(_589, _613) * i.world_tangent.w) * m.y)) + (_589 * m.z));\n    float3 _643;\n    if (bool(i.front_facing))\n    {\n        _643 = _640;\n    }\n    else\n    {\n        _643 = -_640;\n    }\n    return _643;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _706, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_706.fa_env_horizon.w));\n    float param = _706.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8272 = fa_tex_fix(param_2, param_3);\n    float4 _11480 = base_t;\n    _11480.x = _8272.x;\n    _11480.y = _8272.y;\n    _11480.z = _8272.z;\n    base_t = _11480;\n    float4 _8286 = (_11480 * _706.fa_base_color) * i.vertex_color;\n    float3 _11207 = i.world_normal;\n    float2 _11230 = float2(0.0);\n    if (_706.fa_maps.z > 0.5)\n    {\n        float param_4 = _706.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_706.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8321 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8321 * 2.0) - float3(1.0);\n        bool _8328 = _706.fa_layers_f.w > 0.5;\n        bool _8335;\n        if (_8328)\n        {\n            _8335 = _706.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8335 = _8328;\n        }\n        if (_8335)\n        {\n            _11230 = m.xy;\n        }\n        else\n        {\n            float3 _8344 = m;\n            float2 _8346 = _8344.xy * _706.fa_maps.x;\n            float3 _11488 = _8344;\n            _11488.x = _8346.x;\n            _11488.y = _8346.y;\n            m = _11488;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11488;\n            _11207 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_706.fa_env_horizon.w));\n    float param_10 = _706.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8376 = fa_tex_fix(param_12, param_13);\n    float4 _11491 = mrt;\n    _11491.x = _8376.x;\n    _11491.y = _8376.y;\n    _11491.z = _8376.z;\n    mrt = _11491;\n    float4 _8406 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_706.fa_env_horizon.w));\n    float param_14 = _706.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8417 = fa_tex_fix(param_16, param_17);\n    float param_18 = _706.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_706.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8449 = fa_tex_fix(param_20, param_21);\n    float _11212 = _706.fa_layers_a.x;\n    float _11213 = _706.fa_layers_a.y;\n    float _11216 = _706.fa_layers_a.z;\n    float _11215 = _706.fa_layers_b.w;\n    float _11218 = _706.fa_layers_c.x;\n    if (_706.fa_layers_c.z > 0.5)\n    {\n        if (mod(_706.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11212 *= _8417.y;\n            _11213 *= _8417.z;\n            _11215 *= _8406.w;\n        }\n        if (_706.fa_layers_c.z > 1.5)\n        {\n            _11216 *= mrt.x;\n            _11218 *= mrt.w;\n        }\n    }\n    return Surface{ _8286.xyz, _8286.w, _11207, fast::clamp(_706.fa_pbr.x * _8376.z, 0.0, 1.0), fast::clamp(_706.fa_pbr.y * _8376.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_706.fa_maps.y * (_8417.x - 1.0)), _706.fa_emissive.xyz + (_706.fa_model_emissive.xyz * _8449), _11212, _11213, _706.fa_layers_b.xyz, _11215, _11216, _706.fa_layers_a.w, _11218, _706.fa_layers_c.y, _706.fa_layers_d.xyz, _706.fa_tr_a.x, _706.fa_tr_a.y, _706.fa_tr_b.xyz, _706.fa_tr_a.z, _706.fa_layers_e.x, _706.fa_layers_e.y, _706.fa_layers_e.z, _706.fa_layers_f.xyz, _706.fa_layers_e.w, _11230 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _8072)\n{\n    s.emission += ((tint.xyz * tint.w) * _8072.boost);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1875 = rect.zw - rect.xy;\n    float2 _1879 = _1875 * atlas;\n    float2 _1883 = ddx * _1879;\n    float2 _1887 = ddy * _1879;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1875)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1883, _1883), dot(_1887, _1887)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1920 = _706.fa_counts.y < 0.5;\n    bool _1927;\n    if (!_1920)\n    {\n        _1927 = _706.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1927 = _1920;\n    }\n    if (_1927)\n    {\n        return;\n    }\n    float3 _1933 = dfdx(world_pos);\n    float3 _1936 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1940 = fa_cluster_texel(param, _706, fa_light_tex, fa_shadow_smp);\n    int _1944 = int(_1940.w);\n    if (_1944 < 1)\n    {\n        return;\n    }\n    int _1954 = int(_706.fa_counts.y + 0.5);\n    int param_1 = _1954;\n    float4 _1958 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1961 = _1958.yz;\n    int _1965 = int(_1958.w);\n    int param_2 = _1954 + 1;\n    float4 _1970 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1971 = _1970.x;\n    int _1977 = int(_706.fa_counts.w + 0.5) - 1;\n    int _1981 = int(_1940.z);\n    float3 _2246;\n    for (int k = 0; k < _1944; k++)\n    {\n        int _1994 = _1981 + k;\n        int param_3 = _1965 + (_1994 >> 2);\n        int _2011 = (_1954 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1994 & 3]) * 7);\n        int param_4 = _2011 + 6;\n        float4 _2016 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2016.w + 0.5) >> _1977) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2011;\n        float4 _2031 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2011 + 1;\n        float4 _2036 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2011 + 2;\n        float4 _2041 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2044 = _2031.xyz;\n        float _2049 = dot(_2044, world_pos) + _2031.w;\n        float3 _2051 = _2036.xyz;\n        float _2056 = dot(_2051, world_pos) + _2036.w;\n        float3 _2058 = _2041.xyz;\n        float _2063 = dot(_2058, world_pos) + _2041.w;\n        bool _2068 = abs(_2049) > 0.5;\n        bool _2076;\n        if (!_2068)\n        {\n            _2076 = abs(_2056) > 0.5;\n        }\n        else\n        {\n            _2076 = _2068;\n        }\n        bool _2084;\n        if (!_2076)\n        {\n            _2084 = abs(_2063) > 0.5;\n        }\n        else\n        {\n            _2084 = _2076;\n        }\n        if (_2084)\n        {\n            continue;\n        }\n        float _2099 = fast::clamp(dot(geo_normal, fast::normalize(_2058)) * _2016.z, 0.0, 1.0);\n        if (_2099 <= 0.0)\n        {\n            continue;\n        }\n        float _2119 = (fast::clamp((0.5 - abs(_2063)) * 10.0, 0.0, 1.0) * _2099) * _2016.x;\n        float2 _2127 = float2(_2049 + 0.5, 0.5 - _2056);\n        float2 _2137 = float2(dot(_2044, _1933), dot(_2051, _1933));\n        float2 _2147 = float2(dot(_2044, _1936), dot(_2051, _1936));\n        int param_8 = _2011 + 5;\n        float4 _2152 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2011 + 3;\n        float4 _2157 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2011 + 4;\n        float4 _2162 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2152.xyz;\n        bool _2172 = _2157.z > _2157.x;\n        if (_2172)\n        {\n            float4 param_11 = _2157;\n            float2 param_12 = _2127;\n            float2 param_13 = _1961;\n            float2 param_14 = _2137;\n            float2 param_15 = _2147;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1971 > 0.5) && (_1971 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2198 = fa_dc_to_linear(param_16);\n                float4 _11307 = tx;\n                _11307.x = _2198.x;\n                _11307.y = _2198.y;\n                _11307.z = _2198.z;\n                tx = _11307;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2119 * tex_a) * _2152.w, 0.0, 1.0)));\n        if (_2162.z > _2162.x)\n        {\n            float4 param_17 = _2162;\n            float2 param_18 = _2127;\n            float2 param_19 = _1961;\n            float2 param_20 = _2137;\n            float2 param_21 = _2147;\n            float4 _2242 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1971 > 1.5)\n            {\n                float3 param_22 = _2242.xyz;\n                float3 _2252 = fa_dc_to_srgb(param_22);\n                _2246 = _2252;\n            }\n            else\n            {\n                _2246 = _2242.xyz;\n            }\n            float3 _2261 = (_2246 * 2.0) - float3(1.0);\n            float2 _2266 = _2261.xy * _2016.y;\n            float3 _2288 = (fast::normalize(_2044) * _2266.x) + (fast::normalize(_2051) * _2266.y);\n            float3 _2291 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2291, fast::normalize((_2291 * fast::max(_2261.z, 0.0500000007450580596923828125)) + (_2288 - (_2291 * dot(_2291, _2288)))), float3(fast::clamp(_2119 * (_2172 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8727 = ix < org.x;\n    bool _8736;\n    if (!_8727)\n    {\n        _8736 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8736 = _8727;\n    }\n    bool _8744;\n    if (!_8736)\n    {\n        _8744 = iz < org.y;\n    }\n    else\n    {\n        _8744 = _8736;\n    }\n    bool _8753;\n    if (!_8744)\n    {\n        _8753 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8753 = _8744;\n    }\n    if (_8753)\n    {\n        return 0.0;\n    }\n    int _8763 = ((ix & 31) * 32) + (iz & 31);\n    int _8768 = base + (_8763 >> 2);\n    float4 _8779 = fa_light_tex.read(uint2(int2(_8768 & 1023, _8768 >> 10)), 0);\n    int _8782 = _8763 & 3;\n    float _8786;\n    if (_8782 == 0)\n    {\n        _8786 = _8779.x;\n    }\n    else\n    {\n        float _8794;\n        if (_8782 == 1)\n        {\n            _8794 = _8779.y;\n        }\n        else\n        {\n            float _8802;\n            if (_8782 == 2)\n            {\n                _8802 = _8779.z;\n            }\n            else\n            {\n                _8802 = _8779.w;\n            }\n            _8794 = _8802;\n        }\n        _8786 = _8794;\n    }\n    return float(y < (_8786 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_706.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8832 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8837 = _8832.xz - float2(0.5);\n    float2 _8840 = floor(_8837);\n    float2 _8844 = _8837 - _8840;\n    int _8848 = int(_8840.x);\n    int _8852 = int(_8840.y);\n    int _8856 = int(_706.fa_weather3.x);\n    int2 _8864 = int2(int(_706.fa_weather3.y), int(_706.fa_weather3.z));\n    int param = _8848;\n    int param_1 = _8852;\n    float _8872 = _8832.y;\n    float param_2 = _8872;\n    int param_3 = _8856;\n    int2 param_4 = _8864;\n    int _8880 = _8848 + 1;\n    int param_5 = _8880;\n    int param_6 = _8852;\n    float param_7 = _8872;\n    int param_8 = _8856;\n    int2 param_9 = _8864;\n    int _8894 = _8852 + 1;\n    int param_10 = _8848;\n    int param_11 = _8894;\n    float param_12 = _8872;\n    int param_13 = _8856;\n    int2 param_14 = _8864;\n    int param_15 = _8880;\n    int param_16 = _8894;\n    float param_17 = _8872;\n    int param_18 = _8856;\n    int2 param_19 = _8864;\n    float _8924 = _8844.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _8924), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _8924), _8844.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8565 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8575 = _8565 + float3(dot(_8565, _8565.yzx + float3(33.3300018310546875)));\n    return fract((_8575.x + _8575.y) * _8575.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p)\n{\n    float2 _8589 = floor(p);\n    float2 _8592 = fract(p);\n    float2 _8600 = (_8592 * _8592) * (float2(3.0) - (_8592 * 2.0));\n    float2 param = _8589;\n    float2 param_1 = _8589 + float2(1.0, 0.0);\n    float _8609 = _8600.x;\n    float2 param_2 = _8589 + float2(0.0, 1.0);\n    float2 param_3 = _8589 + float2(1.0);\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8609), mix(fa_hash21(param_2), fa_hash21(param_3), _8609), _8600.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, constant fa_mesh_fs_params& _706)\n{\n    float2 _8629 = xz * 3.0;\n    float2 _8632 = floor(_8629);\n    float2 param = _8632 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8650 = fract(_8629) - float2(0.5);\n    float2 param_1 = _8632 + float2(3.0);\n    float2 param_2 = _8632 + float2(29.0);\n    float2 _8668 = _8650 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8632 + float2(17.0);\n    float _8680 = fract((_706.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8683 = length(_8668);\n    float _8688 = _8683 - (_8680 * 0.3499999940395355224609375);\n    return (_8668 / float2(fast::max(_8683, 9.9999997473787516355514526367188e-05))) * (sin(_8688 * 70.0) * (((1.0 - _8680) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8688)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8650.x), abs(_8650.y)))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _8940 = fast::clamp(_706.fa_weather.x, 0.0, 1.0);\n    float wet = _8940;\n    float _8944 = fast::clamp(_706.fa_weather.y, 0.0, 1.0);\n    float snow = _8944;\n    float _8948 = fast::clamp(_706.fa_weather.w, 0.0, 1.0);\n    float pud = _8948;\n    if (((_8940 <= 0.0) && (_8944 <= 0.0)) && (_8948 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8964 = 1.0 - fa_shelter(param, _706, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _8966 = wet;\n    float _8967 = _8966 * _8964;\n    wet = _8967;\n    float _8969 = snow;\n    float _8970 = _8969 * _8964;\n    snow = _8970;\n    float _8972 = pud;\n    float _8973 = _8972 * _8964;\n    pud = _8973;\n    if (((_8967 <= 0.0) && (_8970 <= 0.0)) && (_8973 <= 0.0))\n    {\n        return;\n    }\n    float3 _8988 = s.normal;\n    float _8992 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8988).y);\n    float _8995 = s.metallic;\n    float _8997 = 1.0 - fast::clamp(_8995, 0.0, 1.0);\n    float _9001 = 1.0 - _8992;\n    float _9002 = wet * _9001;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9002) * _8997));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9002);\n    float _9025 = (0.300000011920928955078125 * _9002) * _8997;\n    if (_9025 > s.clearcoat)\n    {\n        s.clearcoat = _9025;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9038;\n    if (pud > 0.0)\n    {\n        _9038 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9038 = 0.0;\n    }\n    if (_9038 > 0.0)\n    {\n        float2 param_1 = fa_world_pos.xz * 0.4000000059604644775390625;\n        float2 param_2 = (fa_world_pos.xz * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float _9084 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1) * 0.64999997615814208984375) + (fa_vnoise(param_2) * 0.3499999940395355224609375))) * _9038) * _9001;\n        if (_9084 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9084));\n            float _9099 = fast::clamp(_706.fa_weather2.x, 0.0, 1.0);\n            if (_9099 > 0.0)\n            {\n                float2 param_3 = fa_world_pos.xz;\n                float param_4 = _9099;\n                float2 _9109 = fa_ripples(param_3, param_4, _706);\n                n += (float3(_9109.x, 0.0, _9109.y) * _9084);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9084));\n            s.metallic *= (1.0 - _9084);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9084);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9084);\n            s.clearcoat = fast::max(s.clearcoat, _9084);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_706.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8992 * 0.949999988079071044921875));\n    s.metallic *= _9001;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8992);\n    s.clearcoat *= _9001;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4903 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4911 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4914 = int(_4903);\n    int _4917 = int(_4911);\n    float _4927 = _4911 - float(_4917);\n    int _4982 = (_4914 * 9) + _4917;\n    int _5002 = ((_4914 + 1) * 9) + _4917;\n    return mix(mix(_4978[_4982], _4978[_4982 + 1], _4927), mix(_4978[_5002], _4978[_5002 + 1], _4927), _4903 - float(_4914));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11116 = false;\n    float _11117 = 1.0;\n    float _11118 = 1.0;\n    float _11119 = 1.0;\n    float _11120 = 0.0;\n    float _11121 = 0.0;\n    float _11122 = 0.0;\n    float _11123 = 0.0;\n    float _11125 = 1.0;\n    bool _11126 = false;\n    float3 _11127 = float3(0.0);\n    float _11128 = 1.0;\n    float _11129 = 1.0;\n    float _11130 = 1.0;\n    float _11131 = 0.0;\n    float _11132 = 0.0;\n    float3 _11133 = float3(1.0, 0.0, 0.0);\n    float3 _11134 = float3(0.0, 0.0, 1.0);\n    float _11135 = 1.0;\n    float _11136 = 1.0;\n    bool _11137 = false;\n    float _11138 = 0.0;\n    float3 _11139 = float3(1.0, 0.0, 0.0);\n    float _11140 = 0.0;\n    float _11141 = 0.0;\n    float3 _11142 = float3(1.0);\n    float _11143 = 0.0;\n    float _5062 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5066 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5071 = (_5062 != 1.0) || (_5066 != 1.5);\n    bool _5080;\n    if (!_5071)\n    {\n        _5080 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5080 = _5071;\n    }\n    if (_5080)\n    {\n        float _5088 = (_5066 - 1.0) / (_5066 + 1.0);\n        f0 = mix(fast::min(float3(_5088 * _5088) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5062, s.albedo, float3(metallic));\n        _11117 = mix(_5062, 1.0, metallic);\n        _11116 = true;\n    }\n    float _5115 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5115 > 0.0)\n    {\n        float _5123 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11120 = _5115;\n        _11121 = _5123;\n        float _5130 = _5123 * _5123;\n        _11122 = _5130;\n        _11123 = _5130 * _5130;\n        float _5142 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11125 = _5142;\n        _11118 = 1.0 - (_5115 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5142, 0.0, 1.0), 5.0))));\n        _11116 = true;\n    }\n    float3 _5161 = fast::max(s.sheen_color, float3(0.0));\n    float _5170 = fast::max(_5161.x, fast::max(_5161.y, _5161.z));\n    if (_5170 > 0.0)\n    {\n        float _5178 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11126 = true;\n        _11127 = _5161;\n        _11128 = _5178;\n        _11129 = _5178 * _5178;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5178;\n        float _5195 = fa_sheen_albedo(param, param_1);\n        _11131 = _5195;\n        _11130 = 1.0 - fast::min(_5170 * _5195, 1.0);\n        _11116 = true;\n    }\n    _11119 = _11118 * _11130;\n    float _5214 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5214 != 0.0)\n    {\n        float3 _5229 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5229;\n        if (dot(_5229, _5229) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5245 = t;\n        float3 _5246 = fast::normalize(_5245);\n        t = _5246;\n        float3 _5271 = fast::normalize((_5246 * cos(s.anisotropy_rotation)) + ((cross(n, _5246) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11133 = _5271;\n        _11134 = cross(n, _5271);\n        float _5281 = roughness * roughness;\n        float _5287 = mix(_5281, 1.0, _5214 * _5214);\n        bool _5289 = _5214 > 0.0;\n        _11135 = _5289 ? _5287 : _5281;\n        _11136 = _5289 ? _5281 : _5287;\n        _11132 = _5214;\n        _11116 = true;\n    }\n    float _5306 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5306 > 0.0)\n    {\n        float3 _5321 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5321;\n        if (dot(_5321, _5321) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5336 = t_1;\n        float3 _5337 = fast::normalize(_5336);\n        t_1 = _5337;\n        float3 _5346 = cross(n, _5337) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11139 = fast::normalize((t_1 * s.hair_flow.x) + (_5346 * s.hair_flow.y));\n        }\n        else\n        {\n            _11139 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5346 * sin(s.anisotropy_rotation)));\n        }\n        _11137 = true;\n        _11138 = _5306;\n        _11140 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11141 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11142 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11143 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5306;\n        _11116 = true;\n    }\n    return FaLayers{ short(_11116), _11117, _11118, _11119, _11120, _11121, _11122, _11123, i.world_normal, _11125, short(_11126), _11127, _11128, _11129, _11130, _11131, _11132, _11133, _11134, _11135, _11136, short(_11137), _11138, _11139, _11140, _11141, _11142, _11143 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _706, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_706.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4058 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4058;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _706)\n{\n    return 1.0 + (3.0 * fast::clamp(_706.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _706, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4714 = (1.0 - _706.fa_rpa_tile.w) - _706.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4719 = _706.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4714 > 0.0005000000237487256526947021484375)\n    {\n        if (_4719)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _706.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _706, fa_env_smp, fa_probe_atlas) * _4714;\n            }\n        }\n        else\n        {\n            amb = _706.fa_ambient.xyz * _4714;\n        }\n    }\n    bool _4770 = _706.fa_rpa_tile.w > 0.0;\n    if (_4770)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _706.fa_rpa_tile.xy;\n            float param_4 = _706.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _706, fa_env_smp, fa_probe_atlas) * _706.fa_rpa_tile.w);\n        }\n    }\n    bool _4801 = _706.fa_rpb_tile.w > 0.0;\n    if (_4801)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _706.fa_rpb_tile.xy;\n            float param_7 = _706.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _706, fa_env_smp, fa_probe_atlas) * _706.fa_rpb_tile.w);\n        }\n    }\n    if ((_4719 || _4770) || _4801)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_706);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4078 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4081 = _4078.x;\n    float _4083 = _4078.z;\n    float2 e = float2(_4081, _4083);\n    if (_4078.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4083)) * ((_4081 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4081)) * ((_4083 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9198 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9203 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9208 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9213 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9216 = _9213.z < 0.5;\n    bool _9224;\n    if (!_9216)\n    {\n        _9224 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9224 = _9216;\n    }\n    if (_9224)\n    {\n        return float3(0.0);\n    }\n    float _9231 = fast::max(_9198.w, 9.9999997473787516355514526367188e-05);\n    float3 _9234 = _9203.xyz;\n    float3 _9238 = _9198.xyz;\n    float3 _9242 = (fa_world_pos - _9238) / float3(_9231);\n    float3 _9251 = fast::min(_9242 + float3(0.5), (_9234 - float3(0.5)) - _9242);\n    float _9260 = fast::min(_9251.x, fast::min(_9251.y, _9251.z));\n    if (!(_9260 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9275 = _9234 - float3(1.0);\n    float3 _9276 = fast::clamp(_9242, float3(0.0), _9275);\n    float3 _9284 = fast::min(floor(_9276), fast::max(_9234 - float3(2.0), float3(0.0)));\n    float3 _9288 = _9276 - _9284;\n    float3 _9299 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9231));\n    int _9304 = int(_9208.y + 0.5);\n    float _9309 = 0.3257350027561187744140625 * n.y;\n    float _9313 = 0.3257350027561187744140625 * n.z;\n    float _9317 = 0.3257350027561187744140625 * n.x;\n    float _9324 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9331 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9340 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9347 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9360 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9367 = 8 + int(_9213.w);\n    float _9394;\n    float _9407;\n    float _9421;\n    for (int k = 0; k < _9367; k++)\n    {\n        float _9380 = float(k & 1);\n        float _9384 = float((k >> 1) & 1);\n        float _9388 = float((k >> 2) & 1);\n        if (_9380 > 0.5)\n        {\n            _9394 = _9288.x;\n        }\n        else\n        {\n            _9394 = 1.0 - _9288.x;\n        }\n        if (_9384 > 0.5)\n        {\n            _9407 = _9288.y;\n        }\n        else\n        {\n            _9407 = 1.0 - _9288.y;\n        }\n        if (_9388 > 0.5)\n        {\n            _9421 = _9288.z;\n        }\n        else\n        {\n            _9421 = 1.0 - _9288.z;\n        }\n        float _9431 = (_9394 * _9407) * _9421;\n        if (!(_9431 > 0.0))\n        {\n            continue;\n        }\n        float3 _9444 = fast::min(_9284 + float3(_9380, _9384, _9388), _9275);\n        int _9464 = int(((_9208.x + _9444.x) + (_9203.x * (_9444.y + (_9203.y * _9444.z)))) + 0.5);\n        float2 _9479 = float2(float(_9464 % _9304) * 10.0, 1024.0 + (float(_9464 / _9304) * 11.0));\n        float2 param_4 = _9479 + float2(9.5, 10.5);\n        float4 _9487 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9490 = _9487.y < 0.5;\n        bool _9499;\n        if (!_9490)\n        {\n            _9499 = _9487.x > _9213.y;\n        }\n        else\n        {\n            _9499 = _9490;\n        }\n        if (_9499)\n        {\n            continue;\n        }\n        float3 _9511 = _9299 - (_9238 + (_9444 * _9231));\n        float _9514 = length(_9511);\n        float3 _9520 = _9511 / float3(fast::max(_9514, 9.9999997473787516355514526367188e-05));\n        float _9530 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9520, n) + 1.0) * 0.5);\n        float w = _9431 * (_9530 * _9530);\n        float3 param_5 = _9520;\n        float2 param_6 = (_9479 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9549 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9556 = _9514 / fast::max(_9208.z, 9.9999997473787516355514526367188e-05);\n        float _9559 = _9549.x;\n        if (_9556 > _9559)\n        {\n            float _9572 = fast::max(_9549.y - (_9559 * _9559), 0.0);\n            float _9577 = _9556 - _9559;\n            float _9586 = _9572 / fast::max(_9572 + (_9577 * _9577), 9.9999999600419720025001879548654e-13);\n            w *= ((_9586 * _9586) * _9586);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9479 + float2(0.5, 10.5);\n        float2 param_8 = _9479 + float2(1.5, 10.5);\n        float2 param_9 = _9479 + float2(2.5, 10.5);\n        float2 param_10 = _9479 + float2(3.5, 10.5);\n        float2 param_11 = _9479 + float2(4.5, 10.5);\n        float2 param_12 = _9479 + float2(5.5, 10.5);\n        float2 param_13 = _9479 + float2(6.5, 10.5);\n        float2 param_14 = _9479 + float2(7.5, 10.5);\n        float2 param_15 = _9479 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9309)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9313)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9317)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9324)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9331)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9340)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9347)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9360)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9260 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9710;\n    if (_706.fa_gi.z > 0.5)\n    {\n        _9710 = _9213.x;\n    }\n    else\n    {\n        _9710 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9208.w * _9710);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _9734 = fast::normalize(_706.fa_camera_pos.xyz - fa_world_pos);\n    int _9739 = int(_706.fa_gi.x + 0.5);\n    int _9744 = int(_706.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9744) && (k < 8); k++)\n    {\n        int param = _9739 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9734;\n        float3 _9769 = fa_gi_grid(param, param_1, param_2, param_3, _706, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9774 = param_3 * left;\n        acc += (_9769 * _9774);\n        left -= _9774;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_706.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9803 = fa_gi_light(param, param_1, _706, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9803;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _706, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_706.fa_gi_px.x > 0.5)\n    {\n        float4 _9845 = float4(fa_world_pos, 1.0);\n        float2 _9864 = float2(dot(_706.fa_ct_vpx, _9845), dot(_706.fa_ct_vpy, _9845)) / float2(fast::max(dot(_706.fa_ct_vpw, _9845), 9.9999997473787516355514526367188e-05));\n        float _9873;\n        if (_706.fa_ct_a.y > 0.5)\n        {\n            _9873 = (_9864.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9873 = 0.5 - (_9864.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_9864.x * 0.5) + 0.5, _9873) * _706.fa_ct_a.zw), int2(0), int2(_706.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_706.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _706.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _706, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_706.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _706, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_706.fa_cl_info.x) + int(_706.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _706, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _706)\n{\n    return li * ((_706.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _706) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6877;\n    if (fa_lm.z > 0.5)\n    {\n        _6877 = 0.0;\n    }\n    else\n    {\n        _6877 = 1.0 - fast::clamp(_706.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6888 = _6877 < 1.0;\n    bool _6894;\n    if (_6888)\n    {\n        int param = li;\n        _6894 = fa_light_baked(param, _706, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6894 = _6888;\n    }\n    return _6894 ? _6877 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _706) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _893 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _906 = (c - (ru * hx)) - p;\n        float3 _912 = ru * (2.0 * hx);\n        float _918 = fast::max(dot(_912, _912), 9.9999999392252902907785028219223e-09);\n        float _922 = dot(_906, _912);\n        float t = fast::clamp((-_922) / _918, 0.0, 1.0);\n        if (_893)\n        {\n            float _937 = dot(r, _912);\n            float _943 = _918 - (_937 * _937);\n            if (abs(_943) > (9.9999997473787516355514526367188e-06 * _918))\n            {\n                t = fast::clamp(((dot(r, _906) * _937) - _922) / _943, 0.0, 1.0);\n            }\n        }\n        return (p + _906) + (_912 * t);\n    }\n    float3 q = p;\n    float _975 = dot(r, axis);\n    bool _983;\n    if (_893)\n    {\n        _983 = abs(_975) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _983 = _893;\n    }\n    if (_983)\n    {\n        float _993 = dot(c - p, axis) / _975;\n        if (_993 > 0.0)\n        {\n            q = p + (r * _993);\n        }\n    }\n    float3 _1006 = q - c;\n    float2 xy = float2(dot(_1006, ru), dot(_1006, uu));\n    if (shape > 0.5)\n    {\n        float _1021 = length(xy);\n        if (_1021 > hx)\n        {\n            xy *= (hx / _1021);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _655 = abs(d);\n    float _657 = _655.x;\n    float _659 = _655.y;\n    bool _660 = _657 >= _659;\n    bool _668;\n    if (_660)\n    {\n        _668 = _657 >= _655.z;\n    }\n    else\n    {\n        _668 = _660;\n    }\n    int _669;\n    if (_668)\n    {\n        _669 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _683;\n        if (_659 >= _655.z)\n        {\n            _683 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _683 = (d.z > 0.0) ? 4 : 5;\n        }\n        _669 = _683;\n    }\n    return _669;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _813 = dot(d, right);\n    float _817 = dot(d, up);\n    float _828;\n    if (((_813 * _813) + (_817 * _817)) > 1.0000000133514319600180897396058e-10)\n    {\n        _828 = precise::atan2(_817, _813) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _828 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_828 - floor(_828)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1059 = fa_light_base(param, _706);\n    bool _1063 = _706.fa_ambient.w > 4.5;\n    int param_1 = _1059;\n    float4 _1067 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1059 + 1;\n    float4 _1072 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1075 = _1072.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1087 = _1063 && (_1075 > 2.5);\n    fa_light_is_area = _1087;\n    bool _1089 = _1075 < 0.5;\n    float3 l;\n    if (_1089)\n    {\n        l = fast::normalize(_1067.xyz);\n        if (_1063)\n        {\n            int param_3 = _1059 + 6;\n            float4 _1103 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1103.z > 0.5)\n            {\n                int param_4 = _1059 + 4;\n                float4 _1113 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1059 + 5;\n                float4 _1118 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1103.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1113.xyz) * _1113.w, (-dot(world_pos, _1118.xyz)) * _1118.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1148 = _1067.xyz;\n        float3 _1150 = _1148 - world_pos;\n        float3 to_light = _1150;\n        float _1153 = length(_1150);\n        float reach = _1153;\n        bool front = true;\n        if (_1087)\n        {\n            int param_8 = _1059 + 7;\n            reach = fast::max(_1153 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1059 + 4;\n            float4 _1177 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1059 + 5;\n            float4 _1182 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1059 + 6;\n            float4 _1187 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1188 = _1187.w;\n            int param_12 = _1059 + 2;\n            float3 _1195 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1197 = _1188 > 1.5;\n            bool _1205;\n            if (!_1197)\n            {\n                _1205 = dot(_1195, to_light) < 0.0;\n            }\n            else\n            {\n                _1205 = _1197;\n            }\n            front = _1205;\n            float3 r = float3(0.0);\n            float3 _1214 = _706.fa_camera_pos.xyz - world_pos;\n            bool _1218 = dot(n, n) > 0.5;\n            bool _1226;\n            if (_1218)\n            {\n                _1226 = dot(_1214, _1214) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1226 = _1218;\n            }\n            if (_1226)\n            {\n                r = reflect(-fast::normalize(_1214), fast::normalize(n));\n            }\n            float3 param_13 = _1148;\n            float3 param_14 = _1195;\n            float3 param_15 = _1177.xyz;\n            float3 param_16 = _1182.xyz;\n            float param_17 = _1177.w;\n            float param_18 = _1182.w;\n            float param_19 = _1188;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1262 = length(to_light);\n        dist = _1262;\n        l = to_light / float3(fast::max(_1262, 9.9999997473787516355514526367188e-05));\n        float _1276 = reach / fast::max(_1067.w, 0.001000000047497451305389404296875);\n        float _1282 = fast::clamp(1.0 - (_1276 * _1276), 0.0, 1.0);\n        float _1284;\n        if (front)\n        {\n            _1284 = _1282 * _1282;\n        }\n        else\n        {\n            _1284 = 0.0;\n        }\n        atten = _1284;\n        bool _1295 = _1075 < 2.5;\n        if ((_1075 > 1.5) && _1295)\n        {\n            int param_22 = _1059 + 2;\n            float4 _1303 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1313 = _1303.w;\n            int param_23 = _1059 + 3;\n            float4 _1318 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1319 = _1318.x;\n            float cos_inner = _1319;\n            if (_1319 > 1.5)\n            {\n                cos_inner = mix(_1313, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1313, cos_inner, dot(-l, fast::normalize(_1303.xyz)));\n        }\n        if (_1063 && (_1075 < 1.5))\n        {\n            int param_24 = _1059 + 6;\n            float4 _1343 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1343.z > 0.5)\n            {\n                float3 _1351 = -to_light;\n                int param_25 = _1059 + 4;\n                int param_26 = _1059 + 5;\n                float3 _1365 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1369 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1378 = float3(dot(_1351, _1365), dot(_1351, _1369), dot(_1351, cross(_1365, _1369)));\n                float3 param_27 = _1378;\n                int _1382 = fa_cube_face(param_27);\n                int param_28 = _1382;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1409 = float2(dot(_1378, cross(param_29, param_30)), dot(_1378, param_30)) / float2(fast::max(dot(_1378, param_29), 9.9999997473787516355514526367188e-05));\n                int _1413 = _1382 / 3;\n                float2 param_31 = _1343.xy + (float2(float(_1382 - (_1413 * 3)), float(_1413)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1409.x), 0.5 - (0.5 * _1409.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1059 + 7;\n            float4 _1443 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1443.z > 0.5)\n            {\n                int param_34 = _1059 + 2;\n                int param_35 = _1059 + 4;\n                int param_36 = _1059 + 5;\n                float2 param_37 = _1443.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1063 && _1295)\n            {\n                int param_42 = _1059 + 6;\n                float4 _1490 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1059 + 7;\n                float4 _1495 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1498 = _1490.z > 0.5;\n                bool _1505;\n                if (!_1498)\n                {\n                    _1505 = _1495.z > 0.5;\n                }\n                else\n                {\n                    _1505 = _1498;\n                }\n                if (_1505)\n                {\n                    int param_44 = _1059 + 2;\n                    float4 _1512 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1516 = fast::normalize(_1512.xyz);\n                    int param_45 = _1059 + 4;\n                    float4 _1521 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1059 + 5;\n                    float4 _1526 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1498)\n                    {\n                        float3 _1534 = -to_light;\n                        float _1541 = _1512.w;\n                        float _1557 = 0.5 / fast::max(dot(_1534, _1516) * (sqrt(fast::max(1.0 - (_1541 * _1541), 0.0)) / fast::max(_1541, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1490.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1534, _1521.xyz) * _1557), 0.5 - (dot(_1534, _1526.xyz) * _1557));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1495.z > 0.5)\n                    {\n                        float2 param_49 = _1495.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1516;\n                        float3 param_52 = _1521.xyz;\n                        float3 param_53 = _1526.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11104 = _1072.xyz * atten;\n    if (_1063)\n    {\n        _11104 *= fa_light_tint;\n    }\n    int _1626;\n    if (_1089)\n    {\n        _1626 = 0;\n    }\n    else\n    {\n        _1626 = ((_1075 > 1.5) && (_1075 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11104, atten, 1.0, dist, _1626 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2368)\n{\n    float _2358;\n    if (i == 0)\n    {\n        _2358 = _2368.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2374;\n        if (i == 1)\n        {\n            _2374 = _2368.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2382;\n            if (i == 2)\n            {\n                _2382 = _2368.fa_shadow_split.z;\n            }\n            else\n            {\n                _2382 = _2368.fa_shadow_split.w;\n            }\n            _2374 = _2382;\n        }\n        _2358 = _2374;\n    }\n    return _2358;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2415 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2419;\n    if (conv.x < 0.5)\n    {\n        _2419 = _2415;\n    }\n    else\n    {\n        _2419 = (conv.y * conv.z) / (conv.z - (_2415 * (conv.z - conv.y)));\n    }\n    return _2419;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2368, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2465 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2471 = float2(cos(_2465), sin(_2465));\n    float2 dir = _2471;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2480;\n        if (k < 0.0)\n        {\n            _2480 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2480 = k;\n        }\n        float _2499 = fast::clamp((_2480 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2518 = sqrt((float(i) + 0.5) * 0.0625) * _2499;\n            float2 param_3 = uv + (dir * (_2368.fa_shadow_bias.zw * _2518));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2532 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2532 < (zr - (_2518 * plane)))\n            {\n                sum += _2532;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2560 = sum / cnt;\n        float _2570;\n        if (k < 0.0)\n        {\n            _2570 = (-k) / fast::max(_2560, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2570 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2560, 0.0) * unit) * _2570) / texel_m, 1.5, 16.0);\n        dir = _2471;\n    }\n    float lit = 0.0;\n    int _2596 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2596; i_1++)\n    {\n        float _2615 = sqrt((float(i_1) + 0.5) / float(_2596)) * radius;\n        float2 param_7 = uv + (dir * (_2368.fa_shadow_bias.zw * _2615));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2615 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2596);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2368, texture2d<float> fa_shadow_tex)\n{\n    float _2661 = fast::max(_2368.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2666 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2672 = sqrt(1.0 - (_2666 * _2666));\n    float _2680 = fast::min(_2672 / fast::max(_2666, 0.20000000298023223876953125), 4.0);\n    float _2685;\n    if (_2368.fa_shadow_bias.y > 0.0)\n    {\n        _2685 = _2368.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2685 = 1.5 * _2368.fa_shadow_info[ci].x;\n    }\n    float4 _2710 = _2368.fa_shadow_mat[ci] * float4(world + (n * (_2685 * _2672)), 1.0);\n    float _2717 = _2710.x;\n    bool _2720 = _2717 < _2368.fa_shadow_rect[ci].x;\n    bool _2729;\n    if (!_2720)\n    {\n        _2729 = _2717 > _2368.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2729 = _2720;\n    }\n    bool _2738;\n    if (!_2729)\n    {\n        _2738 = _2710.y < _2368.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2738 = _2729;\n    }\n    bool _2747;\n    if (!_2738)\n    {\n        _2747 = _2710.y > _2368.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2747 = _2738;\n    }\n    bool _2754;\n    if (!_2747)\n    {\n        _2754 = _2710.z > 1.0;\n    }\n    else\n    {\n        _2754 = _2747;\n    }\n    if (_2754)\n    {\n        return -1.0;\n    }\n    float _2762;\n    if (_2368.fa_shadow_bias.x > 0.0)\n    {\n        _2762 = _2368.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2762 = 1.5 * _2368.fa_shadow_info[ci].x;\n    }\n    float2 param = _2710.xy;\n    float4 param_1 = _2368.fa_shadow_rect[ci];\n    float param_2 = _2710.z - ((_2762 * (1.0 + (0.5 * _2680))) / _2661);\n    float param_3 = _2368.fa_shadow_info[ci].x;\n    float param_4 = _2661;\n    float param_5 = _2661 * 0.25;\n    float param_6 = ((_2368.fa_shadow_info[ci].x * fast::min(_2680, 3.0)) * 0.5) / _2661;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2368.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2368.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2368, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _706, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2368, texture2d<float> fa_shadow_tex)\n{\n    if (_706.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3140 = int(_2368.fa_shadow_cfg.x + 0.5);\n    if (_3140 < 1)\n    {\n        return 1.0;\n    }\n    float _3155 = dot(world - _2368.fa_shadow_eye.xyz, _2368.fa_shadow_fwd.xyz);\n    int param = _3140 - 1;\n    if (_3155 > fa_shadow_split_at(param, _2368))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3167 = _3140 > 1;\n    bool _3174;\n    if (_3167)\n    {\n        _3174 = _3155 > _2368.fa_shadow_split.x;\n    }\n    else\n    {\n        _3174 = _3167;\n    }\n    if (_3174)\n    {\n        ci = 1;\n    }\n    bool _3178 = _3140 > 2;\n    bool _3185;\n    if (_3178)\n    {\n        _3185 = _3155 > _2368.fa_shadow_split.y;\n    }\n    else\n    {\n        _3185 = _3178;\n    }\n    if (_3185)\n    {\n        ci = 2;\n    }\n    bool _3189 = _3140 > 3;\n    bool _3196;\n    if (_3189)\n    {\n        _3196 = _3155 > _2368.fa_shadow_split.z;\n    }\n    else\n    {\n        _3196 = _3189;\n    }\n    if (_3196)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3207 = min(_3140, 4);\n    float _3248;\n    for (int c = ci; c < _3207; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3227 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2368, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3227;\n            break;\n        }\n        if (_3227 < 0.0)\n        {\n            continue;\n        }\n        s = _3227;\n        ci = c;\n        if (_2368.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3248 = fa_shadow_split_at(param_5, _2368);\n            }\n            else\n            {\n                _3248 = _2368.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3267 = _2368.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2368) - _3248, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3155 - (fa_shadow_split_at(param_7, _2368) - _3267)) / _3267, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3299;\n        if ((ci + 1) < _3140)\n        {\n            _3299 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3299 = 1.0;\n        }\n        s = mix(s, _3299, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _706, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2368, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3407 = _706.fa_ct_b.y > 0.5;\n    bool _3413;\n    if (_3407)\n    {\n        _3413 = _706.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3413 = _3407;\n    }\n    if (_3413)\n    {\n        float _3427 = dot(_706.fa_ct_fwd.xyz, fa_world_pos) + _706.fa_ct_fwd.w;\n        float4 _3435 = float4(fa_world_pos, 1.0);\n        float _3441 = dot(_706.fa_ct_vpw, _3435);\n        if (_3441 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3460 = float2(dot(_706.fa_ct_vpx, _3435), dot(_706.fa_ct_vpy, _3435)) / float2(_3441);\n            float _3465 = (_3460.x * 0.5) + 0.5;\n            float _3469;\n            if (_706.fa_ct_a.y > 0.5)\n            {\n                _3469 = (_3460.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3469 = 0.5 - (_3460.y * 0.5);\n            }\n            bool _3485 = _3465 >= 0.0;\n            bool _3491;\n            if (_3485)\n            {\n                _3491 = _3465 < 1.0;\n            }\n            else\n            {\n                _3491 = _3485;\n            }\n            bool _3497;\n            if (_3491)\n            {\n                _3497 = _3469 >= 0.0;\n            }\n            else\n            {\n                _3497 = _3491;\n            }\n            bool _3503;\n            if (_3497)\n            {\n                _3503 = _3469 < 1.0;\n            }\n            else\n            {\n                _3503 = _3497;\n            }\n            if (_3503)\n            {\n                float4 _3528 = fa_screen_tex.read(uint2(clamp(int2(float2(_3465, _3469) * _706.fa_ct_a.zw), int2(0), int2(_706.fa_ct_a.zw) - int2(1))), 0);\n                bool _3531 = _3528.w > 0.5;\n                bool _3547;\n                if (_3531)\n                {\n                    _3547 = abs(_3427 - _3528.x) <= (((0.00200000009499490261077880859375 * _3427) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3547 = _3531;\n                }\n                if (_3547)\n                {\n                    rt_hit = true;\n                    rt_vis = _3528.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3554 = !rt_hit;\n    bool _3561;\n    if (!_3554)\n    {\n        _3561 = _706.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3561 = _3554;\n    }\n    if (_3561)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _706, fa_shadow_smp, gl_FragCoord, _2368, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3577;\n        if (_706.fa_ct_b.z > 0.5)\n        {\n            _3577 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3577 = rt_vis;\n        }\n        return _3577;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3600 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3603 = _3600.w > 0.5;\n    bool _3613;\n    if (_3603)\n    {\n        _3613 = abs(d - _3600.x) <= tol;\n    }\n    else\n    {\n        _3613 = _3603;\n    }\n    if (_3613)\n    {\n        best = fast::min(best, mod(floor(_3600.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2368, texture2d<float> fa_shadow_tex)\n{\n    bool _2820 = _706.fa_pbr.z < 0.5;\n    bool _2827;\n    if (!_2820)\n    {\n        _2827 = _2368.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2827 = _2820;\n    }\n    if (_2827)\n    {\n        return 1.0;\n    }\n    int param = (int(_2368.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2840 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2841 = _2840.x;\n    if (_2841 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2850 = int(_2841 + 0.5);\n    int param_1 = _2850;\n    float4 _2854 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2850 + 1;\n    float4 _2859 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2862 = _2854.y;\n    if (_2862 > 0.0)\n    {\n        float _2879 = 1.0 - smoothstep(0.75 * _2862, _2862, length(world - _2368.fa_shadow_eye.xyz));\n        fade = _2879;\n        if (_2879 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2854.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2903 = (_2850 + 2) + (face * 6);\n    int param_4 = _2903;\n    int param_5 = _2903 + 1;\n    int param_6 = _2903 + 3;\n    float4 _2917 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2903 + 4;\n    float4 _2922 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2903 + 5;\n    float4 _2927 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2939 = _2927.x * fast::max(dot(_2917, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2944 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2967 = fast::clamp(dot(n, _2917.xyz), -1.0, 1.0);\n    float _2986 = fast::min(sqrt(1.0 - (_2967 * _2967)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2917, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2989 = _2859.y;\n    float _2991;\n    if (_2989 > 0.0)\n    {\n        _2991 = _2989;\n    }\n    else\n    {\n        _2991 = 1.5 * _2939;\n    }\n    float4 _3011 = float4(world + (n * (_2991 * sqrt(1.0 - (_2944 * _2944)))), 1.0);\n    float _3015 = dot(_2917, _3011);\n    float _3018 = _2927.y;\n    if (_3015 < _3018)\n    {\n        return 1.0;\n    }\n    float2 _3033 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3011), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3011)) / float2(_3015);\n    float _3035 = _3033.x;\n    bool _3038 = _3035 < _2922.x;\n    bool _3047;\n    if (!_3038)\n    {\n        _3047 = _3035 > _2922.z;\n    }\n    else\n    {\n        _3047 = _3038;\n    }\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3033.y < _2922.y;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3065;\n    if (!_3056)\n    {\n        _3065 = _3033.y > _2922.w;\n    }\n    else\n    {\n        _3065 = _3056;\n    }\n    if (_3065)\n    {\n        return 1.0;\n    }\n    float _3071 = _2859.x;\n    float _3073;\n    if (_3071 > 0.0)\n    {\n        _3073 = _3071;\n    }\n    else\n    {\n        _3073 = 1.5 * _2939;\n    }\n    float2 param_9 = _3033;\n    float4 param_10 = _2922;\n    float param_11 = _3015 - (_3073 * (1.0 + (0.5 * _2986)));\n    float param_12 = _2939;\n    float param_13 = 1.0;\n    float param_14 = _2927.z * 0.25;\n    float param_15 = (_2939 * fast::min(_2986, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3018, _2927.z);\n    int param_17 = int(_2854.z + 0.5);\n    float param_18 = _2854.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2368, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2368, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3633 = _706.fa_ct_b.w > 0.5;\n    bool _3639;\n    if (_3633)\n    {\n        _3639 = _706.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3639 = _3633;\n    }\n    bool _3645;\n    if (_3639)\n    {\n        _3645 = _2368.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3645 = _3639;\n    }\n    if (_3645)\n    {\n        int param = (int(_2368.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3657 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3658 = _3657.z;\n        if (_3658 > 0.5)\n        {\n            traced = true;\n            float _3671 = dot(_706.fa_ct_fwd.xyz, world) + _706.fa_ct_fwd.w;\n            float _3677 = ((0.00200000009499490261077880859375 * _3671) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3683 = float4(world, 1.0);\n            float _3688 = dot(_706.fa_ct_vpw, _3683);\n            if (_3688 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3705 = float2(dot(_706.fa_ct_vpx, _3683), dot(_706.fa_ct_vpy, _3683)) / float2(_3688);\n                float _3710 = (_3705.x * 0.5) + 0.5;\n                float _3714;\n                if (_706.fa_ct_a.y > 0.5)\n                {\n                    _3714 = (_3705.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3714 = 0.5 - (_3705.y * 0.5);\n                }\n                bool _3730 = _3710 >= 0.0;\n                bool _3736;\n                if (_3730)\n                {\n                    _3736 = _3710 < 1.0;\n                }\n                else\n                {\n                    _3736 = _3730;\n                }\n                bool _3742;\n                if (_3736)\n                {\n                    _3742 = _3714 >= 0.0;\n                }\n                else\n                {\n                    _3742 = _3736;\n                }\n                bool _3748;\n                if (_3742)\n                {\n                    _3748 = _3714 < 1.0;\n                }\n                else\n                {\n                    _3748 = _3742;\n                }\n                if (_3748)\n                {\n                    int2 _3755 = int2(_706.fa_ct_a.zw);\n                    int2 _3766 = clamp(int2(float2(_3710, _3714) * _706.fa_ct_a.zw), int2(0), _3755 - int2(1));\n                    float _3770;\n                    if (_3658 < 1.5)\n                    {\n                        _3770 = 1.0;\n                    }\n                    else\n                    {\n                        _3770 = (_3658 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3785 = fa_screen_tex.read(uint2(_3766), 0);\n                    bool _3788 = _3785.w > 0.5;\n                    bool _3798;\n                    if (_3788)\n                    {\n                        _3798 = abs(_3671 - _3785.x) <= _3677;\n                    }\n                    else\n                    {\n                        _3798 = _3788;\n                    }\n                    if (_3798)\n                    {\n                        best = mod(floor(_3785.z / _3770), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3766 + int2(-1);\n                        int2 param_2 = _3755;\n                        float param_3 = _3671;\n                        float param_4 = _3677;\n                        float param_5 = _3770;\n                        float param_6 = best;\n                        float _3824 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3824;\n                        int2 param_7 = _3766 + int2(0, -1);\n                        int2 param_8 = _3755;\n                        float param_9 = _3671;\n                        float param_10 = _3677;\n                        float param_11 = _3770;\n                        float param_12 = _3824;\n                        float _3839 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3839;\n                        int2 param_13 = _3766 + int2(1, -1);\n                        int2 param_14 = _3755;\n                        float param_15 = _3671;\n                        float param_16 = _3677;\n                        float param_17 = _3770;\n                        float param_18 = _3839;\n                        float _3854 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3854;\n                        int2 param_19 = _3766 + int2(-1, 0);\n                        int2 param_20 = _3755;\n                        float param_21 = _3671;\n                        float param_22 = _3677;\n                        float param_23 = _3770;\n                        float param_24 = _3854;\n                        float _3869 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3869;\n                        int2 param_25 = _3766 + int2(1, 0);\n                        int2 param_26 = _3755;\n                        float param_27 = _3671;\n                        float param_28 = _3677;\n                        float param_29 = _3770;\n                        float param_30 = _3869;\n                        float _3884 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3884;\n                        int2 param_31 = _3766 + int2(-1, 1);\n                        int2 param_32 = _3755;\n                        float param_33 = _3671;\n                        float param_34 = _3677;\n                        float param_35 = _3770;\n                        float param_36 = _3884;\n                        float _3899 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3899;\n                        int2 param_37 = _3766 + int2(0, 1);\n                        int2 param_38 = _3755;\n                        float param_39 = _3671;\n                        float param_40 = _3677;\n                        float param_41 = _3770;\n                        float param_42 = _3899;\n                        float _3914 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3914;\n                        int2 param_43 = _3766 + int2(1);\n                        int2 param_44 = _3755;\n                        float param_45 = _3671;\n                        float param_46 = _3677;\n                        float param_47 = _3770;\n                        float param_48 = _3914;\n                        float _3929 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3929;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3932 = !traced;\n    bool _3939;\n    if (!_3932)\n    {\n        _3939 = _706.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3939 = _3932;\n    }\n    if (_3939)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _706, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2368, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2368, texture2d<float> fa_screen_tex)\n{\n    bool _6091 = _706.fa_ct_a.x < 0.5;\n    bool _6098;\n    if (!_6091)\n    {\n        _6098 = _2368.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6098 = _6091;\n    }\n    if (_6098)\n    {\n        return 1.0;\n    }\n    int param = (int(_2368.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6111 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6112 = _6111.y;\n    float len = _6112;\n    if (_6112 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6124 = length(world - _706.fa_camera_pos.xyz);\n    float _6133 = 1.0 - smoothstep(0.5 * _706.fa_ct_b.x, _706.fa_ct_b.x, _6124);\n    if (_6133 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6139 = len;\n    float _6142 = fast::min(_6139, 0.89999997615814208984375 * dist);\n    len = _6142;\n    float _6147 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6124);\n    float _6152 = _6147 + (0.5 * _6142);\n    float3 _6158 = world + (gn * _6147);\n    float _6160 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _6221;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6175 = (float(k) + _6160) * 0.083333335816860198974609375;\n        float3 _6183 = _6158 + (l * (_6175 * len));\n        float4 _6189 = float4(_6183, 1.0);\n        float _6194 = dot(_706.fa_ct_vpw, _6189);\n        if (_6194 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6212 = float2(dot(_706.fa_ct_vpx, _6189), dot(_706.fa_ct_vpy, _6189)) / float2(_6194);\n        float _6216 = _6212.x * 0.5;\n        float _6217 = _6216 + 0.5;\n        if (_706.fa_ct_a.y > 0.5)\n        {\n            _6221 = (_6212.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6221 = 0.5 - (_6212.y * 0.5);\n        }\n        bool _6237 = _6217 < 0.0;\n        bool _6244;\n        if (!_6237)\n        {\n            _6244 = _6217 >= 1.0;\n        }\n        else\n        {\n            _6244 = _6237;\n        }\n        bool _6251;\n        if (!_6244)\n        {\n            _6251 = _6221 < 0.0;\n        }\n        else\n        {\n            _6251 = _6244;\n        }\n        bool _6258;\n        if (!_6251)\n        {\n            _6258 = _6221 >= 1.0;\n        }\n        else\n        {\n            _6258 = _6251;\n        }\n        if (_6258)\n        {\n            break;\n        }\n        float4 _6282 = fa_screen_tex.read(uint2(clamp(int2(float2(_6217, _6221) * _706.fa_ct_a.zw), int2(0), int2(_706.fa_ct_a.zw) - int2(1))), 0);\n        if (_6282.w < 0.5)\n        {\n            continue;\n        }\n        float _6300 = (dot(_706.fa_ct_fwd.xyz, _6183) + _706.fa_ct_fwd.w) - _6282.x;\n        if ((_6300 > _6147) && (_6300 < _6152))\n        {\n            occ = fast::max(occ, (1.0 - (_6175 * _6175)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6217, 0.5 - _6216), fast::min(_6221, 1.0 - _6221))));\n        }\n    }\n    return 1.0 - (occ * _6133);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2368, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6962 = fa_baked_keep(param, _706, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6962 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _706, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6988 = fa_light_sample_n(param_2, param_3, param_4, _706, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _11187 = _6988.color;\n    float _11188 = _6988.attenuation;\n    float _11189 = _6988.shadow;\n    bool _6991 = _6988.type == 0;\n    if (_6991 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6988.direction;\n        float _7002 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _706, fa_shadow_smp, gl_FragCoord, _2368, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11189 = _7002;\n        _11187 *= _7002;\n    }\n    else\n    {\n        bool _7013 = _6988.type != 0;\n        bool _7019;\n        if (_7013)\n        {\n            _7019 = _11188 > 0.0;\n        }\n        else\n        {\n            _7019 = _7013;\n        }\n        if (_7019)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _706);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6988.direction;\n            float _7038 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _706, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2368, fa_shadow_tex, fa_screen_tex);\n            _11189 = _7038;\n            _11187 *= _7038;\n        }\n    }\n    bool _7048 = _706.fa_ct_a.x > 0.5;\n    bool _7054;\n    if (_7048)\n    {\n        _7054 = _11188 > 0.0;\n    }\n    else\n    {\n        _7054 = _7048;\n    }\n    if (_7054)\n    {\n        float _7061;\n        if (_6991)\n        {\n            _7061 = 1000000000.0;\n        }\n        else\n        {\n            _7061 = _6988._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6988.direction;\n        float param_18 = _7061;\n        float _7079 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _706, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2368, fa_screen_tex);\n        _11189 *= _7079;\n        _11187 *= _7079;\n    }\n    float _7092 = _11188;\n    float _7093 = _7092 * _6962;\n    _11188 = _7093;\n    float3 _7097 = _11187;\n    float3 _7098 = _7097 * _6962;\n    _11187 = _7098;\n    return LightSample{ _6988.direction, _7098, _7093, _11189, _6988._distance, _6988.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7132 = v - (n * dot(v, n));\n    float3 t = _7132;\n    float _7136 = dot(_7132, _7132);\n    float l2 = _7136;\n    if (_7136 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7146;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7146 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7146 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7146;\n        l2 = dot(_7146, _7146);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7533;\n    if ((j == 0) || (j == 7))\n    {\n        _7533 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7543;\n        if ((j == 3) || (j == 4))\n        {\n            _7543 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7543 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7533 = _7543;\n    }\n    float _7564;\n    if ((j == 1) || (j == 2))\n    {\n        _7564 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7573;\n        if ((j == 5) || (j == 6))\n        {\n            _7573 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7573 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7564 = _7573;\n    }\n    return (pc + (ex * _7533)) + (ey * _7564);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7181 = dot(a, a);\n    float _7185 = dot(b, b);\n    if ((_7181 < 1.0000000195414813782625560981111e-24) || (_7185 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7199 = a * rsqrt(_7181);\n    float3 _7204 = b * rsqrt(_7185);\n    float _7208 = dot(_7199, _7204);\n    float _7211 = abs(_7208);\n    float g = (((((((((((0.0416471660137176513671875 * _7211) - 0.1924748718738555908203125) * _7211) + 0.4179156124591827392578125) * _7211) - 0.616057217121124267578125) * _7211) + 0.777722418308258056640625) * _7211) - 0.999542415142059326171875) * _7211) + 1.570791721343994140625;\n    if (_7208 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7208 * _7208), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7199, _7204) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7268 = a.z > 0.0;\n    bool _7272 = b.z > 0.0;\n    if (_7268 && _7272)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7268 != _7272)\n        {\n            float3 _7307 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7307.z = 0.0;\n            if (_7268)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7307;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7307;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7307;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7307;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7356 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7382 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7408 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7434 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7356;\n    float3 param_1 = _7382;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7382;\n    float3 param_7 = _7408;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7408;\n    float3 param_13 = _7434;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7434;\n    float3 param_19 = _7356;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7602 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7620;\n    for (int k = 0; k < (2 * _7602); k++)\n    {\n        bool _7617 = k >= _7602;\n        if (_7617)\n        {\n            _7620 = k - _7602;\n        }\n        else\n        {\n            _7620 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7602 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7666 = 2 * _7620;\n            int param_4 = _7666 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7666 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7666 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7617));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7714 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7617)\n        {\n            float2 _11457 = sum;\n            _11457.y = _11457.y + _7714;\n            sum = _11457;\n        }\n        else\n        {\n            float2 _11460 = sum;\n            _11460.x = _11460.x + _7714;\n            sum = _11460;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7738 = fa_light_base(param, _706);\n    int param_1 = _7738;\n    int param_2 = _7738 + 1;\n    int param_3 = _7738 + 2;\n    int param_4 = _7738 + 4;\n    float4 _7760 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7738 + 5;\n    float4 _7765 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7738 + 6;\n    float4 _7770 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7771 = _7770.w;\n    float3 _7776 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7778 = _7771 < 1.5;\n    bool _7785;\n    if (_7778)\n    {\n        _7785 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7776) >= 0.0;\n    }\n    else\n    {\n        _7785 = _7778;\n    }\n    if (_7785)\n    {\n        return float3(0.0);\n    }\n    bool _7794 = (_7771 > 0.5) && _7778;\n    float _7798 = _7794 ? 1.0539000034332275390625 : 1.0;\n    float3 _7801 = _7760.xyz;\n    float _7803 = _7760.w;\n    float3 _7809 = _7765.xyz;\n    float _7811 = _7765.w;\n    float3 up = _7809 * (_7811 * _7798);\n    float _7817;\n    if (_7794)\n    {\n        _7817 = (3.1415927410125732421875 * _7803) * _7803;\n    }\n    else\n    {\n        _7817 = (4.0 * _7803) * _7811;\n    }\n    if (_7771 > 1.5)\n    {\n        float3 _7843 = cross(_7801, -_7776);\n        float3 perp = _7843;\n        float _7847 = dot(_7843, _7843);\n        float3 _7850;\n        if (_7847 > 1.0000000133514319600180897396058e-10)\n        {\n            _7850 = perp * rsqrt(_7847);\n        }\n        else\n        {\n            _7850 = _7809;\n        }\n        perp = _7850;\n        up = _7850 * _7811;\n    }\n    float _7871 = fast::max(_7817, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7881 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7881;\n    float3 param_10 = n;\n    float3 param_11 = _7776;\n    float3 param_12 = _7881;\n    float3 param_13 = n;\n    float3 param_14 = _7801 * (_7803 * _7798);\n    float3 param_15 = _7881;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7912 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _7912;\n    float2 param_21 = _7912 + float2(64.0, 0.0);\n    float4 _7922 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7771;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7934 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7934.x) + (((f0 * _7922.x) + ((float3(f90) - f0) * _7922.y)) * _7934.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7776, _7776)) + _7871) / _7871) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _706) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5702 = 1.0 / alpha;\n    return ((2.0 + _5702) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5702)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5737 = fast::max(dot(L.nc, l), 0.0);\n    float _5743 = fast::max(dot(L.nc, h), 0.0);\n    float _5752 = ((_5743 * _5743) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5752) * _5752)) * (0.5 / fast::max(mix((2.0 * _5737) * L.coat_ndv, _5737 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5737)) * _5737;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _706, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7971;\n    if (bool(L.sheen_on))\n    {\n        _7971 = L.sheen_scale;\n    }\n    else\n    {\n        _7971 = 1.0;\n    }\n    float3 result = base * (L.keep * _7971);\n    float3 _7984 = fast::normalize(l + v);\n    int param = li;\n    float3 _7995 = fa_light_rgb(param, _706, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8004 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _7984), 0.0);\n        float param_3 = _8004;\n        float param_4 = ndv;\n        result += ((L.sheen * _7995) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8004)) * _8004) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7984;\n        float param_8 = fast::max(dot(v, _7984), 0.0);\n        result += (_7995 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5605 = tdh / at;\n    float _5609 = bdh / ab;\n    float _5621 = ((_5605 * _5605) + (_5609 * _5609)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5621) * _5621);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5805 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5809 = fast::max(_5805 * 0.25, 1.0);\n    float _5831 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5835 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5831) * powr(sqrt(fast::max(1.0 - (_5831 * _5831), 0.0)), _5805)) * (_5805 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5835) * powr(sqrt(fast::max(1.0 - (_5835 * _5835), 0.0)), _5809)) * (_5809 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5882 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5895 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5961 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5961) * _5961);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5895 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5882);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5895;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5895 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5882, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5882));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4867 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4870 = _4867.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4870 * _4870, exp2((-9.27999973297119140625) * ndv)) * _4870) + _4867.y)) + _4867.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4298 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4305 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4312 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4318 = dot(bx.xyz, d);\n    float _4322 = dot(by.xyz, d);\n    float _4326 = dot(bz.xyz, d);\n    float _4332;\n    if (_4318 > 9.9999999747524270787835121154785e-07)\n    {\n        _4332 = (1.0 - _4298) / _4318;\n    }\n    else\n    {\n        float _4346;\n        if (_4318 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4346 = ((-1.0) - _4298) / _4318;\n        }\n        else\n        {\n            _4346 = 1000000015047466219876688855040.0;\n        }\n        _4332 = _4346;\n    }\n    float tx = _4332;\n    float _4363;\n    if (_4322 > 9.9999999747524270787835121154785e-07)\n    {\n        _4363 = (1.0 - _4305) / _4322;\n    }\n    else\n    {\n        float _4376;\n        if (_4322 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4376 = ((-1.0) - _4305) / _4322;\n        }\n        else\n        {\n            _4376 = 1000000015047466219876688855040.0;\n        }\n        _4363 = _4376;\n    }\n    float ty = _4363;\n    float _4392;\n    if (_4326 > 9.9999999747524270787835121154785e-07)\n    {\n        _4392 = (1.0 - _4312) / _4326;\n    }\n    else\n    {\n        float _4405;\n        if (_4326 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4405 = ((-1.0) - _4312) / _4326;\n        }\n        else\n        {\n            _4405 = 1000000015047466219876688855040.0;\n        }\n        _4392 = _4405;\n    }\n    float _4417 = tx;\n    float _4420 = (_4417 > 0.0) ? _4417 : 1000000015047466219876688855040.0;\n    tx = _4420;\n    float _4421 = ty;\n    float _4424 = (_4421 > 0.0) ? _4421 : 1000000015047466219876688855040.0;\n    ty = _4424;\n    float _4434 = fast::min(_4420, fast::min(_4424, (_4392 > 0.0) ? _4392 : 1000000015047466219876688855040.0));\n    if (_4434 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4450 = (fa_world_pos + (d * _4434)) - posw.xyz;\n    float3 _4455;\n    if (dot(_4450, _4450) > 1.0000000133514319600180897396058e-10)\n    {\n        _4455 = fast::normalize(_4450);\n    }\n    else\n    {\n        _4455 = d;\n    }\n    return _4455;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4130;\n    if (lv == 0)\n    {\n        _4130 = 0.0;\n    }\n    else\n    {\n        _4130 = res + 2.0;\n    }\n    float _4140;\n    if (lv == 0)\n    {\n        _4140 = 0.0;\n    }\n    else\n    {\n        _4140 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4130, _4140)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4186;\n    if (res > 64.5)\n    {\n        _4186 = 5.0;\n    }\n    else\n    {\n        _4186 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4201 = fast::clamp(rough, 0.0, 1.0) * (_4186 - 1.0);\n    int _4208 = int(fast::min(floor(_4201), _4186 - 2.0));\n    float _4213 = _4201 - float(_4208);\n    float3 param = d;\n    float2 _4217 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4208;\n    float2 param_4 = _4217;\n    float3 _4227 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4213 < 0.00200000009499490261077880859375)\n    {\n        return _4227;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4208 + 1;\n    float2 param_8 = _4217;\n    return mix(_4227, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4213));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _706, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4481 = (1.0 - _706.fa_rpa_tile.w) - _706.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4485 = _4481 > 0.0005000000237487256526947021484375;\n    bool _4492;\n    if (_4485)\n    {\n        _4492 = _706.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4492 = _4485;\n    }\n    if (_4492)\n    {\n        float _4498 = rough * rough;\n        float _4529 = 0.60000002384185791015625 * _4498;\n        outc = mix(mix(_706.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_706.fa_env_horizon.xyz, _706.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4498)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4529, 0.0500000007450580596923828125 + _4529, d.y))), ((_706.fa_env_sky.xyz + _706.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4498 * 0.60000002384185791015625)) * _4481;\n    }\n    float4 _4593;\n    float4 _4614;\n    float4 _4628;\n    float4 _4642;\n    float4 _4656;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _706.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4481;\n        bool _4583;\n        if (_4485)\n        {\n            _4583 = _706.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4583 = _4485;\n        }\n        bool run = _4583;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4593 = _706.fa_rpa_tile;\n            }\n            else\n            {\n                _4593 = _706.fa_rpb_tile;\n            }\n            origin = _4593.xy;\n            res = _4593.z;\n            wgt = _4593.w;\n            run = _4593.w > 0.0;\n            if (t == 1)\n            {\n                _4614 = _706.fa_rpa_pos;\n            }\n            else\n            {\n                _4614 = _706.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4628 = _706.fa_rpa_bx;\n            }\n            else\n            {\n                _4628 = _706.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4642 = _706.fa_rpa_by;\n            }\n            else\n            {\n                _4642 = _706.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4656 = _706.fa_rpa_bz;\n            }\n            else\n            {\n                _4656 = _706.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4614;\n                float4 param_2 = _4628;\n                float4 param_3 = _4642;\n                float4 param_4 = _4656;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_706);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _706, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5425 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5425, _5425) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5425), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5453;\n            if (L.aniso >= 0.0)\n            {\n                _5453 = L.b;\n            }\n            else\n            {\n                _5453 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5453, v), _5453), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5484 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5484.x) + (float3(L.f90) * _5484.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5554 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5554.x) + _5554.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _706, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _706)\n{\n    return fast::max(floor(_706.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _706)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _706).y;\n    }\n    return float2(_706.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _706, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6404 = fa_xm_size(param, _706);\n    int param_1 = k;\n    float2 _6408 = fa_xm_origin(param_1, _706);\n    float2 _6414 = (uv * _6404) - float2(0.5);\n    float2 _6417 = fract(_6414);\n    float2 _6420 = floor(_6414);\n    float2 param_2 = _6404;\n    float2 param_3 = _6408;\n    float2 param_4 = _6420;\n    float2 param_5 = _6404;\n    float2 param_6 = _6408;\n    float2 param_7 = _6420 + float2(1.0, 0.0);\n    float2 param_8 = _6404;\n    float2 param_9 = _6408;\n    float2 param_10 = _6420 + float2(0.0, 1.0);\n    float2 param_11 = _6404;\n    float2 param_12 = _6408;\n    float2 param_13 = _6420 + float2(1.0);\n    float3 _6462 = float3(_6417.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6462), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6462), float3(_6417.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _706, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6481 = fast::max(_706.fa_tr_b.w - 1.0, 0.0);\n    float _6485 = fast::clamp(lod, 0.0, _6481);\n    int _6489 = int(floor(_6485));\n    int param = _6489;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _706, fa_shadow_smp, fa_screen_tex);\n    float _6499 = float(_6489);\n    float _6500 = _6485 - _6499;\n    bool _6502 = _6500 > 0.001000000047497451305389404296875;\n    bool _6509;\n    if (_6502)\n    {\n        _6509 = _6499 < _6481;\n    }\n    else\n    {\n        _6509 = _6502;\n    }\n    if (_6509)\n    {\n        int param_2 = _6489 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _706, fa_shadow_smp, fa_screen_tex), float3(_6500));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _706, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6535 = fa_env_brdf(param, param_1);\n    float3 _6559 = ((float3(1.0) - fast::clamp((f0 * _6535.x) + (float3(f90) * _6535.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6559;\n    float _6565 = fast::max(s.thickness, 0.0);\n    bool _6570 = _6565 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6570)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6565);\n    }\n    bool _6595 = _706.fa_tr_a.w > 1.5;\n    bool _6601;\n    if (_6595)\n    {\n        _6601 = _706.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6601 = _6595;\n    }\n    bool _6608;\n    if (!_6601)\n    {\n        _6608 = _706.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6608 = _6601;\n    }\n    if (_6608)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6623 = float4(fa_world_pos, 1.0);\n    float _6628 = dot(_706.fa_ct_vpw, _6623);\n    float2 uv0 = float2(0.5);\n    if (_6628 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6646 = float2(dot(_706.fa_ct_vpx, _6623), dot(_706.fa_ct_vpy, _6623)) / float2(_6628);\n        float _6654;\n        if (_706.fa_ct_a.y > 0.5)\n        {\n            _6654 = (_6646.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6654 = 0.5 - (_6646.y * 0.5);\n        }\n        uv0 = float2((_6646.x * 0.5) + 0.5, _6654);\n    }\n    if (_706.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6675 = fa_xm_size(param_2, _706);\n        float2 _6683 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6675);\n        if (fa_screen_tex.read(uint2(int2(_6683)), 0).w > 0.5)\n        {\n            int _6703 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6726 = abs(dx) > _6703;\n                    bool _6734;\n                    if (!_6726)\n                    {\n                        _6734 = abs(dy) > _6703;\n                    }\n                    else\n                    {\n                        _6734 = _6726;\n                    }\n                    if (_6734)\n                    {\n                        continue;\n                    }\n                    float4 _6755 = fa_screen_tex.read(uint2(int2(fast::clamp(_6683 + float2(float(dx), float(dy)), float2(0.0), _6675 - float2(1.0)))), 0);\n                    if (_6755.w > 0.5)\n                    {\n                        acc += _6755.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6559 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6570)\n    {\n        float4 _6803 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6565), 1.0);\n        float _6808 = dot(_706.fa_ct_vpw, _6803);\n        uv = float2(0.5);\n        if (_6808 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6825 = float2(dot(_706.fa_ct_vpx, _6803), dot(_706.fa_ct_vpy, _6803)) / float2(_6808);\n            float _6833;\n            if (_706.fa_ct_a.y > 0.5)\n            {\n                _6833 = (_6825.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6833 = 0.5 - (_6825.y * 0.5);\n            }\n            uv = float2((_6825.x * 0.5) + 0.5, _6833);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_706.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _706, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2368)\n{\n    if (_2368.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3327 = int(_2368.fa_shadow_cfg.x + 0.5);\n    float _3337 = dot(world - _2368.fa_shadow_eye.xyz, _2368.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3342 = _3327 > 0;\n    bool _3351;\n    if (_3342)\n    {\n        int param = _3327 - 1;\n        _3351 = _3337 <= fa_shadow_split_at(param, _2368);\n    }\n    else\n    {\n        _3351 = _3342;\n    }\n    if (_3351)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3357 = _3327 > 1;\n        bool _3364;\n        if (_3357)\n        {\n            _3364 = _3337 > _2368.fa_shadow_split.x;\n        }\n        else\n        {\n            _3364 = _3357;\n        }\n        if (_3364)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3370 = _3327 > 2;\n        bool _3377;\n        if (_3370)\n        {\n            _3377 = _3337 > _2368.fa_shadow_split.y;\n        }\n        else\n        {\n            _3377 = _3370;\n        }\n        if (_3377)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3383 = _3327 > 3;\n        bool _3390;\n        if (_3383)\n        {\n            _3390 = _3337 > _2368.fa_shadow_split.z;\n        }\n        else\n        {\n            _3390 = _3383;\n        }\n        if (_3390)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8156 = int2(frag) & int2(3);\n    int _8159 = _8156.x;\n    int _8162 = _8156.y;\n    int _8163 = _8162 & 1;\n    int _8176 = _8162 >> 1;\n    return (float((4 * ((2 * ((_8159 & 1) ^ _8163)) + _8163)) + ((2 * ((_8159 >> 1) ^ _8176)) + _8176)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _706, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8199 = _706.fa_retro.z > 0.5;\n    if (_8199)\n    {\n        float3 param = c;\n        float3 _8204 = fa_linear_to_srgb(param);\n        c = _8204;\n    }\n    float _8209 = exp2(_706.fa_retro.x) - 1.0;\n    float _8214;\n    if (_706.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8214 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8214 = 0.5;\n    }\n    c = floor((c * _8209) + float3(_8214)) / float3(_8209);\n    if (_8199)\n    {\n        float3 param_2 = c;\n        float3 _8240 = fa_srgb_to_linear(param_2);\n        c = _8240;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _706 [[buffer(1)]], constant fa_material& _8072 [[buffer(5)]], constant fa_shadows& _2368 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    float3 _10708 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _10708 = -_10708;\n    }\n    float2 param = in.fa_uv;\n    float2 _9978 = fa_retro_uv(param, _706, gl_FragCoord);\n    float3 _9988 = fast::normalize(_706.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _706, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _10708, in.fa_world_tangent, _9978, in.fa_vertex_color, _9988, short(gl_FrontFacing) };\n    Surface _9996 = fa_standard_surface(param_2, _706, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10739 = _9996.albedo;\n    float _10740 = _9996.alpha;\n    float3 _10741 = _9996.normal;\n    float _10742 = _9996.metallic;\n    float _10743 = _9996.roughness;\n    float _10744 = _9996.occlusion;\n    float3 _10745 = _9996.emission;\n    float _10746 = _9996.clearcoat;\n    float _10747 = _9996.clearcoat_roughness;\n    float3 _10748 = _9996.sheen_color;\n    float _10749 = _9996.sheen_roughness;\n    float _10750 = _9996.anisotropy;\n    float _10751 = _9996.anisotropy_rotation;\n    float _10752 = _9996.specular;\n    float _10753 = _9996.ior;\n    float3 _10754 = _9996.specular_color;\n    float _10755 = _9996.transmission;\n    float _10756 = _9996.thickness;\n    float3 _10757 = _9996.attenuation_color;\n    float _10758 = _9996.attenuation_distance;\n    float _10759 = _9996.hair;\n    float _10760 = _9996.hair_shift;\n    float _10761 = _9996.hair_secondary_shift;\n    float3 _10762 = _9996.hair_secondary_color;\n    float _10763 = _9996.hair_wrap;\n    float2 _10764 = _9996.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _10708, in.fa_world_tangent, _9978, in.fa_vertex_color, _9988, short(gl_FrontFacing) };\n    Surface param_4 = _9996;\n    surface(param_3, param_4, tint, _8072);\n    _10739 = param_4.albedo;\n    _10740 = param_4.alpha;\n    _10741 = param_4.normal;\n    _10742 = param_4.metallic;\n    _10743 = param_4.roughness;\n    _10744 = param_4.occlusion;\n    _10745 = param_4.emission;\n    _10746 = param_4.clearcoat;\n    _10747 = param_4.clearcoat_roughness;\n    _10748 = param_4.sheen_color;\n    _10749 = param_4.sheen_roughness;\n    _10750 = param_4.anisotropy;\n    _10751 = param_4.anisotropy_rotation;\n    _10752 = param_4.specular;\n    _10753 = param_4.ior;\n    _10754 = param_4.specular_color;\n    _10755 = param_4.transmission;\n    _10756 = param_4.thickness;\n    _10757 = param_4.attenuation_color;\n    _10758 = param_4.attenuation_distance;\n    _10759 = param_4.hair;\n    _10760 = param_4.hair_shift;\n    _10761 = param_4.hair_secondary_shift;\n    _10762 = param_4.hair_secondary_color;\n    _10763 = param_4.hair_wrap;\n    _10764 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _10708;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _706, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10739 = param_7;\n    _10741 = param_8;\n    if (_706.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _10739, _10740, _10741, _10742, _10743, _10744, _10745, _10746, _10747, _10748, _10749, _10750, _10751, _10752, _10753, _10754, _10755, _10756, _10757, _10758, _10759, _10760, _10761, _10762, _10763, _10764 };\n        float3 param_10 = _10708;\n        fa_apply_weather(param_9, param_10, _706, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _10739 = param_9.albedo;\n        _10740 = param_9.alpha;\n        _10741 = param_9.normal;\n        _10742 = param_9.metallic;\n        _10743 = param_9.roughness;\n        _10744 = param_9.occlusion;\n        _10745 = param_9.emission;\n        _10746 = param_9.clearcoat;\n        _10747 = param_9.clearcoat_roughness;\n        _10748 = param_9.sheen_color;\n        _10749 = param_9.sheen_roughness;\n        _10750 = param_9.anisotropy;\n        _10751 = param_9.anisotropy_rotation;\n        _10752 = param_9.specular;\n        _10753 = param_9.ior;\n        _10754 = param_9.specular_color;\n        _10755 = param_9.transmission;\n        _10756 = param_9.thickness;\n        _10757 = param_9.attenuation_color;\n        _10758 = param_9.attenuation_distance;\n        _10759 = param_9.hair;\n        _10760 = param_9.hair_shift;\n        _10761 = param_9.hair_secondary_shift;\n        _10762 = param_9.hair_secondary_color;\n        _10763 = param_9.hair_wrap;\n        _10764 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_706.fa_emissive.w > 0.5)\n    {\n        result = _10739;\n    }\n    else\n    {\n        float3 _10048 = fast::normalize(_10741);\n        float _10055 = fast::clamp(_10742, 0.0, 1.0);\n        float _10059 = fast::clamp(_10743, 0.0500000007450580596923828125, 1.0);\n        float _10063 = _10059 * _10059;\n        float _10067 = _10063 * _10063;\n        float _10072 = fast::max(dot(_10048, _9988), 9.9999997473787516355514526367188e-05);\n        float _10078 = 1.0 - _10055;\n        float _10079 = fast::clamp(_10755, 0.0, 1.0) * _10078;\n        float3 _10088 = (_10739 * _10078) * (1.0 - _10079);\n        float3 _10095 = mix(float3(0.039999999105930328369140625), _10739, float3(_10055));\n        float3 f0 = _10095;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _10708, in.fa_world_tangent, _9978, in.fa_vertex_color, _9988, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _10739, _10740, _10741, _10742, _10743, _10744, _10745, _10746, _10747, _10748, _10749, _10750, _10751, _10752, _10753, _10754, _10755, _10756, _10757, _10758, _10759, _10760, _10761, _10762, _10763, _10764 };\n        float3 param_13 = _10048;\n        float3 param_14 = _9988;\n        float param_15 = _10055;\n        float param_16 = _10059;\n        float3 param_17 = _10095;\n        FaLayers _10111 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10048;\n        float3 lit = (fa_indirect_diffuse(param_18, _706, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10088) * _10744;\n        if (_10111.on)\n        {\n            lit *= _10111.base_scale;\n        }\n        int _10133 = fa_cl_ndir + fa_cl_local;\n        float _10198;\n        for (int ln = 0; ln < _10133; ln++)\n        {\n            int param_19 = ln;\n            int _10146 = fa_cl_light(param_19, _706, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _10146;\n            if (fa_baked_keep(param_20, _706, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _10146;\n            float3 param_22 = in.fa_world_pos;\n            float3 param_23 = _10708;\n            LightSample _10162 = fa_light_shadowed(param_21, param_22, param_23, fa_rt_slope, _706, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2368, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _10170 = fast::max(dot(_10048, _10162.direction), 0.0);\n            float _10176 = _10162.attenuation * _10162.shadow;\n            float3 _10181 = fast::normalize(_10162.direction + _9988);\n            float _10186 = fast::max(dot(_10048, _10181), 0.0);\n            float _10191 = fast::max(dot(_9988, _10181), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10111.on)\n                {\n                    _10198 = _10111.f90;\n                }\n                else\n                {\n                    _10198 = 1.0;\n                }\n                int param_24 = _10146;\n                float3 param_25 = in.fa_world_pos;\n                float3 param_26 = _10048;\n                float3 param_27 = _9988;\n                float3 param_28 = _10088;\n                float3 param_29 = f0;\n                float param_30 = _10198;\n                float param_31 = _10059;\n                float param_32 = _10072;\n                float param_33 = _10176;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33, _706, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_10111.on)\n                {\n                    FaLayers param_34 = _10111;\n                    float3 param_35 = area;\n                    int param_36 = _10146;\n                    float3 param_37 = _10048;\n                    float3 param_38 = _9988;\n                    float3 param_39 = _10162.direction;\n                    float param_40 = _10072;\n                    float param_41 = _10176;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, _706, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10111.on)\n                {\n                    FaLayers param_42 = _10111;\n                    float3 param_43 = _10088;\n                    float3 param_44 = f0;\n                    float3 param_45 = _10048;\n                    float3 param_46 = _9988;\n                    float3 param_47 = _10162.direction;\n                    float3 param_48 = _10181;\n                    float param_49 = _10170;\n                    float param_50 = _10072;\n                    float param_51 = _10186;\n                    float param_52 = _10191;\n                    float param_53 = _10063;\n                    float param_54 = _10067;\n                    int param_55 = _10146;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55, _706, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10176));\n                }\n                else\n                {\n                    float _10300 = ((_10186 * _10186) * (_10067 - 1.0)) + 1.0;\n                    int param_56 = _10146;\n                    lit += (((_10088 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10191, 5.0))) * (((_10067 / ((3.1415927410125732421875 * _10300) * _10300)) * (0.5 / fast::max(mix((2.0 * _10170) * _10072, _10170 + _10072, _10063), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10170))) * (fa_light_rgb(param_56, _706, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10170 * _10176));\n                }\n            }\n        }\n        FaLayers param_57 = _10111;\n        float3 param_58 = _10048;\n        float3 param_59 = _9988;\n        float3 param_60 = f0;\n        float param_61 = _10059;\n        float param_62 = _10744;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62, _706, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_10079 > 0.0)\n        {\n            float _10379;\n            if (_10111.on)\n            {\n                _10379 = _10111.f90;\n            }\n            else\n            {\n                _10379 = 1.0;\n            }\n            float _10387;\n            if (_10111.on)\n            {\n                _10387 = _10111.base_scale;\n            }\n            else\n            {\n                _10387 = 1.0;\n            }\n            Surface param_63 = Surface{ _10739, _10740, _10741, _10742, _10743, _10744, _10745, _10746, _10747, _10748, _10749, _10750, _10751, _10752, _10753, _10754, _10755, _10756, _10757, _10758, _10759, _10760, _10761, _10762, _10763, _10764 };\n            float3 param_64 = _10048;\n            float3 param_65 = _9988;\n            float param_66 = _10059;\n            float3 param_67 = f0;\n            float param_68 = _10379;\n            float param_69 = _10387;\n            float param_70 = _10079;\n            float param_71 = fa_tr_blend;\n            float3 _10411 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71, _706, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_71;\n            lit += _10411;\n        }\n        result = lit;\n    }\n    float3 _10418 = result;\n    float3 _10419 = _10418 + _10745;\n    result = _10419;\n    float3 param_72 = _10419;\n    float3 param_73 = in.fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73, _2368);\n    bool _10428 = _706.fa_fog.w > 0.0;\n    bool _10435;\n    if (!_10428)\n    {\n        _10435 = _706.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10435 = _10428;\n    }\n    if (_10435)\n    {\n        float3 _10444 = in.fa_world_pos - _706.fa_camera_pos.xyz;\n        float _10450 = dot(_10444, _706.fa_fog_c.xyz);\n        bool _10454 = _706.fa_fog_c.w > 0.5;\n        float _10455;\n        if (_10454)\n        {\n            _10455 = _10450;\n        }\n        else\n        {\n            _10455 = length(_10444);\n        }\n        float _10467 = _10455 - _706.fa_fog_b.x;\n        if (_10467 > 0.0)\n        {\n            float _10476 = _706.fa_fog.w * _10467;\n            float tau = _10476 * _10476;\n            if (_706.fa_fog_b.y > 0.0)\n            {\n                float _10492;\n                if (_10454)\n                {\n                    _10492 = in.fa_world_pos.y - (_706.fa_fog_c.y * _10450);\n                }\n                else\n                {\n                    _10492 = _706.fa_camera_pos.y;\n                }\n                float _10513 = mix(_10492, in.fa_world_pos.y, fast::clamp(_706.fa_fog_b.x / _10455, 0.0, 1.0));\n                float _10517 = in.fa_world_pos.y - _10513;\n                float _10522 = _10513 - _706.fa_fog_b.z;\n                float _10527 = in.fa_world_pos.y - _706.fa_fog_b.z;\n                bool _10530 = _10522 <= 0.0;\n                bool _10531 = !_10530;\n                bool _10537;\n                if (_10531)\n                {\n                    _10537 = _706.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10537 = _10530;\n                }\n                float _10538;\n                if (_10537)\n                {\n                    _10538 = _706.fa_fog_b.y;\n                }\n                else\n                {\n                    _10538 = _706.fa_fog_b.y * exp(-fast::min(_706.fa_fog_b.w * _10522, 80.0));\n                }\n                bool _10565;\n                if (_10531)\n                {\n                    _10565 = _706.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10565 = _10530;\n                }\n                float _10566;\n                if (_10565)\n                {\n                    _10566 = _706.fa_fog_b.y * _10522;\n                }\n                else\n                {\n                    _10566 = (_706.fa_fog_b.y * (1.0 - exp(-fast::min(_706.fa_fog_b.w * _10522, 80.0)))) / _706.fa_fog_b.w;\n                }\n                bool _10591 = _10527 <= 0.0;\n                bool _10598;\n                if (!_10591)\n                {\n                    _10598 = _706.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10598 = _10591;\n                }\n                float _10599;\n                if (_10598)\n                {\n                    _10599 = _706.fa_fog_b.y * _10527;\n                }\n                else\n                {\n                    _10599 = (_706.fa_fog_b.y * (1.0 - exp(-fast::min(_706.fa_fog_b.w * _10527, 80.0)))) / _706.fa_fog_b.w;\n                }\n                float _10626;\n                if (abs(_10517) < 0.001000000047497451305389404296875)\n                {\n                    _10626 = _10538;\n                }\n                else\n                {\n                    _10626 = (_10599 - _10566) / _10517;\n                }\n                tau += (_10467 * fast::max(_10626, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_706.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10455 - _706.fa_retro_b.x) / fast::max(_706.fa_retro_b.y - _706.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _706.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10679 = 1.0 - fa_tr_blend;\n        result /= float3(_10679);\n        _10740 *= _10679;\n    }\n    if (_706.fa_retro.x > 0.0)\n    {\n        float3 param_74 = result;\n        float3 _10696 = fa_retro_depth(param_74, _706, gl_FragCoord);\n        result = _10696;\n    }\n    out.fa_frag_color = float4(result, _10740);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_68",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_706",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2368",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8072",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _350, thread uint& gl_VertexIndex)\n{\n    int _353 = int(_350.fa_skin_info.y);\n    if (_353 < 0)\n    {\n        return;\n    }\n    int param = _353;\n    float4 _362 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _368 = min(int(_362.x), 64);\n    int _372 = int(_362.y);\n    int _377 = max(int(_362.z), 1);\n    int _381 = int(_362.w);\n    int _384 = _381 & 1;\n    int _385 = 1 + _384;\n    int _389 = _385 + ((_381 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _372)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _429;\n    for (int i = 0; i < _368; i++)\n    {\n        int param_1 = (_353 + 1) + (i >> 1);\n        float4 _424 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _429 = _424.xy;\n        }\n        else\n        {\n            _429 = _424.zw;\n        }\n        int _447 = ((int(_429.x) * _372) + int(gl_VertexIndex)) * _389;\n        int param_2 = _447;\n        int param_3 = _377;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _429.y);\n        if (shading)\n        {\n            if (_384 != 0)\n            {\n                int param_4 = _447 + 1;\n                int param_5 = _377;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _429.y);\n            }\n            if ((_381 & 2) != 0)\n            {\n                int param_6 = _447 + _385;\n                int param_7 = _377;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _429.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _506 = tangent;\n    float3 _508 = _506.xyz + dt;\n    tangent.x = _508.x;\n    tangent.y = _508.y;\n    tangent.z = _508.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _350, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _350, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _101 = _93.fa_retro.x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / float2(_126)) * _122) + float2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _150;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _540 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float2 _712 = _540.uv;\n    VertexData param_6 = _540;\n    vertex0(param_6, raise);\n    _712 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _93.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _573 = fa_retro_snap(param_7, _93);\n    float2 param_8 = _712;\n    float4 param_9 = _573;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _93);\n    gl_Position = _573;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _350 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _350, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _93, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "inst_name": "_350",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_706",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2368",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8072",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _160 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_160 >> 16) & 255), float((_160 >> 8) & 255), float(_160 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _331)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_331.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _360 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _360;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _360 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _360 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _80)\n{\n    float3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _225 = (dot(model[0].xyz, _221) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _225, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _225), texcoord0 * _80.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _80)\n{\n    bool _88 = _80.fa_retro.x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        float2 _109 = float2(_80.fa_retro.x * _80.fa_retro.y, _80.fa_retro.x) * 0.5;\n        float4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        float2 _125 = (floor(((_110.xy / float2(_113)) * _109) + float2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _80)\n{\n    float2 _137;\n    if (_80.fa_retro.z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _80, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _454 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _80);\n    float2 _622 = _454.uv;\n    VertexData param_6 = _454;\n    vertex0(param_6, raise);\n    _622 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _80.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _487 = fa_retro_snap(param_7, _80);\n    float2 param_8 = _622;\n    float4 param_9 = _487;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _80);\n    gl_Position = _487;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _80 [[buffer(0)]], constant fa_skin& _331 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _580 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _331);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _580;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _80, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "inst_name": "_80",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_331",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_706",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2368",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8072",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _350, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _478 = int(_350.fa_skin_info.y);\n    if (_478 < 0)\n    {\n        return;\n    }\n    int param = _478;\n    float4 _487 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _493 = min(int(_487.x), 64);\n    int _497 = int(_487.y);\n    int _502 = max(int(_487.z), 1);\n    int _506 = int(_487.w);\n    int _509 = _506 & 1;\n    int _510 = 1 + _509;\n    int _514 = _510 + ((_506 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _497)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _554;\n    for (int i = 0; i < _493; i++)\n    {\n        int param_1 = (_478 + 1) + (i >> 1);\n        float4 _549 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _554 = _549.xy;\n        }\n        else\n        {\n            _554 = _549.zw;\n        }\n        int _572 = ((int(_554.x) * _497) + int(gl_VertexIndex)) * _514;\n        int param_2 = _572;\n        int param_3 = _502;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _554.y);\n        if (shading)\n        {\n            if (_509 != 0)\n            {\n                int param_4 = _572 + 1;\n                int param_5 = _502;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _554.y);\n            }\n            if ((_506 & 2) != 0)\n            {\n                int param_6 = _572 + _510;\n                int param_7 = _502;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _554.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _631 = tangent;\n    float3 _633 = _631.xyz + dt;\n    tangent.x = _633.x;\n    tangent.y = _633.y;\n    tangent.z = _633.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _350, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _350, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _350)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_350.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _379 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _379;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _379 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _379 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _99)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _99.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _99)\n{\n    bool _107 = _99.fa_retro.x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_99.fa_retro.x * _99.fa_retro.y, _99.fa_retro.x) * 0.5;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / float2(_132)) * _128) + float2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _99)\n{\n    float2 _156;\n    if (_99.fa_retro.z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _99, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _665 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _99);\n    float2 _848 = _665.uv;\n    VertexData param_6 = _665;\n    vertex0(param_6, raise);\n    _848 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _99.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _698 = fa_retro_snap(param_7, _99);\n    float2 param_8 = _848;\n    float4 param_9 = _698;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _99);\n    gl_Position = _698;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _99 [[buffer(0)]], constant fa_skin& _350 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _350, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _811 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _350);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _811;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _99, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "inst_name": "_99",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_350",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_706",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2368",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8072",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _86)\n{\n    return _86.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _86)\n{\n    float3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * _86.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _86)\n{\n    bool _94 = _86.fa_retro.x > 0.0;\n    bool _101;\n    if (_94)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _94;\n    }\n    if (_101)\n    {\n        float2 _115 = float2(_86.fa_retro.x * _86.fa_retro.y, _86.fa_retro.x) * 0.5;\n        float4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        float2 _131 = (floor(((_116.xy / float2(_119)) * _115) + float2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _86)\n{\n    float2 _143;\n    if (_86.fa_retro.z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _86, thread float& raise, constant fa_vel_params& _364, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _368;\n    if (has_prev)\n    {\n        _368 = _364.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _368 = has_prev;\n    }\n    fa_vtime = fa_time_now(_86);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _383 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _86);\n    float2 _646 = _383.uv;\n    VertexData param_6 = _383;\n    vertex0(param_6, raise);\n    _646 = param_6.uv;\n    float4 _398 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _86.fa_view_proj * _398;\n    float4 _419 = fa_retro_snap(param_7, _86);\n    float2 param_8 = _646;\n    float4 param_9 = _419;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _86);\n    fa_pre_depth = -(_86.fa_light_vp * _398).z;\n    fa_pre_r0 = float3(_86.fa_light_vp[0].x, _86.fa_light_vp[1].x, _86.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_86.fa_light_vp[0].y, _86.fa_light_vp[1].y, _86.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_86.fa_light_vp[0].z, _86.fa_light_vp[1].z, _86.fa_light_vp[2].z);\n    gl_Position = _419;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_368)\n    {\n        fa_vtime.x = _364.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _86);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_364.fa_vel_vp * _398).xyw);\n        fa_vel_prev = float3((_364.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _86 [[buffer(0)]], constant fa_vel_params& _364 [[buffer(2)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _86, raise, _364, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _234, thread float4& gl_FragCoord)\n{\n    float2 _239;\n    if (_234.fa_retro_b.z > 0.5)\n    {\n        _239 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _239 = uv;\n    }\n    return _239;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _217 = fa_linear_to_srgb(param);\n        c = _217;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _226 = fa_srgb_to_linear(param_1);\n            c = _226;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _68;\n    if (bool(i.front_facing))\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_68, _92) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _234, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n    float param = _234.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _291 = fa_tex_fix(param_2, param_3);\n    float4 _972 = base_t;\n    _972.x = _291.x;\n    _972.y = _291.y;\n    _972.z = _291.z;\n    base_t = _972;\n    float4 _307 = (_972 * _234.fa_base_color) * i.vertex_color;\n    float3 _915 = i.world_normal;\n    float2 _938 = float2(0.0);\n    if (_234.fa_maps.z > 0.5)\n    {\n        float param_4 = _234.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _345 = fa_tex_fix(param_6, param_7);\n        float3 m = (_345 * 2.0) - float3(1.0);\n        bool _353 = _234.fa_layers_f.w > 0.5;\n        bool _360;\n        if (_353)\n        {\n            _360 = _234.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _360 = _353;\n        }\n        if (_360)\n        {\n            _938 = m.xy;\n        }\n        else\n        {\n            float3 _369 = m;\n            float2 _371 = _369.xy * _234.fa_maps.x;\n            float3 _980 = _369;\n            _980.x = _371.x;\n            _980.y = _371.y;\n            m = _980;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _980;\n            _915 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n    float param_10 = _234.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _402 = fa_tex_fix(param_12, param_13);\n    float4 _983 = mrt;\n    _983.x = _402.x;\n    _983.y = _402.y;\n    _983.z = _402.z;\n    mrt = _983;\n    float4 _434 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n    float param_14 = _234.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _434.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _446 = fa_tex_fix(param_16, param_17);\n    float param_18 = _234.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _478 = fa_tex_fix(param_20, param_21);\n    float _920 = _234.fa_layers_a.x;\n    float _921 = _234.fa_layers_a.y;\n    float _924 = _234.fa_layers_a.z;\n    float _923 = _234.fa_layers_b.w;\n    float _926 = _234.fa_layers_c.x;\n    if (_234.fa_layers_c.z > 0.5)\n    {\n        if (mod(_234.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _920 *= _446.y;\n            _921 *= _446.z;\n            _923 *= _434.w;\n        }\n        if (_234.fa_layers_c.z > 1.5)\n        {\n            _924 *= mrt.x;\n            _926 *= mrt.w;\n        }\n    }\n    return Surface{ _307.xyz, _307.w, _915, fast::clamp(_234.fa_pbr.x * _402.z, 0.0, 1.0), fast::clamp(_234.fa_pbr.y * _402.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_234.fa_maps.y * (_446.x - 1.0)), _234.fa_emissive.xyz + (_234.fa_model_emissive.xyz * _478), _920, _921, _234.fa_layers_b.xyz, _923, _924, _234.fa_layers_a.w, _926, _234.fa_layers_c.y, _234.fa_layers_d.xyz, _234.fa_tr_a.x, _234.fa_tr_a.y, _234.fa_tr_b.xyz, _234.fa_tr_a.z, _234.fa_layers_e.x, _234.fa_layers_e.y, _234.fa_layers_e.z, _234.fa_layers_f.xyz, _234.fa_layers_e.w, _938 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _147)\n{\n    s.emission += ((tint.xyz * tint.w) * _147.boost);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _234 [[buffer(1)]], constant fa_material& _147 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    float3 _786 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _786 = -_786;\n    }\n    float2 param = in.fa_uv;\n    float2 _638 = fa_retro_uv(param, _234, gl_FragCoord);\n    float3 _648 = fast::normalize(_234.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _786, in.fa_world_tangent, _638, in.fa_vertex_color, _648, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _786, in.fa_world_tangent, _638, in.fa_vertex_color, _648, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _234, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, tint, _147);\n    float3 _663 = fast::normalize(param_3.normal);\n    float3 _678 = fast::normalize(float3(dot(in.fa_pre_r0, _663), dot(in.fa_pre_r1, _663), dot(in.fa_pre_r2, _663)));\n    float _690 = _678.z;\n    float2 e = _678.xy / float2((abs(_678.x) + abs(_678.y)) + abs(_690));\n    if (_690 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _733 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _740;\n    if (_733)\n    {\n        _740 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _740 = _733;\n    }\n    if (_740)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_86",
            "msl_buffer_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_364",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_147",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _375, thread uint& gl_VertexIndex)\n{\n    int _378 = int(_375.fa_skin_info.y);\n    if (_378 < 0)\n    {\n        return;\n    }\n    int param = _378;\n    float4 _387 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _393 = min(int(_387.x), 64);\n    int _397 = int(_387.y);\n    int _402 = max(int(_387.z), 1);\n    int _406 = int(_387.w);\n    int _409 = _406 & 1;\n    int _410 = 1 + _409;\n    int _414 = _410 + ((_406 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _397)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _454;\n    for (int i = 0; i < _393; i++)\n    {\n        int param_1 = (_378 + 1) + (i >> 1);\n        float4 _449 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _454 = _449.xy;\n        }\n        else\n        {\n            _454 = _449.zw;\n        }\n        int _472 = ((int(_454.x) * _397) + int(gl_VertexIndex)) * _414;\n        int param_2 = _472;\n        int param_3 = _402;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _454.y);\n        if (shading)\n        {\n            if (_409 != 0)\n            {\n                int param_4 = _472 + 1;\n                int param_5 = _402;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _454.y);\n            }\n            if ((_406 & 2) != 0)\n            {\n                int param_6 = _472 + _410;\n                int param_7 = _402;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _454.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _531 = tangent;\n    float3 _533 = _531.xyz + dt;\n    tangent.x = _533.x;\n    tangent.y = _533.y;\n    tangent.z = _533.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _375, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _375, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _116)\n{\n    return _116.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _116)\n{\n    float3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * _116.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _116)\n{\n    bool _123 = _116.fa_retro.x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        float2 _144 = float2(_116.fa_retro.x * _116.fa_retro.y, _116.fa_retro.x) * 0.5;\n        float4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        float2 _160 = (floor(((_145.xy / float2(_148)) * _144) + float2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _116)\n{\n    float2 _172;\n    if (_116.fa_retro.z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _560 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _565 = min(int(_560.x), 64);\n    int _569 = int(_560.y);\n    int _574 = max(int(_560.z), 1);\n    int _578 = int(_560.w);\n    int _586 = (1 + (_578 & 1)) + ((_578 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _569)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _617;\n    for (int i = 0; i < _565; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _612 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _617 = _612.xy;\n        }\n        else\n        {\n            _617 = _612.zw;\n        }\n        int param_2 = ((int(_617.x) * _569) + int(gl_VertexIndex)) * _586;\n        int param_3 = _574;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _617.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _375, thread uint& gl_VertexIndex)\n{\n    int _653 = int(_375.fa_skin_info.z);\n    if (_653 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _653;\n    int param_1 = int(_375.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _375, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, fa_morph_tex, _375, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _116, thread float& raise, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _375, thread uint& gl_VertexIndex, constant fa_vel_params& _759, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _763;\n    if (has_prev)\n    {\n        _763 = _759.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _763 = has_prev;\n    }\n    fa_vtime = fa_time_now(_116);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _778 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _116);\n    float2 _1057 = _778.uv;\n    VertexData param_6 = _778;\n    vertex0(param_6, raise);\n    _1057 = param_6.uv;\n    float4 _793 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _116.fa_view_proj * _793;\n    float4 _814 = fa_retro_snap(param_7, _116);\n    float2 param_8 = _1057;\n    float4 param_9 = _814;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _116);\n    fa_pre_depth = -(_116.fa_light_vp * _793).z;\n    fa_pre_r0 = float3(_116.fa_light_vp[0].x, _116.fa_light_vp[1].x, _116.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_116.fa_light_vp[0].y, _116.fa_light_vp[1].y, _116.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_116.fa_light_vp[0].z, _116.fa_light_vp[1].z, _116.fa_light_vp[2].z);\n    gl_Position = _814;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_763)\n    {\n        fa_vtime.x = _759.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, fa_morph_tex, _375, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _116);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_759.fa_vel_vp * _793).xyw);\n        fa_vel_prev = float3((_759.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _116 [[buffer(0)]], constant fa_vel_params& _759 [[buffer(2)]], constant fa_skin& _375 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _375, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _116, raise, fa_pal_tex, fa_pal_smp, fa_morph_tex, _375, gl_VertexIndex, _759, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_116",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_375",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_759",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_147",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _185 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_185 >> 16) & 255), float((_185 >> 8) & 255), float(_185 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _359)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_359.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _387 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _387;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _387 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _387 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _106)\n{\n    return _106.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _106)\n{\n    float3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * _106.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _106)\n{\n    bool _113 = _106.fa_retro.x > 0.0;\n    bool _120;\n    if (_113)\n    {\n        _120 = p.w > 0.0;\n    }\n    else\n    {\n        _120 = _113;\n    }\n    if (_120)\n    {\n        float2 _134 = float2(_106.fa_retro.x * _106.fa_retro.y, _106.fa_retro.x) * 0.5;\n        float4 _135 = p;\n        float _138 = p.w;\n        float _149 = p.w;\n        float2 _150 = (floor(((_135.xy / float2(_138)) * _134) + float2(0.5)) / _134) * _149;\n        p.x = _150.x;\n        p.y = _150.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _106)\n{\n    float2 _162;\n    if (_106.fa_retro.z > 0.5)\n    {\n        _162 = uv * p.w;\n    }\n    else\n    {\n        _162 = uv;\n    }\n    return _162;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _359, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_359.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _507 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _507;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _507 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _507 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _359, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _847 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _359, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _847;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _106, thread float& raise, sampler fa_pal_smp, constant fa_skin& _359, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _645, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _649;\n    if (has_prev)\n    {\n        _649 = _645.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _649 = has_prev;\n    }\n    fa_vtime = fa_time_now(_106);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _664 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _106);\n    float2 _952 = _664.uv;\n    VertexData param_6 = _664;\n    vertex0(param_6, raise);\n    _952 = param_6.uv;\n    float4 _679 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _106.fa_view_proj * _679;\n    float4 _700 = fa_retro_snap(param_7, _106);\n    float2 param_8 = _952;\n    float4 param_9 = _700;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _106);\n    fa_pre_depth = -(_106.fa_light_vp * _679).z;\n    fa_pre_r0 = float3(_106.fa_light_vp[0].x, _106.fa_light_vp[1].x, _106.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_106.fa_light_vp[0].y, _106.fa_light_vp[1].y, _106.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_106.fa_light_vp[0].z, _106.fa_light_vp[1].z, _106.fa_light_vp[2].z);\n    gl_Position = _700;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_649)\n    {\n        fa_vtime.x = _645.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _359, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _106);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_645.fa_vel_vp * _679).xyw);\n        fa_vel_prev = float3((_645.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _106 [[buffer(0)]], constant fa_vel_params& _645 [[buffer(2)]], constant fa_skin& _359 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _907 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _359);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _907;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _106, raise, fa_pal_smp, _359, fa_prev_pal_tex, _645, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_106",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_359",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_645",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_147",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _209 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_209 >> 16) & 255), float((_209 >> 8) & 255), float(_209 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _630 = int(_383.fa_skin_info.y);\n    if (_630 < 0)\n    {\n        return;\n    }\n    int param = _630;\n    float4 _639 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _645 = min(int(_639.x), 64);\n    int _649 = int(_639.y);\n    int _654 = max(int(_639.z), 1);\n    int _658 = int(_639.w);\n    int _661 = _658 & 1;\n    int _662 = 1 + _661;\n    int _666 = _662 + ((_658 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _649)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _706;\n    for (int i = 0; i < _645; i++)\n    {\n        int param_1 = (_630 + 1) + (i >> 1);\n        float4 _701 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int _724 = ((int(_706.x) * _649) + int(gl_VertexIndex)) * _666;\n        int param_2 = _724;\n        int param_3 = _654;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _706.y);\n        if (shading)\n        {\n            if (_661 != 0)\n            {\n                int param_4 = _724 + 1;\n                int param_5 = _654;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _706.y);\n            }\n            if ((_658 & 2) != 0)\n            {\n                int param_6 = _724 + _662;\n                int param_7 = _654;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _706.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _783 = tangent;\n    float3 _785 = _783.xyz + dt;\n    tangent.x = _785.x;\n    tangent.y = _785.y;\n    tangent.z = _785.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _383, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_383.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _411 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _411;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _411 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _411 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _130)\n{\n    return _130.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _130)\n{\n    float3 _275 = cross(model[1].xyz, model[2].xyz);\n    float _279 = (dot(model[0].xyz, _275) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_275 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _279, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _279), texcoord0 * _130.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _130)\n{\n    bool _137 = _130.fa_retro.x > 0.0;\n    bool _144;\n    if (_137)\n    {\n        _144 = p.w > 0.0;\n    }\n    else\n    {\n        _144 = _137;\n    }\n    if (_144)\n    {\n        float2 _158 = float2(_130.fa_retro.x * _130.fa_retro.y, _130.fa_retro.x) * 0.5;\n        float4 _159 = p;\n        float _162 = p.w;\n        float _173 = p.w;\n        float2 _174 = (floor(((_159.xy / float2(_162)) * _158) + float2(0.5)) / _158) * _173;\n        p.x = _174.x;\n        p.y = _174.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _130)\n{\n    float2 _186;\n    if (_130.fa_retro.z > 0.5)\n    {\n        _186 = uv * p.w;\n    }\n    else\n    {\n        _186 = uv;\n    }\n    return _186;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_383.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _531 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _531;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _531 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _531 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _812 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _817 = min(int(_812.x), 64);\n    int _821 = int(_812.y);\n    int _826 = max(int(_812.z), 1);\n    int _830 = int(_812.w);\n    int _838 = (1 + (_830 & 1)) + ((_830 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _821)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _869;\n    for (int i = 0; i < _817; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _864 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _869 = _864.xy;\n        }\n        else\n        {\n            _869 = _864.zw;\n        }\n        int param_2 = ((int(_869.x) * _821) + int(gl_VertexIndex)) * _838;\n        int param_3 = _826;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _869.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _905 = int(_383.fa_skin_info.z);\n    if (_905 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _905;\n    int param_1 = int(_383.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1207 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _383, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1207) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, _383, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _130, thread float& raise, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1006, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1010;\n    if (has_prev)\n    {\n        _1010 = _1006.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1010 = has_prev;\n    }\n    fa_vtime = fa_time_now(_130);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1025 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _130);\n    float2 _1330 = _1025.uv;\n    VertexData param_6 = _1025;\n    vertex0(param_6, raise);\n    _1330 = param_6.uv;\n    float4 _1040 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _130.fa_view_proj * _1040;\n    float4 _1061 = fa_retro_snap(param_7, _130);\n    float2 param_8 = _1330;\n    float4 param_9 = _1061;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _130);\n    fa_pre_depth = -(_130.fa_light_vp * _1040).z;\n    fa_pre_r0 = float3(_130.fa_light_vp[0].x, _130.fa_light_vp[1].x, _130.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_130.fa_light_vp[0].y, _130.fa_light_vp[1].y, _130.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_130.fa_light_vp[0].z, _130.fa_light_vp[1].z, _130.fa_light_vp[2].z);\n    gl_Position = _1061;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1010)\n    {\n        fa_vtime.x = _1006.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, _383, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _130);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_1006.fa_vel_vp * _1040).xyw);\n        fa_vel_prev = float3((_1006.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _130 [[buffer(0)]], constant fa_vel_params& _1006 [[buffer(2)]], constant fa_skin& _383 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _383, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1289 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _383);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1289;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _130, raise, fa_pal_tex, fa_pal_smp, _383, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1006, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_130",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_383",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1006",
            "msl_buffer_n": 2
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_147",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 976,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _62 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_62 >> 16) & 255), float((_62 >> 8) & 255), float(_62 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _184)\n{\n    float3 _126 = cross(model[1].xyz, model[2].xyz);\n    float _131 = (dot(model[0].xyz, _126) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_126 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _131, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _131), texcoord0 * _184.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _184 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _184);\n    vertex0(param_6, raise);\n    out.gl_Position = _184.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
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
            "inst_name": "_184",
            "msl_buffer_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _272, thread uint& gl_VertexIndex)\n{\n    int _276 = int(_272.fa_skin_info.y);\n    if (_276 < 0)\n    {\n        return;\n    }\n    int param = _276;\n    float4 _285 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _291 = min(int(_285.x), 64);\n    int _295 = int(_285.y);\n    int _300 = max(int(_285.z), 1);\n    int _304 = int(_285.w);\n    int _307 = _304 & 1;\n    int _308 = 1 + _307;\n    int _312 = _308 + ((_304 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _295)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _352;\n    for (int i = 0; i < _291; i++)\n    {\n        int param_1 = (_276 + 1) + (i >> 1);\n        float4 _347 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _352 = _347.xy;\n        }\n        else\n        {\n            _352 = _347.zw;\n        }\n        int _370 = ((int(_352.x) * _295) + int(gl_VertexIndex)) * _312;\n        int param_2 = _370;\n        int param_3 = _300;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _352.y);\n        if (shading)\n        {\n            if (_307 != 0)\n            {\n                int param_4 = _370 + 1;\n                int param_5 = _300;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _352.y);\n            }\n            if ((_304 & 2) != 0)\n            {\n                int param_6 = _370 + _308;\n                int param_7 = _300;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _352.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _429 = tangent;\n    float3 _431 = _429.xyz + dt;\n    tangent.x = _431.x;\n    tangent.y = _431.y;\n    tangent.z = _431.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _272, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _272, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _207)\n{\n    float3 _149 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _149) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_149 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * _207.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _207 [[buffer(0)]], constant fa_skin& _272 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 p = in.fa_position;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _272, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _207);\n    vertex0(param_9, raise);\n    out.gl_Position = _207.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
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
            "inst_name": "_207",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_272",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _253)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_253.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _283 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _283;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _283 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _283 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _72 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_72 >> 16) & 255), float((_72 >> 8) & 255), float(_72 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _194)\n{\n    float3 _136 = cross(model[1].xyz, model[2].xyz);\n    float _141 = (dot(model[0].xyz, _136) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_136 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _141, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _141), texcoord0 * _194.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _194 [[buffer(0)]], constant fa_skin& _253 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _438 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _253);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _438;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _194);\n    vertex0(param_9, raise);\n    out.gl_Position = _194.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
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
            "inst_name": "_194",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_253",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _272)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_272.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _302 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _302;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _302 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _302 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _91 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_91 >> 16) & 255), float((_91 >> 8) & 255), float(_91 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _272, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _401 = int(_272.fa_skin_info.y);\n    if (_401 < 0)\n    {\n        return;\n    }\n    int param = _401;\n    float4 _410 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _416 = min(int(_410.x), 64);\n    int _420 = int(_410.y);\n    int _425 = max(int(_410.z), 1);\n    int _429 = int(_410.w);\n    int _432 = _429 & 1;\n    int _433 = 1 + _432;\n    int _437 = _433 + ((_429 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _420)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _477;\n    for (int i = 0; i < _416; i++)\n    {\n        int param_1 = (_401 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _420) + int(gl_VertexIndex)) * _437;\n        int param_2 = _495;\n        int param_3 = _425;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n        if (shading)\n        {\n            if (_432 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _425;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n            if ((_429 & 2) != 0)\n            {\n                int param_6 = _495 + _433;\n                int param_7 = _425;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _272, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _272, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _213)\n{\n    float3 _155 = cross(model[1].xyz, model[2].xyz);\n    float _160 = (dot(model[0].xyz, _155) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_155 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _160, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _160), texcoord0 * _213.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _213 [[buffer(0)]], constant fa_skin& _272 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _649 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _272);\n    float3 p = in.fa_position;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _272, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _649;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _213);\n    vertex0(param_12, raise);\n    out.gl_Position = _213.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "vec4",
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
            "inst_name": "_213",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_272",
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
