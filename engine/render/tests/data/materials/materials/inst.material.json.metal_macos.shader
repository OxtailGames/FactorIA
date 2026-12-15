{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "5b788fd37570a1af052bd06552059ff7f47ee1b3e6572d308c358f0e08a9c0a4",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _150 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_150 >> 16) & 255), float((_150 >> 8) & 255), float(_150 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _68)\n{\n    float3 _211 = cross(model[1].xyz, model[2].xyz);\n    float _215 = (dot(model[0].xyz, _211) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_211 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _215, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _215), texcoord0 * _68.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _68)\n{\n    bool _77 = _68.fa_retro.x > 0.0;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_68.fa_retro.x * _68.fa_retro.y, _68.fa_retro.x) * 0.5;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / float2(_102)) * _98) + float2(0.5)) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _68)\n{\n    float2 _126;\n    if (_68.fa_retro.z > 0.5)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _68, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _300 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _68);\n    float2 _457 = _300.uv;\n    VertexData param_6 = _300;\n    vertex0(param_6, raise);\n    _457 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _68.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _333 = fa_retro_snap(param_7, _68);\n    float2 param_8 = _457;\n    float4 param_9 = _333;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _68);\n    gl_Position = _333;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _68 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _68, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _4954 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _682, thread float4& gl_FragCoord)\n{\n    float2 _8116;\n    if (_682.fa_retro_b.z > 0.5)\n    {\n        _8116 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8116 = uv;\n    }\n    return _8116;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1620 = _682.fa_cl_info.x < 0.0;\n    bool _1627;\n    if (!_1620)\n    {\n        _1627 = _682.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1627 = _1620;\n    }\n    bool _1635;\n    if (!_1627)\n    {\n        _1635 = _682.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1635 = _1627;\n    }\n    bool _1642;\n    if (!_1635)\n    {\n        _1642 = _682.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1642 = _1635;\n    }\n    bool _1649;\n    if (!_1642)\n    {\n        _1649 = _682.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1649 = _1642;\n    }\n    if (_1649)\n    {\n        return float4(0.0);\n    }\n    float4 _1659 = float4(world_pos, 1.0);\n    float _1665 = dot(_682.fa_cl_vpw, _1659);\n    if (!(_1665 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1687 = float2(dot(_682.fa_cl_vpx, _1659), dot(_682.fa_cl_vpy, _1659)) / float2(_1665);\n    int _1691 = int(_682.fa_cl_grid.x);\n    int _1695 = int(_682.fa_cl_grid.y);\n    int param = (int(_682.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_682.fa_cl_fwd.xyz, world_pos) + _682.fa_cl_fwd.w, _682.fa_cl_grid.w) / _682.fa_cl_grid.w) * _682.fa_cl_grid.z)), 0, int(_682.fa_cl_info.y) - 1) * _1695) + clamp(int(floor(((_1687.y * 0.5) + 0.5) * _682.fa_cl_grid.y)), 0, _1695 - 1)) * _1691)) + clamp(int(floor(((_1687.x * 0.5) + 0.5) * _682.fa_cl_grid.x)), 0, _1691 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1771 = fa_cluster_texel(param, _682, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1771.x), int(_1771.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6883 = dot(_682.fa_ct_fwd.xyz, world_pos) + _682.fa_ct_fwd.w;\n    float _6886 = fwidth(_6883);\n    bool _6889 = _682.fa_ct_b.y > 0.5;\n    bool _6896;\n    if (!_6889)\n    {\n        _6896 = _682.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6896 = _6889;\n    }\n    if (_6896)\n    {\n        fa_rt_slope = fast::min(1.5 * _6886, 0.100000001490116119384765625 * _6883);\n    }\n    fa_cl_ndir = int(_682.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6912 = fa_cluster_lookup(param, _682, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6912.x;\n    fa_cl_local = _6912.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8100 = fa_linear_to_srgb(param);\n        c = _8100;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8108 = fa_srgb_to_linear(param_1);\n            c = _8108;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _565;\n    if (bool(i.front_facing))\n    {\n        _565 = i.world_normal;\n    }\n    else\n    {\n        _565 = -i.world_normal;\n    }\n    float3 _589 = fast::normalize(i.world_tangent.xyz - (_565 * dot(_565, i.world_tangent.xyz)));\n    float3 _616 = fast::normalize(((_589 * m.x) + ((cross(_565, _589) * i.world_tangent.w) * m.y)) + (_565 * m.z));\n    float3 _619;\n    if (bool(i.front_facing))\n    {\n        _619 = _616;\n    }\n    else\n    {\n        _619 = -_616;\n    }\n    return _619;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _682, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_682.fa_env_horizon.w));\n    float param = _682.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8248 = fa_tex_fix(param_2, param_3);\n    float4 _10927 = base_t;\n    _10927.x = _8248.x;\n    _10927.y = _8248.y;\n    _10927.z = _8248.z;\n    base_t = _10927;\n    float4 _8262 = (_10927 * _682.fa_base_color) * i.vertex_color;\n    float3 _10654 = i.world_normal;\n    float2 _10677 = float2(0.0);\n    if (_682.fa_maps.z > 0.5)\n    {\n        float param_4 = _682.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_682.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8297 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8297 * 2.0) - float3(1.0);\n        bool _8304 = _682.fa_layers_f.w > 0.5;\n        bool _8311;\n        if (_8304)\n        {\n            _8311 = _682.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8311 = _8304;\n        }\n        if (_8311)\n        {\n            _10677 = m.xy;\n        }\n        else\n        {\n            float3 _8320 = m;\n            float2 _8322 = _8320.xy * _682.fa_maps.x;\n            float3 _10935 = _8320;\n            _10935.x = _8322.x;\n            _10935.y = _8322.y;\n            m = _10935;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10935;\n            _10654 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_682.fa_env_horizon.w));\n    float param_10 = _682.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8352 = fa_tex_fix(param_12, param_13);\n    float4 _10938 = mrt;\n    _10938.x = _8352.x;\n    _10938.y = _8352.y;\n    _10938.z = _8352.z;\n    mrt = _10938;\n    float4 _8382 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_682.fa_env_horizon.w));\n    float param_14 = _682.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8382.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8393 = fa_tex_fix(param_16, param_17);\n    float param_18 = _682.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_682.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8425 = fa_tex_fix(param_20, param_21);\n    float _10659 = _682.fa_layers_a.x;\n    float _10660 = _682.fa_layers_a.y;\n    float _10663 = _682.fa_layers_a.z;\n    float _10662 = _682.fa_layers_b.w;\n    float _10665 = _682.fa_layers_c.x;\n    if (_682.fa_layers_c.z > 0.5)\n    {\n        if (mod(_682.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _10659 *= _8393.y;\n            _10660 *= _8393.z;\n            _10662 *= _8382.w;\n        }\n        if (_682.fa_layers_c.z > 1.5)\n        {\n            _10663 *= mrt.x;\n            _10665 *= mrt.w;\n        }\n    }\n    return Surface{ _8262.xyz, _8262.w, _10654, fast::clamp(_682.fa_pbr.x * _8352.z, 0.0, 1.0), fast::clamp(_682.fa_pbr.y * _8352.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_682.fa_maps.y * (_8393.x - 1.0)), _682.fa_emissive.xyz + (_682.fa_model_emissive.xyz * _8425), _10659, _10660, _682.fa_layers_b.xyz, _10662, _10663, _682.fa_layers_a.w, _10665, _682.fa_layers_c.y, _682.fa_layers_d.xyz, _682.fa_tr_a.x, _682.fa_tr_a.y, _682.fa_tr_b.xyz, _682.fa_tr_a.z, _682.fa_layers_e.x, _682.fa_layers_e.y, _682.fa_layers_e.z, _682.fa_layers_f.xyz, _682.fa_layers_e.w, _10677 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _8048)\n{\n    s.emission += ((tint.xyz * tint.w) * _8048.boost);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1851 = rect.zw - rect.xy;\n    float2 _1855 = _1851 * atlas;\n    float2 _1859 = ddx * _1855;\n    float2 _1863 = ddy * _1855;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1851)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1859, _1859), dot(_1863, _1863)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1896 = _682.fa_counts.y < 0.5;\n    bool _1903;\n    if (!_1896)\n    {\n        _1903 = _682.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1903 = _1896;\n    }\n    if (_1903)\n    {\n        return;\n    }\n    float3 _1909 = dfdx(world_pos);\n    float3 _1912 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1916 = fa_cluster_texel(param, _682, fa_light_tex, fa_shadow_smp);\n    int _1920 = int(_1916.w);\n    if (_1920 < 1)\n    {\n        return;\n    }\n    int _1930 = int(_682.fa_counts.y + 0.5);\n    int param_1 = _1930;\n    float4 _1934 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1937 = _1934.yz;\n    int _1941 = int(_1934.w);\n    int param_2 = _1930 + 1;\n    float4 _1946 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1947 = _1946.x;\n    int _1953 = int(_682.fa_counts.w + 0.5) - 1;\n    int _1957 = int(_1916.z);\n    float3 _2222;\n    for (int k = 0; k < _1920; k++)\n    {\n        int _1970 = _1957 + k;\n        int param_3 = _1941 + (_1970 >> 2);\n        int _1987 = (_1930 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1970 & 3]) * 7);\n        int param_4 = _1987 + 6;\n        float4 _1992 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1992.w + 0.5) >> _1953) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1987;\n        float4 _2007 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1987 + 1;\n        float4 _2012 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1987 + 2;\n        float4 _2017 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2020 = _2007.xyz;\n        float _2025 = dot(_2020, world_pos) + _2007.w;\n        float3 _2027 = _2012.xyz;\n        float _2032 = dot(_2027, world_pos) + _2012.w;\n        float3 _2034 = _2017.xyz;\n        float _2039 = dot(_2034, world_pos) + _2017.w;\n        bool _2044 = abs(_2025) > 0.5;\n        bool _2052;\n        if (!_2044)\n        {\n            _2052 = abs(_2032) > 0.5;\n        }\n        else\n        {\n            _2052 = _2044;\n        }\n        bool _2060;\n        if (!_2052)\n        {\n            _2060 = abs(_2039) > 0.5;\n        }\n        else\n        {\n            _2060 = _2052;\n        }\n        if (_2060)\n        {\n            continue;\n        }\n        float _2075 = fast::clamp(dot(geo_normal, fast::normalize(_2034)) * _1992.z, 0.0, 1.0);\n        if (_2075 <= 0.0)\n        {\n            continue;\n        }\n        float _2095 = (fast::clamp((0.5 - abs(_2039)) * 10.0, 0.0, 1.0) * _2075) * _1992.x;\n        float2 _2103 = float2(_2025 + 0.5, 0.5 - _2032);\n        float2 _2113 = float2(dot(_2020, _1909), dot(_2027, _1909));\n        float2 _2123 = float2(dot(_2020, _1912), dot(_2027, _1912));\n        int param_8 = _1987 + 5;\n        float4 _2128 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1987 + 3;\n        float4 _2133 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1987 + 4;\n        float4 _2138 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2128.xyz;\n        bool _2148 = _2133.z > _2133.x;\n        if (_2148)\n        {\n            float4 param_11 = _2133;\n            float2 param_12 = _2103;\n            float2 param_13 = _1937;\n            float2 param_14 = _2113;\n            float2 param_15 = _2123;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1947 > 0.5) && (_1947 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2174 = fa_dc_to_linear(param_16);\n                float4 _10754 = tx;\n                _10754.x = _2174.x;\n                _10754.y = _2174.y;\n                _10754.z = _2174.z;\n                tx = _10754;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2095 * tex_a) * _2128.w, 0.0, 1.0)));\n        if (_2138.z > _2138.x)\n        {\n            float4 param_17 = _2138;\n            float2 param_18 = _2103;\n            float2 param_19 = _1937;\n            float2 param_20 = _2113;\n            float2 param_21 = _2123;\n            float4 _2218 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1947 > 1.5)\n            {\n                float3 param_22 = _2218.xyz;\n                float3 _2228 = fa_dc_to_srgb(param_22);\n                _2222 = _2228;\n            }\n            else\n            {\n                _2222 = _2218.xyz;\n            }\n            float3 _2237 = (_2222 * 2.0) - float3(1.0);\n            float2 _2242 = _2237.xy * _1992.y;\n            float3 _2264 = (fast::normalize(_2020) * _2242.x) + (fast::normalize(_2027) * _2242.y);\n            float3 _2267 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2267, fast::normalize((_2267 * fast::max(_2237.z, 0.0500000007450580596923828125)) + (_2264 - (_2267 * dot(_2267, _2264)))), float3(fast::clamp(_2095 * (_2148 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, constant fa_mesh_fs_params& _682)\n{\n    float _8539 = fast::clamp(_682.fa_weather.x, 0.0, 1.0);\n    float _8543 = fast::clamp(_682.fa_weather.y, 0.0, 1.0);\n    if ((_8539 <= 0.0) && (_8543 <= 0.0))\n    {\n        return;\n    }\n    float3 _8555 = s.normal;\n    float _8559 = _8543 * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8555).y);\n    float _8562 = s.metallic;\n    float _8564 = 1.0 - fast::clamp(_8562, 0.0, 1.0);\n    float _8568 = 1.0 - _8559;\n    float _8569 = _8539 * _8568;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8569) * _8564));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8569);\n    float _8592 = (0.300000011920928955078125 * _8569) * _8564;\n    if (_8592 > s.clearcoat)\n    {\n        s.clearcoat = _8592;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    s.albedo = mix(s.albedo, float3((_682.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8559 * 0.949999988079071044921875));\n    s.metallic *= _8568;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8559);\n    s.clearcoat *= _8568;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4879 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4887 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4890 = int(_4879);\n    int _4893 = int(_4887);\n    float _4903 = _4887 - float(_4893);\n    int _4958 = (_4890 * 9) + _4893;\n    int _4978 = ((_4890 + 1) * 9) + _4893;\n    return mix(mix(_4954[_4958], _4954[_4958 + 1], _4903), mix(_4954[_4978], _4954[_4978 + 1], _4903), _4879 - float(_4890));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _10563 = false;\n    float _10564 = 1.0;\n    float _10565 = 1.0;\n    float _10566 = 1.0;\n    float _10567 = 0.0;\n    float _10568 = 0.0;\n    float _10569 = 0.0;\n    float _10570 = 0.0;\n    float _10572 = 1.0;\n    bool _10573 = false;\n    float3 _10574 = float3(0.0);\n    float _10575 = 1.0;\n    float _10576 = 1.0;\n    float _10577 = 1.0;\n    float _10578 = 0.0;\n    float _10579 = 0.0;\n    float3 _10580 = float3(1.0, 0.0, 0.0);\n    float3 _10581 = float3(0.0, 0.0, 1.0);\n    float _10582 = 1.0;\n    float _10583 = 1.0;\n    bool _10584 = false;\n    float _10585 = 0.0;\n    float3 _10586 = float3(1.0, 0.0, 0.0);\n    float _10587 = 0.0;\n    float _10588 = 0.0;\n    float3 _10589 = float3(1.0);\n    float _10590 = 0.0;\n    float _5038 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5042 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5047 = (_5038 != 1.0) || (_5042 != 1.5);\n    bool _5056;\n    if (!_5047)\n    {\n        _5056 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5056 = _5047;\n    }\n    if (_5056)\n    {\n        float _5064 = (_5042 - 1.0) / (_5042 + 1.0);\n        f0 = mix(fast::min(float3(_5064 * _5064) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5038, s.albedo, float3(metallic));\n        _10564 = mix(_5038, 1.0, metallic);\n        _10563 = true;\n    }\n    float _5091 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5091 > 0.0)\n    {\n        float _5099 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10567 = _5091;\n        _10568 = _5099;\n        float _5106 = _5099 * _5099;\n        _10569 = _5106;\n        _10570 = _5106 * _5106;\n        float _5118 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10572 = _5118;\n        _10565 = 1.0 - (_5091 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5118, 0.0, 1.0), 5.0))));\n        _10563 = true;\n    }\n    float3 _5137 = fast::max(s.sheen_color, float3(0.0));\n    float _5146 = fast::max(_5137.x, fast::max(_5137.y, _5137.z));\n    if (_5146 > 0.0)\n    {\n        float _5154 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10573 = true;\n        _10574 = _5137;\n        _10575 = _5154;\n        _10576 = _5154 * _5154;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5154;\n        float _5171 = fa_sheen_albedo(param, param_1);\n        _10578 = _5171;\n        _10577 = 1.0 - fast::min(_5146 * _5171, 1.0);\n        _10563 = true;\n    }\n    _10566 = _10565 * _10577;\n    float _5190 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5190 != 0.0)\n    {\n        float3 _5205 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5205;\n        if (dot(_5205, _5205) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5221 = t;\n        float3 _5222 = fast::normalize(_5221);\n        t = _5222;\n        float3 _5247 = fast::normalize((_5222 * cos(s.anisotropy_rotation)) + ((cross(n, _5222) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10580 = _5247;\n        _10581 = cross(n, _5247);\n        float _5257 = roughness * roughness;\n        float _5263 = mix(_5257, 1.0, _5190 * _5190);\n        bool _5265 = _5190 > 0.0;\n        _10582 = _5265 ? _5263 : _5257;\n        _10583 = _5265 ? _5257 : _5263;\n        _10579 = _5190;\n        _10563 = true;\n    }\n    float _5282 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5282 > 0.0)\n    {\n        float3 _5297 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5297;\n        if (dot(_5297, _5297) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5312 = t_1;\n        float3 _5313 = fast::normalize(_5312);\n        t_1 = _5313;\n        float3 _5322 = cross(n, _5313) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10586 = fast::normalize((t_1 * s.hair_flow.x) + (_5322 * s.hair_flow.y));\n        }\n        else\n        {\n            _10586 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5322 * sin(s.anisotropy_rotation)));\n        }\n        _10584 = true;\n        _10585 = _5282;\n        _10587 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _10588 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10589 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _10590 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5282;\n        _10563 = true;\n    }\n    return FaLayers{ short(_10563), _10564, _10565, _10566, _10567, _10568, _10569, _10570, i.world_normal, _10572, short(_10573), _10574, _10575, _10576, _10577, _10578, _10579, _10580, _10581, _10582, _10583, short(_10584), _10585, _10586, _10587, _10588, _10589, _10590 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _682, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_682.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4034 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4034;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _682)\n{\n    return 1.0 + (3.0 * fast::clamp(_682.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _682, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4690 = (1.0 - _682.fa_rpa_tile.w) - _682.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4695 = _682.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4690 > 0.0005000000237487256526947021484375)\n    {\n        if (_4695)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _682.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _682, fa_env_smp, fa_probe_atlas) * _4690;\n            }\n        }\n        else\n        {\n            amb = _682.fa_ambient.xyz * _4690;\n        }\n    }\n    bool _4746 = _682.fa_rpa_tile.w > 0.0;\n    if (_4746)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _682.fa_rpa_tile.xy;\n            float param_4 = _682.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _682, fa_env_smp, fa_probe_atlas) * _682.fa_rpa_tile.w);\n        }\n    }\n    bool _4777 = _682.fa_rpb_tile.w > 0.0;\n    if (_4777)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _682.fa_rpb_tile.xy;\n            float param_7 = _682.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _682, fa_env_smp, fa_probe_atlas) * _682.fa_rpb_tile.w);\n        }\n    }\n    if ((_4695 || _4746) || _4777)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_682);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4054 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4057 = _4054.x;\n    float _4059 = _4054.z;\n    float2 e = float2(_4057, _4059);\n    if (_4054.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4059)) * ((_4057 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4057)) * ((_4059 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _8647 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _8652 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _8657 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _8662 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _8665 = _8662.z < 0.5;\n    bool _8673;\n    if (!_8665)\n    {\n        _8673 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _8673 = _8665;\n    }\n    if (_8673)\n    {\n        return float3(0.0);\n    }\n    float _8680 = fast::max(_8647.w, 9.9999997473787516355514526367188e-05);\n    float3 _8683 = _8652.xyz;\n    float3 _8687 = _8647.xyz;\n    float3 _8691 = (fa_world_pos - _8687) / float3(_8680);\n    float3 _8700 = fast::min(_8691 + float3(0.5), (_8683 - float3(0.5)) - _8691);\n    float _8709 = fast::min(_8700.x, fast::min(_8700.y, _8700.z));\n    if (!(_8709 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _8724 = _8683 - float3(1.0);\n    float3 _8725 = fast::clamp(_8691, float3(0.0), _8724);\n    float3 _8733 = fast::min(floor(_8725), fast::max(_8683 - float3(2.0), float3(0.0)));\n    float3 _8737 = _8725 - _8733;\n    float3 _8748 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8680));\n    int _8753 = int(_8657.y + 0.5);\n    float _8758 = 0.3257350027561187744140625 * n.y;\n    float _8762 = 0.3257350027561187744140625 * n.z;\n    float _8766 = 0.3257350027561187744140625 * n.x;\n    float _8773 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8780 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8789 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8796 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8809 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _8816 = 8 + int(_8662.w);\n    float _8843;\n    float _8856;\n    float _8870;\n    for (int k = 0; k < _8816; k++)\n    {\n        float _8829 = float(k & 1);\n        float _8833 = float((k >> 1) & 1);\n        float _8837 = float((k >> 2) & 1);\n        if (_8829 > 0.5)\n        {\n            _8843 = _8737.x;\n        }\n        else\n        {\n            _8843 = 1.0 - _8737.x;\n        }\n        if (_8833 > 0.5)\n        {\n            _8856 = _8737.y;\n        }\n        else\n        {\n            _8856 = 1.0 - _8737.y;\n        }\n        if (_8837 > 0.5)\n        {\n            _8870 = _8737.z;\n        }\n        else\n        {\n            _8870 = 1.0 - _8737.z;\n        }\n        float _8880 = (_8843 * _8856) * _8870;\n        if (!(_8880 > 0.0))\n        {\n            continue;\n        }\n        float3 _8893 = fast::min(_8733 + float3(_8829, _8833, _8837), _8724);\n        int _8913 = int(((_8657.x + _8893.x) + (_8652.x * (_8893.y + (_8652.y * _8893.z)))) + 0.5);\n        float2 _8928 = float2(float(_8913 % _8753) * 10.0, 1024.0 + (float(_8913 / _8753) * 11.0));\n        float2 param_4 = _8928 + float2(9.5, 10.5);\n        float4 _8936 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _8939 = _8936.y < 0.5;\n        bool _8948;\n        if (!_8939)\n        {\n            _8948 = _8936.x > _8662.y;\n        }\n        else\n        {\n            _8948 = _8939;\n        }\n        if (_8948)\n        {\n            continue;\n        }\n        float3 _8960 = _8748 - (_8687 + (_8893 * _8680));\n        float _8963 = length(_8960);\n        float3 _8969 = _8960 / float3(fast::max(_8963, 9.9999997473787516355514526367188e-05));\n        float _8979 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_8969, n) + 1.0) * 0.5);\n        float w = _8880 * (_8979 * _8979);\n        float3 param_5 = _8969;\n        float2 param_6 = (_8928 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _8998 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9005 = _8963 / fast::max(_8657.z, 9.9999997473787516355514526367188e-05);\n        float _9008 = _8998.x;\n        if (_9005 > _9008)\n        {\n            float _9021 = fast::max(_8998.y - (_9008 * _9008), 0.0);\n            float _9026 = _9005 - _9008;\n            float _9035 = _9021 / fast::max(_9021 + (_9026 * _9026), 9.9999999600419720025001879548654e-13);\n            w *= ((_9035 * _9035) * _9035);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _8928 + float2(0.5, 10.5);\n        float2 param_8 = _8928 + float2(1.5, 10.5);\n        float2 param_9 = _8928 + float2(2.5, 10.5);\n        float2 param_10 = _8928 + float2(3.5, 10.5);\n        float2 param_11 = _8928 + float2(4.5, 10.5);\n        float2 param_12 = _8928 + float2(5.5, 10.5);\n        float2 param_13 = _8928 + float2(6.5, 10.5);\n        float2 param_14 = _8928 + float2(7.5, 10.5);\n        float2 param_15 = _8928 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _8758)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _8762)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _8766)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _8773)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _8780)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _8789)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _8796)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _8809)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_8709 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9160;\n    if (_682.fa_gi.z > 0.5)\n    {\n        _9160 = _8662.x;\n    }\n    else\n    {\n        _9160 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_8657.w * _9160);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _9184 = fast::normalize(_682.fa_camera_pos.xyz - fa_world_pos);\n    int _9189 = int(_682.fa_gi.x + 0.5);\n    int _9194 = int(_682.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9194) && (k < 8); k++)\n    {\n        int param = _9189 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9184;\n        float3 _9219 = fa_gi_grid(param, param_1, param_2, param_3, _682, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9224 = param_3 * left;\n        acc += (_9219 * _9224);\n        left -= _9224;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_682.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9253 = fa_gi_light(param, param_1, _682, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9253;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _682, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_682.fa_gi_px.x > 0.5)\n    {\n        float4 _9295 = float4(fa_world_pos, 1.0);\n        float2 _9314 = float2(dot(_682.fa_ct_vpx, _9295), dot(_682.fa_ct_vpy, _9295)) / float2(fast::max(dot(_682.fa_ct_vpw, _9295), 9.9999997473787516355514526367188e-05));\n        float _9323;\n        if (_682.fa_ct_a.y > 0.5)\n        {\n            _9323 = (_9314.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9323 = 0.5 - (_9314.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_9314.x * 0.5) + 0.5, _9323) * _682.fa_ct_a.zw), int2(0), int2(_682.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_682.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _682.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _682, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_682.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _682, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_682.fa_cl_info.x) + int(_682.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _682, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _682)\n{\n    return li * ((_682.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _682) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6853;\n    if (fa_lm.z > 0.5)\n    {\n        _6853 = 0.0;\n    }\n    else\n    {\n        _6853 = 1.0 - fast::clamp(_682.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6864 = _6853 < 1.0;\n    bool _6870;\n    if (_6864)\n    {\n        int param = li;\n        _6870 = fa_light_baked(param, _682, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6870 = _6864;\n    }\n    return _6870 ? _6853 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _682) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _869 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _882 = (c - (ru * hx)) - p;\n        float3 _888 = ru * (2.0 * hx);\n        float _894 = fast::max(dot(_888, _888), 9.9999999392252902907785028219223e-09);\n        float _898 = dot(_882, _888);\n        float t = fast::clamp((-_898) / _894, 0.0, 1.0);\n        if (_869)\n        {\n            float _913 = dot(r, _888);\n            float _919 = _894 - (_913 * _913);\n            if (abs(_919) > (9.9999997473787516355514526367188e-06 * _894))\n            {\n                t = fast::clamp(((dot(r, _882) * _913) - _898) / _919, 0.0, 1.0);\n            }\n        }\n        return (p + _882) + (_888 * t);\n    }\n    float3 q = p;\n    float _951 = dot(r, axis);\n    bool _959;\n    if (_869)\n    {\n        _959 = abs(_951) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _959 = _869;\n    }\n    if (_959)\n    {\n        float _969 = dot(c - p, axis) / _951;\n        if (_969 > 0.0)\n        {\n            q = p + (r * _969);\n        }\n    }\n    float3 _982 = q - c;\n    float2 xy = float2(dot(_982, ru), dot(_982, uu));\n    if (shape > 0.5)\n    {\n        float _997 = length(xy);\n        if (_997 > hx)\n        {\n            xy *= (hx / _997);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _631 = abs(d);\n    float _633 = _631.x;\n    float _635 = _631.y;\n    bool _636 = _633 >= _635;\n    bool _644;\n    if (_636)\n    {\n        _644 = _633 >= _631.z;\n    }\n    else\n    {\n        _644 = _636;\n    }\n    int _645;\n    if (_644)\n    {\n        _645 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _659;\n        if (_635 >= _631.z)\n        {\n            _659 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _659 = (d.z > 0.0) ? 4 : 5;\n        }\n        _645 = _659;\n    }\n    return _645;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _789 = dot(d, right);\n    float _793 = dot(d, up);\n    float _804;\n    if (((_789 * _789) + (_793 * _793)) > 1.0000000133514319600180897396058e-10)\n    {\n        _804 = precise::atan2(_793, _789) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _804 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_804 - floor(_804)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1035 = fa_light_base(param, _682);\n    bool _1039 = _682.fa_ambient.w > 4.5;\n    int param_1 = _1035;\n    float4 _1043 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1035 + 1;\n    float4 _1048 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1051 = _1048.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1063 = _1039 && (_1051 > 2.5);\n    fa_light_is_area = _1063;\n    bool _1065 = _1051 < 0.5;\n    float3 l;\n    if (_1065)\n    {\n        l = fast::normalize(_1043.xyz);\n        if (_1039)\n        {\n            int param_3 = _1035 + 6;\n            float4 _1079 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1079.z > 0.5)\n            {\n                int param_4 = _1035 + 4;\n                float4 _1089 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1035 + 5;\n                float4 _1094 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1079.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1089.xyz) * _1089.w, (-dot(world_pos, _1094.xyz)) * _1094.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1124 = _1043.xyz;\n        float3 _1126 = _1124 - world_pos;\n        float3 to_light = _1126;\n        float _1129 = length(_1126);\n        float reach = _1129;\n        bool front = true;\n        if (_1063)\n        {\n            int param_8 = _1035 + 7;\n            reach = fast::max(_1129 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1035 + 4;\n            float4 _1153 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1035 + 5;\n            float4 _1158 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1035 + 6;\n            float4 _1163 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1164 = _1163.w;\n            int param_12 = _1035 + 2;\n            float3 _1171 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1173 = _1164 > 1.5;\n            bool _1181;\n            if (!_1173)\n            {\n                _1181 = dot(_1171, to_light) < 0.0;\n            }\n            else\n            {\n                _1181 = _1173;\n            }\n            front = _1181;\n            float3 r = float3(0.0);\n            float3 _1190 = _682.fa_camera_pos.xyz - world_pos;\n            bool _1194 = dot(n, n) > 0.5;\n            bool _1202;\n            if (_1194)\n            {\n                _1202 = dot(_1190, _1190) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1202 = _1194;\n            }\n            if (_1202)\n            {\n                r = reflect(-fast::normalize(_1190), fast::normalize(n));\n            }\n            float3 param_13 = _1124;\n            float3 param_14 = _1171;\n            float3 param_15 = _1153.xyz;\n            float3 param_16 = _1158.xyz;\n            float param_17 = _1153.w;\n            float param_18 = _1158.w;\n            float param_19 = _1164;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1238 = length(to_light);\n        dist = _1238;\n        l = to_light / float3(fast::max(_1238, 9.9999997473787516355514526367188e-05));\n        float _1252 = reach / fast::max(_1043.w, 0.001000000047497451305389404296875);\n        float _1258 = fast::clamp(1.0 - (_1252 * _1252), 0.0, 1.0);\n        float _1260;\n        if (front)\n        {\n            _1260 = _1258 * _1258;\n        }\n        else\n        {\n            _1260 = 0.0;\n        }\n        atten = _1260;\n        bool _1271 = _1051 < 2.5;\n        if ((_1051 > 1.5) && _1271)\n        {\n            int param_22 = _1035 + 2;\n            float4 _1279 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1289 = _1279.w;\n            int param_23 = _1035 + 3;\n            float4 _1294 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1295 = _1294.x;\n            float cos_inner = _1295;\n            if (_1295 > 1.5)\n            {\n                cos_inner = mix(_1289, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1289, cos_inner, dot(-l, fast::normalize(_1279.xyz)));\n        }\n        if (_1039 && (_1051 < 1.5))\n        {\n            int param_24 = _1035 + 6;\n            float4 _1319 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1319.z > 0.5)\n            {\n                float3 _1327 = -to_light;\n                int param_25 = _1035 + 4;\n                int param_26 = _1035 + 5;\n                float3 _1341 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1345 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1354 = float3(dot(_1327, _1341), dot(_1327, _1345), dot(_1327, cross(_1341, _1345)));\n                float3 param_27 = _1354;\n                int _1358 = fa_cube_face(param_27);\n                int param_28 = _1358;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1385 = float2(dot(_1354, cross(param_29, param_30)), dot(_1354, param_30)) / float2(fast::max(dot(_1354, param_29), 9.9999997473787516355514526367188e-05));\n                int _1389 = _1358 / 3;\n                float2 param_31 = _1319.xy + (float2(float(_1358 - (_1389 * 3)), float(_1389)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1385.x), 0.5 - (0.5 * _1385.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1035 + 7;\n            float4 _1419 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1419.z > 0.5)\n            {\n                int param_34 = _1035 + 2;\n                int param_35 = _1035 + 4;\n                int param_36 = _1035 + 5;\n                float2 param_37 = _1419.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1039 && _1271)\n            {\n                int param_42 = _1035 + 6;\n                float4 _1466 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1035 + 7;\n                float4 _1471 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1474 = _1466.z > 0.5;\n                bool _1481;\n                if (!_1474)\n                {\n                    _1481 = _1471.z > 0.5;\n                }\n                else\n                {\n                    _1481 = _1474;\n                }\n                if (_1481)\n                {\n                    int param_44 = _1035 + 2;\n                    float4 _1488 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1492 = fast::normalize(_1488.xyz);\n                    int param_45 = _1035 + 4;\n                    float4 _1497 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1035 + 5;\n                    float4 _1502 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1474)\n                    {\n                        float3 _1510 = -to_light;\n                        float _1517 = _1488.w;\n                        float _1533 = 0.5 / fast::max(dot(_1510, _1492) * (sqrt(fast::max(1.0 - (_1517 * _1517), 0.0)) / fast::max(_1517, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1466.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1510, _1497.xyz) * _1533), 0.5 - (dot(_1510, _1502.xyz) * _1533));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1471.z > 0.5)\n                    {\n                        float2 param_49 = _1471.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1492;\n                        float3 param_52 = _1497.xyz;\n                        float3 param_53 = _1502.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10551 = _1048.xyz * atten;\n    if (_1039)\n    {\n        _10551 *= fa_light_tint;\n    }\n    int _1602;\n    if (_1065)\n    {\n        _1602 = 0;\n    }\n    else\n    {\n        _1602 = ((_1051 > 1.5) && (_1051 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _10551, atten, 1.0, dist, _1602 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2344)\n{\n    float _2334;\n    if (i == 0)\n    {\n        _2334 = _2344.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2350;\n        if (i == 1)\n        {\n            _2350 = _2344.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2358;\n            if (i == 2)\n            {\n                _2358 = _2344.fa_shadow_split.z;\n            }\n            else\n            {\n                _2358 = _2344.fa_shadow_split.w;\n            }\n            _2350 = _2358;\n        }\n        _2334 = _2350;\n    }\n    return _2334;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2391 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2395;\n    if (conv.x < 0.5)\n    {\n        _2395 = _2391;\n    }\n    else\n    {\n        _2395 = (conv.y * conv.z) / (conv.z - (_2391 * (conv.z - conv.y)));\n    }\n    return _2395;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2344, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2441 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2447 = float2(cos(_2441), sin(_2441));\n    float2 dir = _2447;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2456;\n        if (k < 0.0)\n        {\n            _2456 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2456 = k;\n        }\n        float _2475 = fast::clamp((_2456 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2494 = sqrt((float(i) + 0.5) * 0.0625) * _2475;\n            float2 param_3 = uv + (dir * (_2344.fa_shadow_bias.zw * _2494));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2508 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2508 < (zr - (_2494 * plane)))\n            {\n                sum += _2508;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2536 = sum / cnt;\n        float _2546;\n        if (k < 0.0)\n        {\n            _2546 = (-k) / fast::max(_2536, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2546 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2536, 0.0) * unit) * _2546) / texel_m, 1.5, 16.0);\n        dir = _2447;\n    }\n    float lit = 0.0;\n    int _2572 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2572; i_1++)\n    {\n        float _2591 = sqrt((float(i_1) + 0.5) / float(_2572)) * radius;\n        float2 param_7 = uv + (dir * (_2344.fa_shadow_bias.zw * _2591));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2591 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2572);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2344, texture2d<float> fa_shadow_tex)\n{\n    float _2637 = fast::max(_2344.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2642 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2648 = sqrt(1.0 - (_2642 * _2642));\n    float _2656 = fast::min(_2648 / fast::max(_2642, 0.20000000298023223876953125), 4.0);\n    float _2661;\n    if (_2344.fa_shadow_bias.y > 0.0)\n    {\n        _2661 = _2344.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2661 = 1.5 * _2344.fa_shadow_info[ci].x;\n    }\n    float4 _2686 = _2344.fa_shadow_mat[ci] * float4(world + (n * (_2661 * _2648)), 1.0);\n    float _2693 = _2686.x;\n    bool _2696 = _2693 < _2344.fa_shadow_rect[ci].x;\n    bool _2705;\n    if (!_2696)\n    {\n        _2705 = _2693 > _2344.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2705 = _2696;\n    }\n    bool _2714;\n    if (!_2705)\n    {\n        _2714 = _2686.y < _2344.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2714 = _2705;\n    }\n    bool _2723;\n    if (!_2714)\n    {\n        _2723 = _2686.y > _2344.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2723 = _2714;\n    }\n    bool _2730;\n    if (!_2723)\n    {\n        _2730 = _2686.z > 1.0;\n    }\n    else\n    {\n        _2730 = _2723;\n    }\n    if (_2730)\n    {\n        return -1.0;\n    }\n    float _2738;\n    if (_2344.fa_shadow_bias.x > 0.0)\n    {\n        _2738 = _2344.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2738 = 1.5 * _2344.fa_shadow_info[ci].x;\n    }\n    float2 param = _2686.xy;\n    float4 param_1 = _2344.fa_shadow_rect[ci];\n    float param_2 = _2686.z - ((_2738 * (1.0 + (0.5 * _2656))) / _2637);\n    float param_3 = _2344.fa_shadow_info[ci].x;\n    float param_4 = _2637;\n    float param_5 = _2637 * 0.25;\n    float param_6 = ((_2344.fa_shadow_info[ci].x * fast::min(_2656, 3.0)) * 0.5) / _2637;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2344.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2344.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2344, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _682, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2344, texture2d<float> fa_shadow_tex)\n{\n    if (_682.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3116 = int(_2344.fa_shadow_cfg.x + 0.5);\n    if (_3116 < 1)\n    {\n        return 1.0;\n    }\n    float _3131 = dot(world - _2344.fa_shadow_eye.xyz, _2344.fa_shadow_fwd.xyz);\n    int param = _3116 - 1;\n    if (_3131 > fa_shadow_split_at(param, _2344))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3143 = _3116 > 1;\n    bool _3150;\n    if (_3143)\n    {\n        _3150 = _3131 > _2344.fa_shadow_split.x;\n    }\n    else\n    {\n        _3150 = _3143;\n    }\n    if (_3150)\n    {\n        ci = 1;\n    }\n    bool _3154 = _3116 > 2;\n    bool _3161;\n    if (_3154)\n    {\n        _3161 = _3131 > _2344.fa_shadow_split.y;\n    }\n    else\n    {\n        _3161 = _3154;\n    }\n    if (_3161)\n    {\n        ci = 2;\n    }\n    bool _3165 = _3116 > 3;\n    bool _3172;\n    if (_3165)\n    {\n        _3172 = _3131 > _2344.fa_shadow_split.z;\n    }\n    else\n    {\n        _3172 = _3165;\n    }\n    if (_3172)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3183 = min(_3116, 4);\n    float _3224;\n    for (int c = ci; c < _3183; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3203 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2344, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3203;\n            break;\n        }\n        if (_3203 < 0.0)\n        {\n            continue;\n        }\n        s = _3203;\n        ci = c;\n        if (_2344.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3224 = fa_shadow_split_at(param_5, _2344);\n            }\n            else\n            {\n                _3224 = _2344.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3243 = _2344.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2344) - _3224, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3131 - (fa_shadow_split_at(param_7, _2344) - _3243)) / _3243, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3275;\n        if ((ci + 1) < _3116)\n        {\n            _3275 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3275 = 1.0;\n        }\n        s = mix(s, _3275, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _682, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2344, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3383 = _682.fa_ct_b.y > 0.5;\n    bool _3389;\n    if (_3383)\n    {\n        _3389 = _682.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3389 = _3383;\n    }\n    if (_3389)\n    {\n        float _3403 = dot(_682.fa_ct_fwd.xyz, fa_world_pos) + _682.fa_ct_fwd.w;\n        float4 _3411 = float4(fa_world_pos, 1.0);\n        float _3417 = dot(_682.fa_ct_vpw, _3411);\n        if (_3417 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3436 = float2(dot(_682.fa_ct_vpx, _3411), dot(_682.fa_ct_vpy, _3411)) / float2(_3417);\n            float _3441 = (_3436.x * 0.5) + 0.5;\n            float _3445;\n            if (_682.fa_ct_a.y > 0.5)\n            {\n                _3445 = (_3436.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3445 = 0.5 - (_3436.y * 0.5);\n            }\n            bool _3461 = _3441 >= 0.0;\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3441 < 1.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            bool _3473;\n            if (_3467)\n            {\n                _3473 = _3445 >= 0.0;\n            }\n            else\n            {\n                _3473 = _3467;\n            }\n            bool _3479;\n            if (_3473)\n            {\n                _3479 = _3445 < 1.0;\n            }\n            else\n            {\n                _3479 = _3473;\n            }\n            if (_3479)\n            {\n                float4 _3504 = fa_screen_tex.read(uint2(clamp(int2(float2(_3441, _3445) * _682.fa_ct_a.zw), int2(0), int2(_682.fa_ct_a.zw) - int2(1))), 0);\n                bool _3507 = _3504.w > 0.5;\n                bool _3523;\n                if (_3507)\n                {\n                    _3523 = abs(_3403 - _3504.x) <= (((0.00200000009499490261077880859375 * _3403) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3523 = _3507;\n                }\n                if (_3523)\n                {\n                    rt_hit = true;\n                    rt_vis = _3504.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3530 = !rt_hit;\n    bool _3537;\n    if (!_3530)\n    {\n        _3537 = _682.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3537 = _3530;\n    }\n    if (_3537)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _682, fa_shadow_smp, gl_FragCoord, _2344, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3553;\n        if (_682.fa_ct_b.z > 0.5)\n        {\n            _3553 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3553 = rt_vis;\n        }\n        return _3553;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3576 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3579 = _3576.w > 0.5;\n    bool _3589;\n    if (_3579)\n    {\n        _3589 = abs(d - _3576.x) <= tol;\n    }\n    else\n    {\n        _3589 = _3579;\n    }\n    if (_3589)\n    {\n        best = fast::min(best, mod(floor(_3576.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2344, texture2d<float> fa_shadow_tex)\n{\n    bool _2796 = _682.fa_pbr.z < 0.5;\n    bool _2803;\n    if (!_2796)\n    {\n        _2803 = _2344.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2803 = _2796;\n    }\n    if (_2803)\n    {\n        return 1.0;\n    }\n    int param = (int(_2344.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2816 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2817 = _2816.x;\n    if (_2817 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2826 = int(_2817 + 0.5);\n    int param_1 = _2826;\n    float4 _2830 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2826 + 1;\n    float4 _2835 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2838 = _2830.y;\n    if (_2838 > 0.0)\n    {\n        float _2855 = 1.0 - smoothstep(0.75 * _2838, _2838, length(world - _2344.fa_shadow_eye.xyz));\n        fade = _2855;\n        if (_2855 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2830.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2879 = (_2826 + 2) + (face * 6);\n    int param_4 = _2879;\n    int param_5 = _2879 + 1;\n    int param_6 = _2879 + 3;\n    float4 _2893 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2879 + 4;\n    float4 _2898 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2879 + 5;\n    float4 _2903 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2915 = _2903.x * fast::max(dot(_2893, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2920 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2943 = fast::clamp(dot(n, _2893.xyz), -1.0, 1.0);\n    float _2962 = fast::min(sqrt(1.0 - (_2943 * _2943)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2893, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2965 = _2835.y;\n    float _2967;\n    if (_2965 > 0.0)\n    {\n        _2967 = _2965;\n    }\n    else\n    {\n        _2967 = 1.5 * _2915;\n    }\n    float4 _2987 = float4(world + (n * (_2967 * sqrt(1.0 - (_2920 * _2920)))), 1.0);\n    float _2991 = dot(_2893, _2987);\n    float _2994 = _2903.y;\n    if (_2991 < _2994)\n    {\n        return 1.0;\n    }\n    float2 _3009 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2987), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2987)) / float2(_2991);\n    float _3011 = _3009.x;\n    bool _3014 = _3011 < _2898.x;\n    bool _3023;\n    if (!_3014)\n    {\n        _3023 = _3011 > _2898.z;\n    }\n    else\n    {\n        _3023 = _3014;\n    }\n    bool _3032;\n    if (!_3023)\n    {\n        _3032 = _3009.y < _2898.y;\n    }\n    else\n    {\n        _3032 = _3023;\n    }\n    bool _3041;\n    if (!_3032)\n    {\n        _3041 = _3009.y > _2898.w;\n    }\n    else\n    {\n        _3041 = _3032;\n    }\n    if (_3041)\n    {\n        return 1.0;\n    }\n    float _3047 = _2835.x;\n    float _3049;\n    if (_3047 > 0.0)\n    {\n        _3049 = _3047;\n    }\n    else\n    {\n        _3049 = 1.5 * _2915;\n    }\n    float2 param_9 = _3009;\n    float4 param_10 = _2898;\n    float param_11 = _2991 - (_3049 * (1.0 + (0.5 * _2962)));\n    float param_12 = _2915;\n    float param_13 = 1.0;\n    float param_14 = _2903.z * 0.25;\n    float param_15 = (_2915 * fast::min(_2962, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2994, _2903.z);\n    int param_17 = int(_2830.z + 0.5);\n    float param_18 = _2830.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2344, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2344, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3609 = _682.fa_ct_b.w > 0.5;\n    bool _3615;\n    if (_3609)\n    {\n        _3615 = _682.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3615 = _3609;\n    }\n    bool _3621;\n    if (_3615)\n    {\n        _3621 = _2344.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3621 = _3615;\n    }\n    if (_3621)\n    {\n        int param = (int(_2344.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3633 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3634 = _3633.z;\n        if (_3634 > 0.5)\n        {\n            traced = true;\n            float _3647 = dot(_682.fa_ct_fwd.xyz, world) + _682.fa_ct_fwd.w;\n            float _3653 = ((0.00200000009499490261077880859375 * _3647) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3659 = float4(world, 1.0);\n            float _3664 = dot(_682.fa_ct_vpw, _3659);\n            if (_3664 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3681 = float2(dot(_682.fa_ct_vpx, _3659), dot(_682.fa_ct_vpy, _3659)) / float2(_3664);\n                float _3686 = (_3681.x * 0.5) + 0.5;\n                float _3690;\n                if (_682.fa_ct_a.y > 0.5)\n                {\n                    _3690 = (_3681.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3690 = 0.5 - (_3681.y * 0.5);\n                }\n                bool _3706 = _3686 >= 0.0;\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3686 < 1.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                bool _3718;\n                if (_3712)\n                {\n                    _3718 = _3690 >= 0.0;\n                }\n                else\n                {\n                    _3718 = _3712;\n                }\n                bool _3724;\n                if (_3718)\n                {\n                    _3724 = _3690 < 1.0;\n                }\n                else\n                {\n                    _3724 = _3718;\n                }\n                if (_3724)\n                {\n                    int2 _3731 = int2(_682.fa_ct_a.zw);\n                    int2 _3742 = clamp(int2(float2(_3686, _3690) * _682.fa_ct_a.zw), int2(0), _3731 - int2(1));\n                    float _3746;\n                    if (_3634 < 1.5)\n                    {\n                        _3746 = 1.0;\n                    }\n                    else\n                    {\n                        _3746 = (_3634 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3761 = fa_screen_tex.read(uint2(_3742), 0);\n                    bool _3764 = _3761.w > 0.5;\n                    bool _3774;\n                    if (_3764)\n                    {\n                        _3774 = abs(_3647 - _3761.x) <= _3653;\n                    }\n                    else\n                    {\n                        _3774 = _3764;\n                    }\n                    if (_3774)\n                    {\n                        best = mod(floor(_3761.z / _3746), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3742 + int2(-1);\n                        int2 param_2 = _3731;\n                        float param_3 = _3647;\n                        float param_4 = _3653;\n                        float param_5 = _3746;\n                        float param_6 = best;\n                        float _3800 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3800;\n                        int2 param_7 = _3742 + int2(0, -1);\n                        int2 param_8 = _3731;\n                        float param_9 = _3647;\n                        float param_10 = _3653;\n                        float param_11 = _3746;\n                        float param_12 = _3800;\n                        float _3815 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3815;\n                        int2 param_13 = _3742 + int2(1, -1);\n                        int2 param_14 = _3731;\n                        float param_15 = _3647;\n                        float param_16 = _3653;\n                        float param_17 = _3746;\n                        float param_18 = _3815;\n                        float _3830 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3830;\n                        int2 param_19 = _3742 + int2(-1, 0);\n                        int2 param_20 = _3731;\n                        float param_21 = _3647;\n                        float param_22 = _3653;\n                        float param_23 = _3746;\n                        float param_24 = _3830;\n                        float _3845 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3845;\n                        int2 param_25 = _3742 + int2(1, 0);\n                        int2 param_26 = _3731;\n                        float param_27 = _3647;\n                        float param_28 = _3653;\n                        float param_29 = _3746;\n                        float param_30 = _3845;\n                        float _3860 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3860;\n                        int2 param_31 = _3742 + int2(-1, 1);\n                        int2 param_32 = _3731;\n                        float param_33 = _3647;\n                        float param_34 = _3653;\n                        float param_35 = _3746;\n                        float param_36 = _3860;\n                        float _3875 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3875;\n                        int2 param_37 = _3742 + int2(0, 1);\n                        int2 param_38 = _3731;\n                        float param_39 = _3647;\n                        float param_40 = _3653;\n                        float param_41 = _3746;\n                        float param_42 = _3875;\n                        float _3890 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3890;\n                        int2 param_43 = _3742 + int2(1);\n                        int2 param_44 = _3731;\n                        float param_45 = _3647;\n                        float param_46 = _3653;\n                        float param_47 = _3746;\n                        float param_48 = _3890;\n                        float _3905 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3905;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3908 = !traced;\n    bool _3915;\n    if (!_3908)\n    {\n        _3915 = _682.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3915 = _3908;\n    }\n    if (_3915)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _682, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2344, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2344, texture2d<float> fa_screen_tex)\n{\n    bool _6067 = _682.fa_ct_a.x < 0.5;\n    bool _6074;\n    if (!_6067)\n    {\n        _6074 = _2344.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6074 = _6067;\n    }\n    if (_6074)\n    {\n        return 1.0;\n    }\n    int param = (int(_2344.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6087 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6088 = _6087.y;\n    float len = _6088;\n    if (_6088 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6100 = length(world - _682.fa_camera_pos.xyz);\n    float _6109 = 1.0 - smoothstep(0.5 * _682.fa_ct_b.x, _682.fa_ct_b.x, _6100);\n    if (_6109 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6115 = len;\n    float _6118 = fast::min(_6115, 0.89999997615814208984375 * dist);\n    len = _6118;\n    float _6123 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6100);\n    float _6128 = _6123 + (0.5 * _6118);\n    float3 _6134 = world + (gn * _6123);\n    float _6136 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _6197;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6151 = (float(k) + _6136) * 0.083333335816860198974609375;\n        float3 _6159 = _6134 + (l * (_6151 * len));\n        float4 _6165 = float4(_6159, 1.0);\n        float _6170 = dot(_682.fa_ct_vpw, _6165);\n        if (_6170 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6188 = float2(dot(_682.fa_ct_vpx, _6165), dot(_682.fa_ct_vpy, _6165)) / float2(_6170);\n        float _6192 = _6188.x * 0.5;\n        float _6193 = _6192 + 0.5;\n        if (_682.fa_ct_a.y > 0.5)\n        {\n            _6197 = (_6188.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6197 = 0.5 - (_6188.y * 0.5);\n        }\n        bool _6213 = _6193 < 0.0;\n        bool _6220;\n        if (!_6213)\n        {\n            _6220 = _6193 >= 1.0;\n        }\n        else\n        {\n            _6220 = _6213;\n        }\n        bool _6227;\n        if (!_6220)\n        {\n            _6227 = _6197 < 0.0;\n        }\n        else\n        {\n            _6227 = _6220;\n        }\n        bool _6234;\n        if (!_6227)\n        {\n            _6234 = _6197 >= 1.0;\n        }\n        else\n        {\n            _6234 = _6227;\n        }\n        if (_6234)\n        {\n            break;\n        }\n        float4 _6258 = fa_screen_tex.read(uint2(clamp(int2(float2(_6193, _6197) * _682.fa_ct_a.zw), int2(0), int2(_682.fa_ct_a.zw) - int2(1))), 0);\n        if (_6258.w < 0.5)\n        {\n            continue;\n        }\n        float _6276 = (dot(_682.fa_ct_fwd.xyz, _6159) + _682.fa_ct_fwd.w) - _6258.x;\n        if ((_6276 > _6123) && (_6276 < _6128))\n        {\n            occ = fast::max(occ, (1.0 - (_6151 * _6151)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6193, 0.5 - _6192), fast::min(_6197, 1.0 - _6197))));\n        }\n    }\n    return 1.0 - (occ * _6109);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2344, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6938 = fa_baked_keep(param, _682, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6938 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _682, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6964 = fa_light_sample_n(param_2, param_3, param_4, _682, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _10634 = _6964.color;\n    float _10635 = _6964.attenuation;\n    float _10636 = _6964.shadow;\n    bool _6967 = _6964.type == 0;\n    if (_6967 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6964.direction;\n        float _6978 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _682, fa_shadow_smp, gl_FragCoord, _2344, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _10636 = _6978;\n        _10634 *= _6978;\n    }\n    else\n    {\n        bool _6989 = _6964.type != 0;\n        bool _6995;\n        if (_6989)\n        {\n            _6995 = _10635 > 0.0;\n        }\n        else\n        {\n            _6995 = _6989;\n        }\n        if (_6995)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _682);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6964.direction;\n            float _7014 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _682, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2344, fa_shadow_tex, fa_screen_tex);\n            _10636 = _7014;\n            _10634 *= _7014;\n        }\n    }\n    bool _7024 = _682.fa_ct_a.x > 0.5;\n    bool _7030;\n    if (_7024)\n    {\n        _7030 = _10635 > 0.0;\n    }\n    else\n    {\n        _7030 = _7024;\n    }\n    if (_7030)\n    {\n        float _7037;\n        if (_6967)\n        {\n            _7037 = 1000000000.0;\n        }\n        else\n        {\n            _7037 = _6964._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6964.direction;\n        float param_18 = _7037;\n        float _7055 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _682, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2344, fa_screen_tex);\n        _10636 *= _7055;\n        _10634 *= _7055;\n    }\n    float _7068 = _10635;\n    float _7069 = _7068 * _6938;\n    _10635 = _7069;\n    float3 _7073 = _10634;\n    float3 _7074 = _7073 * _6938;\n    _10634 = _7074;\n    return LightSample{ _6964.direction, _7074, _7069, _10636, _6964._distance, _6964.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7108 = v - (n * dot(v, n));\n    float3 t = _7108;\n    float _7112 = dot(_7108, _7108);\n    float l2 = _7112;\n    if (_7112 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7122;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7122 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7122 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7122;\n        l2 = dot(_7122, _7122);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7509;\n    if ((j == 0) || (j == 7))\n    {\n        _7509 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7519;\n        if ((j == 3) || (j == 4))\n        {\n            _7519 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7519 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7509 = _7519;\n    }\n    float _7540;\n    if ((j == 1) || (j == 2))\n    {\n        _7540 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7549;\n        if ((j == 5) || (j == 6))\n        {\n            _7549 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7549 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7540 = _7549;\n    }\n    return (pc + (ex * _7509)) + (ey * _7540);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7157 = dot(a, a);\n    float _7161 = dot(b, b);\n    if ((_7157 < 1.0000000195414813782625560981111e-24) || (_7161 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7175 = a * rsqrt(_7157);\n    float3 _7180 = b * rsqrt(_7161);\n    float _7184 = dot(_7175, _7180);\n    float _7187 = abs(_7184);\n    float g = (((((((((((0.0416471660137176513671875 * _7187) - 0.1924748718738555908203125) * _7187) + 0.4179156124591827392578125) * _7187) - 0.616057217121124267578125) * _7187) + 0.777722418308258056640625) * _7187) - 0.999542415142059326171875) * _7187) + 1.570791721343994140625;\n    if (_7184 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7184 * _7184), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7175, _7180) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7244 = a.z > 0.0;\n    bool _7248 = b.z > 0.0;\n    if (_7244 && _7248)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7244 != _7248)\n        {\n            float3 _7283 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7283.z = 0.0;\n            if (_7244)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7283;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7283;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7283;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7283;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7332 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7358 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7384 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7410 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7332;\n    float3 param_1 = _7358;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7358;\n    float3 param_7 = _7384;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7384;\n    float3 param_13 = _7410;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7410;\n    float3 param_19 = _7332;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7578 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7596;\n    for (int k = 0; k < (2 * _7578); k++)\n    {\n        bool _7593 = k >= _7578;\n        if (_7593)\n        {\n            _7596 = k - _7578;\n        }\n        else\n        {\n            _7596 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7578 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7642 = 2 * _7596;\n            int param_4 = _7642 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7642 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7642 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7593));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7690 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7593)\n        {\n            float2 _10904 = sum;\n            _10904.y = _10904.y + _7690;\n            sum = _10904;\n        }\n        else\n        {\n            float2 _10907 = sum;\n            _10907.x = _10907.x + _7690;\n            sum = _10907;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7714 = fa_light_base(param, _682);\n    int param_1 = _7714;\n    int param_2 = _7714 + 1;\n    int param_3 = _7714 + 2;\n    int param_4 = _7714 + 4;\n    float4 _7736 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7714 + 5;\n    float4 _7741 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7714 + 6;\n    float4 _7746 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7747 = _7746.w;\n    float3 _7752 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7754 = _7747 < 1.5;\n    bool _7761;\n    if (_7754)\n    {\n        _7761 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7752) >= 0.0;\n    }\n    else\n    {\n        _7761 = _7754;\n    }\n    if (_7761)\n    {\n        return float3(0.0);\n    }\n    bool _7770 = (_7747 > 0.5) && _7754;\n    float _7774 = _7770 ? 1.0539000034332275390625 : 1.0;\n    float3 _7777 = _7736.xyz;\n    float _7779 = _7736.w;\n    float3 _7785 = _7741.xyz;\n    float _7787 = _7741.w;\n    float3 up = _7785 * (_7787 * _7774);\n    float _7793;\n    if (_7770)\n    {\n        _7793 = (3.1415927410125732421875 * _7779) * _7779;\n    }\n    else\n    {\n        _7793 = (4.0 * _7779) * _7787;\n    }\n    if (_7747 > 1.5)\n    {\n        float3 _7819 = cross(_7777, -_7752);\n        float3 perp = _7819;\n        float _7823 = dot(_7819, _7819);\n        float3 _7826;\n        if (_7823 > 1.0000000133514319600180897396058e-10)\n        {\n            _7826 = perp * rsqrt(_7823);\n        }\n        else\n        {\n            _7826 = _7785;\n        }\n        perp = _7826;\n        up = _7826 * _7787;\n    }\n    float _7847 = fast::max(_7793, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7857 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7857;\n    float3 param_10 = n;\n    float3 param_11 = _7752;\n    float3 param_12 = _7857;\n    float3 param_13 = n;\n    float3 param_14 = _7777 * (_7779 * _7774);\n    float3 param_15 = _7857;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7888 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _7888;\n    float2 param_21 = _7888 + float2(64.0, 0.0);\n    float4 _7898 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7747;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7910 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7910.x) + (((f0 * _7898.x) + ((float3(f90) - f0) * _7898.y)) * _7910.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7752, _7752)) + _7847) / _7847) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _682) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5678 = 1.0 / alpha;\n    return ((2.0 + _5678) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5678)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5713 = fast::max(dot(L.nc, l), 0.0);\n    float _5719 = fast::max(dot(L.nc, h), 0.0);\n    float _5728 = ((_5719 * _5719) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5728) * _5728)) * (0.5 / fast::max(mix((2.0 * _5713) * L.coat_ndv, _5713 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5713)) * _5713;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _682, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7947;\n    if (bool(L.sheen_on))\n    {\n        _7947 = L.sheen_scale;\n    }\n    else\n    {\n        _7947 = 1.0;\n    }\n    float3 result = base * (L.keep * _7947);\n    float3 _7960 = fast::normalize(l + v);\n    int param = li;\n    float3 _7971 = fa_light_rgb(param, _682, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _7980 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _7960), 0.0);\n        float param_3 = _7980;\n        float param_4 = ndv;\n        result += ((L.sheen * _7971) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7980)) * _7980) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7960;\n        float param_8 = fast::max(dot(v, _7960), 0.0);\n        result += (_7971 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5581 = tdh / at;\n    float _5585 = bdh / ab;\n    float _5597 = ((_5581 * _5581) + (_5585 * _5585)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5597) * _5597);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5781 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5785 = fast::max(_5781 * 0.25, 1.0);\n    float _5807 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5811 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5807) * powr(sqrt(fast::max(1.0 - (_5807 * _5807), 0.0)), _5781)) * (_5781 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5811) * powr(sqrt(fast::max(1.0 - (_5811 * _5811), 0.0)), _5785)) * (_5785 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5858 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5871 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5937 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5937) * _5937);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5871 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5858);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5871;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5871 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5858, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5858));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4843 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4846 = _4843.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4846 * _4846, exp2((-9.27999973297119140625) * ndv)) * _4846) + _4843.y)) + _4843.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4274 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4281 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4288 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4294 = dot(bx.xyz, d);\n    float _4298 = dot(by.xyz, d);\n    float _4302 = dot(bz.xyz, d);\n    float _4308;\n    if (_4294 > 9.9999999747524270787835121154785e-07)\n    {\n        _4308 = (1.0 - _4274) / _4294;\n    }\n    else\n    {\n        float _4322;\n        if (_4294 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4322 = ((-1.0) - _4274) / _4294;\n        }\n        else\n        {\n            _4322 = 1000000015047466219876688855040.0;\n        }\n        _4308 = _4322;\n    }\n    float tx = _4308;\n    float _4339;\n    if (_4298 > 9.9999999747524270787835121154785e-07)\n    {\n        _4339 = (1.0 - _4281) / _4298;\n    }\n    else\n    {\n        float _4352;\n        if (_4298 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4352 = ((-1.0) - _4281) / _4298;\n        }\n        else\n        {\n            _4352 = 1000000015047466219876688855040.0;\n        }\n        _4339 = _4352;\n    }\n    float ty = _4339;\n    float _4368;\n    if (_4302 > 9.9999999747524270787835121154785e-07)\n    {\n        _4368 = (1.0 - _4288) / _4302;\n    }\n    else\n    {\n        float _4381;\n        if (_4302 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4381 = ((-1.0) - _4288) / _4302;\n        }\n        else\n        {\n            _4381 = 1000000015047466219876688855040.0;\n        }\n        _4368 = _4381;\n    }\n    float _4393 = tx;\n    float _4396 = (_4393 > 0.0) ? _4393 : 1000000015047466219876688855040.0;\n    tx = _4396;\n    float _4397 = ty;\n    float _4400 = (_4397 > 0.0) ? _4397 : 1000000015047466219876688855040.0;\n    ty = _4400;\n    float _4410 = fast::min(_4396, fast::min(_4400, (_4368 > 0.0) ? _4368 : 1000000015047466219876688855040.0));\n    if (_4410 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4426 = (fa_world_pos + (d * _4410)) - posw.xyz;\n    float3 _4431;\n    if (dot(_4426, _4426) > 1.0000000133514319600180897396058e-10)\n    {\n        _4431 = fast::normalize(_4426);\n    }\n    else\n    {\n        _4431 = d;\n    }\n    return _4431;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4106;\n    if (lv == 0)\n    {\n        _4106 = 0.0;\n    }\n    else\n    {\n        _4106 = res + 2.0;\n    }\n    float _4116;\n    if (lv == 0)\n    {\n        _4116 = 0.0;\n    }\n    else\n    {\n        _4116 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4106, _4116)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4162;\n    if (res > 64.5)\n    {\n        _4162 = 5.0;\n    }\n    else\n    {\n        _4162 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4177 = fast::clamp(rough, 0.0, 1.0) * (_4162 - 1.0);\n    int _4184 = int(fast::min(floor(_4177), _4162 - 2.0));\n    float _4189 = _4177 - float(_4184);\n    float3 param = d;\n    float2 _4193 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4184;\n    float2 param_4 = _4193;\n    float3 _4203 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4189 < 0.00200000009499490261077880859375)\n    {\n        return _4203;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4184 + 1;\n    float2 param_8 = _4193;\n    return mix(_4203, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4189));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _682, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4457 = (1.0 - _682.fa_rpa_tile.w) - _682.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4461 = _4457 > 0.0005000000237487256526947021484375;\n    bool _4468;\n    if (_4461)\n    {\n        _4468 = _682.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4468 = _4461;\n    }\n    if (_4468)\n    {\n        float _4474 = rough * rough;\n        float _4505 = 0.60000002384185791015625 * _4474;\n        outc = mix(mix(_682.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_682.fa_env_horizon.xyz, _682.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4474)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4505, 0.0500000007450580596923828125 + _4505, d.y))), ((_682.fa_env_sky.xyz + _682.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4474 * 0.60000002384185791015625)) * _4457;\n    }\n    float4 _4569;\n    float4 _4590;\n    float4 _4604;\n    float4 _4618;\n    float4 _4632;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _682.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4457;\n        bool _4559;\n        if (_4461)\n        {\n            _4559 = _682.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4559 = _4461;\n        }\n        bool run = _4559;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4569 = _682.fa_rpa_tile;\n            }\n            else\n            {\n                _4569 = _682.fa_rpb_tile;\n            }\n            origin = _4569.xy;\n            res = _4569.z;\n            wgt = _4569.w;\n            run = _4569.w > 0.0;\n            if (t == 1)\n            {\n                _4590 = _682.fa_rpa_pos;\n            }\n            else\n            {\n                _4590 = _682.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4604 = _682.fa_rpa_bx;\n            }\n            else\n            {\n                _4604 = _682.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4618 = _682.fa_rpa_by;\n            }\n            else\n            {\n                _4618 = _682.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4632 = _682.fa_rpa_bz;\n            }\n            else\n            {\n                _4632 = _682.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4590;\n                float4 param_2 = _4604;\n                float4 param_3 = _4618;\n                float4 param_4 = _4632;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_682);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _682, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5401 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5401, _5401) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5401), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5429;\n            if (L.aniso >= 0.0)\n            {\n                _5429 = L.b;\n            }\n            else\n            {\n                _5429 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5429, v), _5429), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5460 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5460.x) + (float3(L.f90) * _5460.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5530 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5530.x) + _5530.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _682, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _682)\n{\n    return fast::max(floor(_682.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _682)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _682).y;\n    }\n    return float2(_682.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _682, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6380 = fa_xm_size(param, _682);\n    int param_1 = k;\n    float2 _6384 = fa_xm_origin(param_1, _682);\n    float2 _6390 = (uv * _6380) - float2(0.5);\n    float2 _6393 = fract(_6390);\n    float2 _6396 = floor(_6390);\n    float2 param_2 = _6380;\n    float2 param_3 = _6384;\n    float2 param_4 = _6396;\n    float2 param_5 = _6380;\n    float2 param_6 = _6384;\n    float2 param_7 = _6396 + float2(1.0, 0.0);\n    float2 param_8 = _6380;\n    float2 param_9 = _6384;\n    float2 param_10 = _6396 + float2(0.0, 1.0);\n    float2 param_11 = _6380;\n    float2 param_12 = _6384;\n    float2 param_13 = _6396 + float2(1.0);\n    float3 _6438 = float3(_6393.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6438), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6438), float3(_6393.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _682, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6457 = fast::max(_682.fa_tr_b.w - 1.0, 0.0);\n    float _6461 = fast::clamp(lod, 0.0, _6457);\n    int _6465 = int(floor(_6461));\n    int param = _6465;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _682, fa_shadow_smp, fa_screen_tex);\n    float _6475 = float(_6465);\n    float _6476 = _6461 - _6475;\n    bool _6478 = _6476 > 0.001000000047497451305389404296875;\n    bool _6485;\n    if (_6478)\n    {\n        _6485 = _6475 < _6457;\n    }\n    else\n    {\n        _6485 = _6478;\n    }\n    if (_6485)\n    {\n        int param_2 = _6465 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _682, fa_shadow_smp, fa_screen_tex), float3(_6476));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _682, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6511 = fa_env_brdf(param, param_1);\n    float3 _6535 = ((float3(1.0) - fast::clamp((f0 * _6511.x) + (float3(f90) * _6511.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6535;\n    float _6541 = fast::max(s.thickness, 0.0);\n    bool _6546 = _6541 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6546)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6541);\n    }\n    bool _6571 = _682.fa_tr_a.w > 1.5;\n    bool _6577;\n    if (_6571)\n    {\n        _6577 = _682.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6577 = _6571;\n    }\n    bool _6584;\n    if (!_6577)\n    {\n        _6584 = _682.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6584 = _6577;\n    }\n    if (_6584)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6599 = float4(fa_world_pos, 1.0);\n    float _6604 = dot(_682.fa_ct_vpw, _6599);\n    float2 uv0 = float2(0.5);\n    if (_6604 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6622 = float2(dot(_682.fa_ct_vpx, _6599), dot(_682.fa_ct_vpy, _6599)) / float2(_6604);\n        float _6630;\n        if (_682.fa_ct_a.y > 0.5)\n        {\n            _6630 = (_6622.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6630 = 0.5 - (_6622.y * 0.5);\n        }\n        uv0 = float2((_6622.x * 0.5) + 0.5, _6630);\n    }\n    if (_682.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6651 = fa_xm_size(param_2, _682);\n        float2 _6659 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6651);\n        if (fa_screen_tex.read(uint2(int2(_6659)), 0).w > 0.5)\n        {\n            int _6679 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6702 = abs(dx) > _6679;\n                    bool _6710;\n                    if (!_6702)\n                    {\n                        _6710 = abs(dy) > _6679;\n                    }\n                    else\n                    {\n                        _6710 = _6702;\n                    }\n                    if (_6710)\n                    {\n                        continue;\n                    }\n                    float4 _6731 = fa_screen_tex.read(uint2(int2(fast::clamp(_6659 + float2(float(dx), float(dy)), float2(0.0), _6651 - float2(1.0)))), 0);\n                    if (_6731.w > 0.5)\n                    {\n                        acc += _6731.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6535 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6546)\n    {\n        float4 _6779 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6541), 1.0);\n        float _6784 = dot(_682.fa_ct_vpw, _6779);\n        uv = float2(0.5);\n        if (_6784 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6801 = float2(dot(_682.fa_ct_vpx, _6779), dot(_682.fa_ct_vpy, _6779)) / float2(_6784);\n            float _6809;\n            if (_682.fa_ct_a.y > 0.5)\n            {\n                _6809 = (_6801.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6809 = 0.5 - (_6801.y * 0.5);\n            }\n            uv = float2((_6801.x * 0.5) + 0.5, _6809);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_682.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _682, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2344)\n{\n    if (_2344.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3303 = int(_2344.fa_shadow_cfg.x + 0.5);\n    float _3313 = dot(world - _2344.fa_shadow_eye.xyz, _2344.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3318 = _3303 > 0;\n    bool _3327;\n    if (_3318)\n    {\n        int param = _3303 - 1;\n        _3327 = _3313 <= fa_shadow_split_at(param, _2344);\n    }\n    else\n    {\n        _3327 = _3318;\n    }\n    if (_3327)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3333 = _3303 > 1;\n        bool _3340;\n        if (_3333)\n        {\n            _3340 = _3313 > _2344.fa_shadow_split.x;\n        }\n        else\n        {\n            _3340 = _3333;\n        }\n        if (_3340)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3346 = _3303 > 2;\n        bool _3353;\n        if (_3346)\n        {\n            _3353 = _3313 > _2344.fa_shadow_split.y;\n        }\n        else\n        {\n            _3353 = _3346;\n        }\n        if (_3353)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3359 = _3303 > 3;\n        bool _3366;\n        if (_3359)\n        {\n            _3366 = _3313 > _2344.fa_shadow_split.z;\n        }\n        else\n        {\n            _3366 = _3359;\n        }\n        if (_3366)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8132 = int2(frag) & int2(3);\n    int _8135 = _8132.x;\n    int _8138 = _8132.y;\n    int _8139 = _8138 & 1;\n    int _8152 = _8138 >> 1;\n    return (float((4 * ((2 * ((_8135 & 1) ^ _8139)) + _8139)) + ((2 * ((_8135 >> 1) ^ _8152)) + _8152)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _682, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8175 = _682.fa_retro.z > 0.5;\n    if (_8175)\n    {\n        float3 param = c;\n        float3 _8180 = fa_linear_to_srgb(param);\n        c = _8180;\n    }\n    float _8185 = exp2(_682.fa_retro.x) - 1.0;\n    float _8190;\n    if (_682.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8190 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8190 = 0.5;\n    }\n    c = floor((c * _8185) + float3(_8190)) / float3(_8185);\n    if (_8175)\n    {\n        float3 param_2 = c;\n        float3 _8216 = fa_srgb_to_linear(param_2);\n        c = _8216;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _682 [[buffer(1)]], constant fa_material& _8048 [[buffer(5)]], constant fa_shadows& _2344 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    float3 _10155 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _10155 = -_10155;\n    }\n    float2 param = in.fa_uv;\n    float2 _9428 = fa_retro_uv(param, _682, gl_FragCoord);\n    float3 _9438 = fast::normalize(_682.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _682, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _10155, in.fa_world_tangent, _9428, in.fa_vertex_color, _9438, short(gl_FrontFacing) };\n    Surface _9446 = fa_standard_surface(param_2, _682, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10186 = _9446.albedo;\n    float _10187 = _9446.alpha;\n    float3 _10188 = _9446.normal;\n    float _10189 = _9446.metallic;\n    float _10190 = _9446.roughness;\n    float _10191 = _9446.occlusion;\n    float3 _10192 = _9446.emission;\n    float _10193 = _9446.clearcoat;\n    float _10194 = _9446.clearcoat_roughness;\n    float3 _10195 = _9446.sheen_color;\n    float _10196 = _9446.sheen_roughness;\n    float _10197 = _9446.anisotropy;\n    float _10198 = _9446.anisotropy_rotation;\n    float _10199 = _9446.specular;\n    float _10200 = _9446.ior;\n    float3 _10201 = _9446.specular_color;\n    float _10202 = _9446.transmission;\n    float _10203 = _9446.thickness;\n    float3 _10204 = _9446.attenuation_color;\n    float _10205 = _9446.attenuation_distance;\n    float _10206 = _9446.hair;\n    float _10207 = _9446.hair_shift;\n    float _10208 = _9446.hair_secondary_shift;\n    float3 _10209 = _9446.hair_secondary_color;\n    float _10210 = _9446.hair_wrap;\n    float2 _10211 = _9446.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _10155, in.fa_world_tangent, _9428, in.fa_vertex_color, _9438, short(gl_FrontFacing) };\n    Surface param_4 = _9446;\n    surface(param_3, param_4, tint, _8048);\n    _10186 = param_4.albedo;\n    _10187 = param_4.alpha;\n    _10188 = param_4.normal;\n    _10189 = param_4.metallic;\n    _10190 = param_4.roughness;\n    _10191 = param_4.occlusion;\n    _10192 = param_4.emission;\n    _10193 = param_4.clearcoat;\n    _10194 = param_4.clearcoat_roughness;\n    _10195 = param_4.sheen_color;\n    _10196 = param_4.sheen_roughness;\n    _10197 = param_4.anisotropy;\n    _10198 = param_4.anisotropy_rotation;\n    _10199 = param_4.specular;\n    _10200 = param_4.ior;\n    _10201 = param_4.specular_color;\n    _10202 = param_4.transmission;\n    _10203 = param_4.thickness;\n    _10204 = param_4.attenuation_color;\n    _10205 = param_4.attenuation_distance;\n    _10206 = param_4.hair;\n    _10207 = param_4.hair_shift;\n    _10208 = param_4.hair_secondary_shift;\n    _10209 = param_4.hair_secondary_color;\n    _10210 = param_4.hair_wrap;\n    _10211 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _10155;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _682, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10186 = param_7;\n    _10188 = param_8;\n    if (_682.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _10186, _10187, _10188, _10189, _10190, _10191, _10192, _10193, _10194, _10195, _10196, _10197, _10198, _10199, _10200, _10201, _10202, _10203, _10204, _10205, _10206, _10207, _10208, _10209, _10210, _10211 };\n        fa_apply_weather(param_9, _682);\n        _10186 = param_9.albedo;\n        _10187 = param_9.alpha;\n        _10188 = param_9.normal;\n        _10189 = param_9.metallic;\n        _10190 = param_9.roughness;\n        _10191 = param_9.occlusion;\n        _10192 = param_9.emission;\n        _10193 = param_9.clearcoat;\n        _10194 = param_9.clearcoat_roughness;\n        _10195 = param_9.sheen_color;\n        _10196 = param_9.sheen_roughness;\n        _10197 = param_9.anisotropy;\n        _10198 = param_9.anisotropy_rotation;\n        _10199 = param_9.specular;\n        _10200 = param_9.ior;\n        _10201 = param_9.specular_color;\n        _10202 = param_9.transmission;\n        _10203 = param_9.thickness;\n        _10204 = param_9.attenuation_color;\n        _10205 = param_9.attenuation_distance;\n        _10206 = param_9.hair;\n        _10207 = param_9.hair_shift;\n        _10208 = param_9.hair_secondary_shift;\n        _10209 = param_9.hair_secondary_color;\n        _10210 = param_9.hair_wrap;\n        _10211 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_682.fa_emissive.w > 0.5)\n    {\n        result = _10186;\n    }\n    else\n    {\n        float3 _9495 = fast::normalize(_10188);\n        float _9502 = fast::clamp(_10189, 0.0, 1.0);\n        float _9506 = fast::clamp(_10190, 0.0500000007450580596923828125, 1.0);\n        float _9510 = _9506 * _9506;\n        float _9514 = _9510 * _9510;\n        float _9519 = fast::max(dot(_9495, _9438), 9.9999997473787516355514526367188e-05);\n        float _9525 = 1.0 - _9502;\n        float _9526 = fast::clamp(_10202, 0.0, 1.0) * _9525;\n        float3 _9535 = (_10186 * _9525) * (1.0 - _9526);\n        float3 _9542 = mix(float3(0.039999999105930328369140625), _10186, float3(_9502));\n        float3 f0 = _9542;\n        SurfaceInput param_10 = SurfaceInput{ in.fa_world_pos, _10155, in.fa_world_tangent, _9428, in.fa_vertex_color, _9438, short(gl_FrontFacing) };\n        Surface param_11 = Surface{ _10186, _10187, _10188, _10189, _10190, _10191, _10192, _10193, _10194, _10195, _10196, _10197, _10198, _10199, _10200, _10201, _10202, _10203, _10204, _10205, _10206, _10207, _10208, _10209, _10210, _10211 };\n        float3 param_12 = _9495;\n        float3 param_13 = _9438;\n        float param_14 = _9502;\n        float param_15 = _9506;\n        float3 param_16 = _9542;\n        FaLayers _9558 = fa_layers_setup(param_10, param_11, param_12, param_13, param_14, param_15, param_16);\n        f0 = param_16;\n        float3 param_17 = _9495;\n        float3 lit = (fa_indirect_diffuse(param_17, _682, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _9535) * _10191;\n        if (_9558.on)\n        {\n            lit *= _9558.base_scale;\n        }\n        int _9580 = fa_cl_ndir + fa_cl_local;\n        float _9645;\n        for (int ln = 0; ln < _9580; ln++)\n        {\n            int param_18 = ln;\n            int _9593 = fa_cl_light(param_18, _682, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_19 = _9593;\n            if (fa_baked_keep(param_19, _682, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_20 = _9593;\n            float3 param_21 = in.fa_world_pos;\n            float3 param_22 = _10155;\n            LightSample _9609 = fa_light_shadowed(param_20, param_21, param_22, fa_rt_slope, _682, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2344, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _9617 = fast::max(dot(_9495, _9609.direction), 0.0);\n            float _9623 = _9609.attenuation * _9609.shadow;\n            float3 _9628 = fast::normalize(_9609.direction + _9438);\n            float _9633 = fast::max(dot(_9495, _9628), 0.0);\n            float _9638 = fast::max(dot(_9438, _9628), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9558.on)\n                {\n                    _9645 = _9558.f90;\n                }\n                else\n                {\n                    _9645 = 1.0;\n                }\n                int param_23 = _9593;\n                float3 param_24 = in.fa_world_pos;\n                float3 param_25 = _9495;\n                float3 param_26 = _9438;\n                float3 param_27 = _9535;\n                float3 param_28 = f0;\n                float param_29 = _9645;\n                float param_30 = _9506;\n                float param_31 = _9519;\n                float param_32 = _9623;\n                float3 area = fa_area_shade(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, _682, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_9558.on)\n                {\n                    FaLayers param_33 = _9558;\n                    float3 param_34 = area;\n                    int param_35 = _9593;\n                    float3 param_36 = _9495;\n                    float3 param_37 = _9438;\n                    float3 param_38 = _9609.direction;\n                    float param_39 = _9519;\n                    float param_40 = _9623;\n                    area = fa_area_layers(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, _682, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9558.on)\n                {\n                    FaLayers param_41 = _9558;\n                    float3 param_42 = _9535;\n                    float3 param_43 = f0;\n                    float3 param_44 = _9495;\n                    float3 param_45 = _9438;\n                    float3 param_46 = _9609.direction;\n                    float3 param_47 = _9628;\n                    float param_48 = _9617;\n                    float param_49 = _9519;\n                    float param_50 = _9633;\n                    float param_51 = _9638;\n                    float param_52 = _9510;\n                    float param_53 = _9514;\n                    int param_54 = _9593;\n                    lit += (fa_layers_light(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53) * ((fa_light_rgb(param_54, _682, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _9623));\n                }\n                else\n                {\n                    float _9747 = ((_9633 * _9633) * (_9514 - 1.0)) + 1.0;\n                    int param_55 = _9593;\n                    lit += (((_9535 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _9638, 5.0))) * (((_9514 / ((3.1415927410125732421875 * _9747) * _9747)) * (0.5 / fast::max(mix((2.0 * _9617) * _9519, _9617 + _9519, _9510), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9617))) * (fa_light_rgb(param_55, _682, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_9617 * _9623));\n                }\n            }\n        }\n        FaLayers param_56 = _9558;\n        float3 param_57 = _9495;\n        float3 param_58 = _9438;\n        float3 param_59 = f0;\n        float param_60 = _9506;\n        float param_61 = _10191;\n        lit += fa_layers_ibl(param_56, param_57, param_58, param_59, param_60, param_61, _682, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_9526 > 0.0)\n        {\n            float _9826;\n            if (_9558.on)\n            {\n                _9826 = _9558.f90;\n            }\n            else\n            {\n                _9826 = 1.0;\n            }\n            float _9834;\n            if (_9558.on)\n            {\n                _9834 = _9558.base_scale;\n            }\n            else\n            {\n                _9834 = 1.0;\n            }\n            Surface param_62 = Surface{ _10186, _10187, _10188, _10189, _10190, _10191, _10192, _10193, _10194, _10195, _10196, _10197, _10198, _10199, _10200, _10201, _10202, _10203, _10204, _10205, _10206, _10207, _10208, _10209, _10210, _10211 };\n            float3 param_63 = _9495;\n            float3 param_64 = _9438;\n            float param_65 = _9506;\n            float3 param_66 = f0;\n            float param_67 = _9826;\n            float param_68 = _9834;\n            float param_69 = _9526;\n            float param_70 = fa_tr_blend;\n            float3 _9858 = fa_transmitted(param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, _682, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_70;\n            lit += _9858;\n        }\n        result = lit;\n    }\n    float3 _9865 = result;\n    float3 _9866 = _9865 + _10192;\n    result = _9866;\n    float3 param_71 = _9866;\n    float3 param_72 = in.fa_world_pos;\n    result = fa_shadow_debug(param_71, param_72, _2344);\n    bool _9875 = _682.fa_fog.w > 0.0;\n    bool _9882;\n    if (!_9875)\n    {\n        _9882 = _682.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _9882 = _9875;\n    }\n    if (_9882)\n    {\n        float3 _9891 = in.fa_world_pos - _682.fa_camera_pos.xyz;\n        float _9897 = dot(_9891, _682.fa_fog_c.xyz);\n        bool _9901 = _682.fa_fog_c.w > 0.5;\n        float _9902;\n        if (_9901)\n        {\n            _9902 = _9897;\n        }\n        else\n        {\n            _9902 = length(_9891);\n        }\n        float _9914 = _9902 - _682.fa_fog_b.x;\n        if (_9914 > 0.0)\n        {\n            float _9923 = _682.fa_fog.w * _9914;\n            float tau = _9923 * _9923;\n            if (_682.fa_fog_b.y > 0.0)\n            {\n                float _9939;\n                if (_9901)\n                {\n                    _9939 = in.fa_world_pos.y - (_682.fa_fog_c.y * _9897);\n                }\n                else\n                {\n                    _9939 = _682.fa_camera_pos.y;\n                }\n                float _9960 = mix(_9939, in.fa_world_pos.y, fast::clamp(_682.fa_fog_b.x / _9902, 0.0, 1.0));\n                float _9964 = in.fa_world_pos.y - _9960;\n                float _9969 = _9960 - _682.fa_fog_b.z;\n                float _9974 = in.fa_world_pos.y - _682.fa_fog_b.z;\n                bool _9977 = _9969 <= 0.0;\n                bool _9978 = !_9977;\n                bool _9984;\n                if (_9978)\n                {\n                    _9984 = _682.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9984 = _9977;\n                }\n                float _9985;\n                if (_9984)\n                {\n                    _9985 = _682.fa_fog_b.y;\n                }\n                else\n                {\n                    _9985 = _682.fa_fog_b.y * exp(-fast::min(_682.fa_fog_b.w * _9969, 80.0));\n                }\n                bool _10012;\n                if (_9978)\n                {\n                    _10012 = _682.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10012 = _9977;\n                }\n                float _10013;\n                if (_10012)\n                {\n                    _10013 = _682.fa_fog_b.y * _9969;\n                }\n                else\n                {\n                    _10013 = (_682.fa_fog_b.y * (1.0 - exp(-fast::min(_682.fa_fog_b.w * _9969, 80.0)))) / _682.fa_fog_b.w;\n                }\n                bool _10038 = _9974 <= 0.0;\n                bool _10045;\n                if (!_10038)\n                {\n                    _10045 = _682.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10045 = _10038;\n                }\n                float _10046;\n                if (_10045)\n                {\n                    _10046 = _682.fa_fog_b.y * _9974;\n                }\n                else\n                {\n                    _10046 = (_682.fa_fog_b.y * (1.0 - exp(-fast::min(_682.fa_fog_b.w * _9974, 80.0)))) / _682.fa_fog_b.w;\n                }\n                float _10073;\n                if (abs(_9964) < 0.001000000047497451305389404296875)\n                {\n                    _10073 = _9985;\n                }\n                else\n                {\n                    _10073 = (_10046 - _10013) / _9964;\n                }\n                tau += (_9914 * fast::max(_10073, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_682.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_9902 - _682.fa_retro_b.x) / fast::max(_682.fa_retro_b.y - _682.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _682.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10126 = 1.0 - fa_tr_blend;\n        result /= float3(_10126);\n        _10187 *= _10126;\n    }\n    if (_682.fa_retro.x > 0.0)\n    {\n        float3 param_73 = result;\n        float3 _10143 = fa_retro_depth(param_73, _682, gl_FragCoord);\n        result = _10143;\n    }\n    out.fa_frag_color = float4(result, _10187);\n    return out;\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_68",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_682",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2344",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8048",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _350, thread uint& gl_VertexIndex)\n{\n    int _353 = int(_350.fa_skin_info.y);\n    if (_353 < 0)\n    {\n        return;\n    }\n    int param = _353;\n    float4 _362 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _368 = min(int(_362.x), 64);\n    int _372 = int(_362.y);\n    int _377 = max(int(_362.z), 1);\n    int _381 = int(_362.w);\n    int _384 = _381 & 1;\n    int _385 = 1 + _384;\n    int _389 = _385 + ((_381 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _372)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _429;\n    for (int i = 0; i < _368; i++)\n    {\n        int param_1 = (_353 + 1) + (i >> 1);\n        float4 _424 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _429 = _424.xy;\n        }\n        else\n        {\n            _429 = _424.zw;\n        }\n        int _447 = ((int(_429.x) * _372) + int(gl_VertexIndex)) * _389;\n        int param_2 = _447;\n        int param_3 = _377;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _429.y);\n        if (shading)\n        {\n            if (_384 != 0)\n            {\n                int param_4 = _447 + 1;\n                int param_5 = _377;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _429.y);\n            }\n            if ((_381 & 2) != 0)\n            {\n                int param_6 = _447 + _385;\n                int param_7 = _377;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _429.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _506 = tangent;\n    float3 _508 = _506.xyz + dt;\n    tangent.x = _508.x;\n    tangent.y = _508.y;\n    tangent.z = _508.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _350, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _350, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _101 = _93.fa_retro.x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / float2(_126)) * _122) + float2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _150;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _540 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float2 _712 = _540.uv;\n    VertexData param_6 = _540;\n    vertex0(param_6, raise);\n    _712 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _93.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _573 = fa_retro_snap(param_7, _93);\n    float2 param_8 = _712;\n    float4 param_9 = _573;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _93);\n    gl_Position = _573;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _350 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _350, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _93, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_682",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2344",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8048",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _160 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_160 >> 16) & 255), float((_160 >> 8) & 255), float(_160 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _331)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_331.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _360 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _360;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _360 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _360 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _80)\n{\n    float3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _225 = (dot(model[0].xyz, _221) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _225, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _225), texcoord0 * _80.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _80)\n{\n    bool _88 = _80.fa_retro.x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        float2 _109 = float2(_80.fa_retro.x * _80.fa_retro.y, _80.fa_retro.x) * 0.5;\n        float4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        float2 _125 = (floor(((_110.xy / float2(_113)) * _109) + float2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _80)\n{\n    float2 _137;\n    if (_80.fa_retro.z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _80, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _454 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _80);\n    float2 _622 = _454.uv;\n    VertexData param_6 = _454;\n    vertex0(param_6, raise);\n    _622 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _80.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _487 = fa_retro_snap(param_7, _80);\n    float2 param_8 = _622;\n    float4 param_9 = _487;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _80);\n    gl_Position = _487;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _80 [[buffer(0)]], constant fa_skin& _331 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _580 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _331);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _580;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _80, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_682",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2344",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8048",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float3 fa_lm [[user(locn7)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _350, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _478 = int(_350.fa_skin_info.y);\n    if (_478 < 0)\n    {\n        return;\n    }\n    int param = _478;\n    float4 _487 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _493 = min(int(_487.x), 64);\n    int _497 = int(_487.y);\n    int _502 = max(int(_487.z), 1);\n    int _506 = int(_487.w);\n    int _509 = _506 & 1;\n    int _510 = 1 + _509;\n    int _514 = _510 + ((_506 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _497)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _554;\n    for (int i = 0; i < _493; i++)\n    {\n        int param_1 = (_478 + 1) + (i >> 1);\n        float4 _549 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _554 = _549.xy;\n        }\n        else\n        {\n            _554 = _549.zw;\n        }\n        int _572 = ((int(_554.x) * _497) + int(gl_VertexIndex)) * _514;\n        int param_2 = _572;\n        int param_3 = _502;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _554.y);\n        if (shading)\n        {\n            if (_509 != 0)\n            {\n                int param_4 = _572 + 1;\n                int param_5 = _502;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _554.y);\n            }\n            if ((_506 & 2) != 0)\n            {\n                int param_6 = _572 + _510;\n                int param_7 = _502;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _554.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _631 = tangent;\n    float3 _633 = _631.xyz + dt;\n    tangent.x = _633.x;\n    tangent.y = _633.y;\n    tangent.z = _633.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _350, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _350, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _350)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_350.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _379 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _379;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _379 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _379 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _99)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _99.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _99)\n{\n    bool _107 = _99.fa_retro.x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_99.fa_retro.x * _99.fa_retro.y, _99.fa_retro.x) * 0.5;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / float2(_132)) * _128) + float2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _99)\n{\n    float2 _156;\n    if (_99.fa_retro.z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _99, thread float& raise, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _665 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _99);\n    float2 _848 = _665.uv;\n    VertexData param_6 = _665;\n    vertex0(param_6, raise);\n    _848 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _99.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _698 = fa_retro_snap(param_7, _99);\n    float2 param_8 = _848;\n    float4 param_9 = _698;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _99);\n    gl_Position = _698;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _99 [[buffer(0)]], constant fa_skin& _350 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _350, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _811 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _350);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _811;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _99, raise, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_682",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2344",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8048",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _86)\n{\n    return _86.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _86)\n{\n    float3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * _86.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _86)\n{\n    bool _94 = _86.fa_retro.x > 0.0;\n    bool _101;\n    if (_94)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _94;\n    }\n    if (_101)\n    {\n        float2 _115 = float2(_86.fa_retro.x * _86.fa_retro.y, _86.fa_retro.x) * 0.5;\n        float4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        float2 _131 = (floor(((_116.xy / float2(_119)) * _115) + float2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _86)\n{\n    float2 _143;\n    if (_86.fa_retro.z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _86, thread float& raise, constant fa_vel_params& _364, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _368;\n    if (has_prev)\n    {\n        _368 = _364.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _368 = has_prev;\n    }\n    fa_vtime = fa_time_now(_86);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _383 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _86);\n    float2 _646 = _383.uv;\n    VertexData param_6 = _383;\n    vertex0(param_6, raise);\n    _646 = param_6.uv;\n    float4 _398 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _86.fa_view_proj * _398;\n    float4 _419 = fa_retro_snap(param_7, _86);\n    float2 param_8 = _646;\n    float4 param_9 = _419;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _86);\n    fa_pre_depth = -(_86.fa_light_vp * _398).z;\n    fa_pre_r0 = float3(_86.fa_light_vp[0].x, _86.fa_light_vp[1].x, _86.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_86.fa_light_vp[0].y, _86.fa_light_vp[1].y, _86.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_86.fa_light_vp[0].z, _86.fa_light_vp[1].z, _86.fa_light_vp[2].z);\n    gl_Position = _419;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_368)\n    {\n        fa_vtime.x = _364.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _86);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_364.fa_vel_vp * _398).xyw);\n        fa_vel_prev = float3((_364.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _86 [[buffer(0)]], constant fa_vel_params& _364 [[buffer(2)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _86, raise, _364, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float boost;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float4 fa_inst_v0 [[user(locn0), flat]];\n    float4 fa_inst_v1 [[user(locn1), flat]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load(thread float& raise, thread float4& tint, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float4 param = fa_inst_v0;\n    float4 param_1 = fa_inst_v1;\n    float4 param_2 = float4(0.0);\n    fa_instance_unpack(param, param_1, param_2, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _234, thread float4& gl_FragCoord)\n{\n    float2 _239;\n    if (_234.fa_retro_b.z > 0.5)\n    {\n        _239 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _239 = uv;\n    }\n    return _239;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _217 = fa_linear_to_srgb(param);\n        c = _217;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _226 = fa_srgb_to_linear(param_1);\n            c = _226;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _68;\n    if (bool(i.front_facing))\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_68, _92) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _234, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n    float param = _234.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _291 = fa_tex_fix(param_2, param_3);\n    float4 _972 = base_t;\n    _972.x = _291.x;\n    _972.y = _291.y;\n    _972.z = _291.z;\n    base_t = _972;\n    float4 _307 = (_972 * _234.fa_base_color) * i.vertex_color;\n    float3 _915 = i.world_normal;\n    float2 _938 = float2(0.0);\n    if (_234.fa_maps.z > 0.5)\n    {\n        float param_4 = _234.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _345 = fa_tex_fix(param_6, param_7);\n        float3 m = (_345 * 2.0) - float3(1.0);\n        bool _353 = _234.fa_layers_f.w > 0.5;\n        bool _360;\n        if (_353)\n        {\n            _360 = _234.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _360 = _353;\n        }\n        if (_360)\n        {\n            _938 = m.xy;\n        }\n        else\n        {\n            float3 _369 = m;\n            float2 _371 = _369.xy * _234.fa_maps.x;\n            float3 _980 = _369;\n            _980.x = _371.x;\n            _980.y = _371.y;\n            m = _980;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _980;\n            _915 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n    float param_10 = _234.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _402 = fa_tex_fix(param_12, param_13);\n    float4 _983 = mrt;\n    _983.x = _402.x;\n    _983.y = _402.y;\n    _983.z = _402.z;\n    mrt = _983;\n    float4 _434 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w));\n    float param_14 = _234.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _434.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _446 = fa_tex_fix(param_16, param_17);\n    float param_18 = _234.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_234.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _478 = fa_tex_fix(param_20, param_21);\n    float _920 = _234.fa_layers_a.x;\n    float _921 = _234.fa_layers_a.y;\n    float _924 = _234.fa_layers_a.z;\n    float _923 = _234.fa_layers_b.w;\n    float _926 = _234.fa_layers_c.x;\n    if (_234.fa_layers_c.z > 0.5)\n    {\n        if (mod(_234.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _920 *= _446.y;\n            _921 *= _446.z;\n            _923 *= _434.w;\n        }\n        if (_234.fa_layers_c.z > 1.5)\n        {\n            _924 *= mrt.x;\n            _926 *= mrt.w;\n        }\n    }\n    return Surface{ _307.xyz, _307.w, _915, fast::clamp(_234.fa_pbr.x * _402.z, 0.0, 1.0), fast::clamp(_234.fa_pbr.y * _402.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_234.fa_maps.y * (_446.x - 1.0)), _234.fa_emissive.xyz + (_234.fa_model_emissive.xyz * _478), _920, _921, _234.fa_layers_b.xyz, _923, _924, _234.fa_layers_a.w, _926, _234.fa_layers_c.y, _234.fa_layers_d.xyz, _234.fa_tr_a.x, _234.fa_tr_a.y, _234.fa_tr_b.xyz, _234.fa_tr_a.z, _234.fa_layers_e.x, _234.fa_layers_e.y, _234.fa_layers_e.z, _234.fa_layers_f.xyz, _234.fa_layers_e.w, _938 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, thread float4& tint, constant fa_material& _147)\n{\n    s.emission += ((tint.xyz * tint.w) * _147.boost);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _234 [[buffer(1)]], constant fa_material& _147 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float raise;\n    float4 tint;\n    fa_inst_load(raise, tint, in.fa_inst_v0, in.fa_inst_v1);\n    float3 _786 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _786 = -_786;\n    }\n    float2 param = in.fa_uv;\n    float2 _638 = fa_retro_uv(param, _234, gl_FragCoord);\n    float3 _648 = fast::normalize(_234.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _786, in.fa_world_tangent, _638, in.fa_vertex_color, _648, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _786, in.fa_world_tangent, _638, in.fa_vertex_color, _648, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _234, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, tint, _147);\n    float3 _663 = fast::normalize(param_3.normal);\n    float3 _678 = fast::normalize(float3(dot(in.fa_pre_r0, _663), dot(in.fa_pre_r1, _663), dot(in.fa_pre_r2, _663)));\n    float _690 = _678.z;\n    float2 e = _678.xy / float2((abs(_678.x) + abs(_678.y)) + abs(_690));\n    if (_690 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _733 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _740;\n    if (_733)\n    {\n        _740 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _740 = _733;\n    }\n    if (_740)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _375, thread uint& gl_VertexIndex)\n{\n    int _378 = int(_375.fa_skin_info.y);\n    if (_378 < 0)\n    {\n        return;\n    }\n    int param = _378;\n    float4 _387 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _393 = min(int(_387.x), 64);\n    int _397 = int(_387.y);\n    int _402 = max(int(_387.z), 1);\n    int _406 = int(_387.w);\n    int _409 = _406 & 1;\n    int _410 = 1 + _409;\n    int _414 = _410 + ((_406 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _397)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _454;\n    for (int i = 0; i < _393; i++)\n    {\n        int param_1 = (_378 + 1) + (i >> 1);\n        float4 _449 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _454 = _449.xy;\n        }\n        else\n        {\n            _454 = _449.zw;\n        }\n        int _472 = ((int(_454.x) * _397) + int(gl_VertexIndex)) * _414;\n        int param_2 = _472;\n        int param_3 = _402;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _454.y);\n        if (shading)\n        {\n            if (_409 != 0)\n            {\n                int param_4 = _472 + 1;\n                int param_5 = _402;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _454.y);\n            }\n            if ((_406 & 2) != 0)\n            {\n                int param_6 = _472 + _410;\n                int param_7 = _402;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _454.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _531 = tangent;\n    float3 _533 = _531.xyz + dt;\n    tangent.x = _533.x;\n    tangent.y = _533.y;\n    tangent.z = _533.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _375, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _375, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _116)\n{\n    return _116.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _116)\n{\n    float3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * _116.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _116)\n{\n    bool _123 = _116.fa_retro.x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        float2 _144 = float2(_116.fa_retro.x * _116.fa_retro.y, _116.fa_retro.x) * 0.5;\n        float4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        float2 _160 = (floor(((_145.xy / float2(_148)) * _144) + float2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _116)\n{\n    float2 _172;\n    if (_116.fa_retro.z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _560 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _565 = min(int(_560.x), 64);\n    int _569 = int(_560.y);\n    int _574 = max(int(_560.z), 1);\n    int _578 = int(_560.w);\n    int _586 = (1 + (_578 & 1)) + ((_578 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _569)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _617;\n    for (int i = 0; i < _565; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _612 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _617 = _612.xy;\n        }\n        else\n        {\n            _617 = _612.zw;\n        }\n        int param_2 = ((int(_617.x) * _569) + int(gl_VertexIndex)) * _586;\n        int param_3 = _574;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _617.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _375, thread uint& gl_VertexIndex)\n{\n    int _653 = int(_375.fa_skin_info.z);\n    if (_653 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _653;\n    int param_1 = int(_375.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _375, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, fa_morph_tex, _375, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _116, thread float& raise, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _375, thread uint& gl_VertexIndex, constant fa_vel_params& _759, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _763;\n    if (has_prev)\n    {\n        _763 = _759.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _763 = has_prev;\n    }\n    fa_vtime = fa_time_now(_116);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _778 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _116);\n    float2 _1057 = _778.uv;\n    VertexData param_6 = _778;\n    vertex0(param_6, raise);\n    _1057 = param_6.uv;\n    float4 _793 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _116.fa_view_proj * _793;\n    float4 _814 = fa_retro_snap(param_7, _116);\n    float2 param_8 = _1057;\n    float4 param_9 = _814;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _116);\n    fa_pre_depth = -(_116.fa_light_vp * _793).z;\n    fa_pre_r0 = float3(_116.fa_light_vp[0].x, _116.fa_light_vp[1].x, _116.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_116.fa_light_vp[0].y, _116.fa_light_vp[1].y, _116.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_116.fa_light_vp[0].z, _116.fa_light_vp[1].z, _116.fa_light_vp[2].z);\n    gl_Position = _814;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_763)\n    {\n        fa_vtime.x = _759.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, fa_morph_tex, _375, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _116);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_759.fa_vel_vp * _793).xyw);\n        fa_vel_prev = float3((_759.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _116 [[buffer(0)]], constant fa_vel_params& _759 [[buffer(2)]], constant fa_skin& _375 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _375, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _116, raise, fa_pal_tex, fa_pal_smp, fa_morph_tex, _375, gl_VertexIndex, _759, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _185 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_185 >> 16) & 255), float((_185 >> 8) & 255), float(_185 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _359)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_359.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _387 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _387;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _387 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _387 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _106)\n{\n    return _106.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _106)\n{\n    float3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * _106.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _106)\n{\n    bool _113 = _106.fa_retro.x > 0.0;\n    bool _120;\n    if (_113)\n    {\n        _120 = p.w > 0.0;\n    }\n    else\n    {\n        _120 = _113;\n    }\n    if (_120)\n    {\n        float2 _134 = float2(_106.fa_retro.x * _106.fa_retro.y, _106.fa_retro.x) * 0.5;\n        float4 _135 = p;\n        float _138 = p.w;\n        float _149 = p.w;\n        float2 _150 = (floor(((_135.xy / float2(_138)) * _134) + float2(0.5)) / _134) * _149;\n        p.x = _150.x;\n        p.y = _150.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _106)\n{\n    float2 _162;\n    if (_106.fa_retro.z > 0.5)\n    {\n        _162 = uv * p.w;\n    }\n    else\n    {\n        _162 = uv;\n    }\n    return _162;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _359, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_359.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _507 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _507;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _507 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _507 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _359, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _847 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _359, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _847;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _106, thread float& raise, sampler fa_pal_smp, constant fa_skin& _359, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _645, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _649;\n    if (has_prev)\n    {\n        _649 = _645.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _649 = has_prev;\n    }\n    fa_vtime = fa_time_now(_106);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _664 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _106);\n    float2 _952 = _664.uv;\n    VertexData param_6 = _664;\n    vertex0(param_6, raise);\n    _952 = param_6.uv;\n    float4 _679 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _106.fa_view_proj * _679;\n    float4 _700 = fa_retro_snap(param_7, _106);\n    float2 param_8 = _952;\n    float4 param_9 = _700;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _106);\n    fa_pre_depth = -(_106.fa_light_vp * _679).z;\n    fa_pre_r0 = float3(_106.fa_light_vp[0].x, _106.fa_light_vp[1].x, _106.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_106.fa_light_vp[0].y, _106.fa_light_vp[1].y, _106.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_106.fa_light_vp[0].z, _106.fa_light_vp[1].z, _106.fa_light_vp[2].z);\n    gl_Position = _700;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_649)\n    {\n        fa_vtime.x = _645.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _359, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _106);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_645.fa_vel_vp * _679).xyw);\n        fa_vel_prev = float3((_645.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _106 [[buffer(0)]], constant fa_vel_params& _645 [[buffer(2)]], constant fa_skin& _359 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _907 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _359);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _907;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _106, raise, fa_pal_smp, _359, fa_prev_pal_tex, _645, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float4 fa_inst_v0 [[user(locn0)]];\n    float4 fa_inst_v1 [[user(locn1)]];\n    float3 fa_world_pos [[user(locn2)]];\n    float3 fa_world_normal [[user(locn3)]];\n    float4 fa_world_tangent [[user(locn4)]];\n    float2 fa_uv [[user(locn5)]];\n    float4 fa_vertex_color [[user(locn6)]];\n    float fa_pre_depth [[user(locn7)]];\n    float3 fa_pre_r0 [[user(locn8)]];\n    float3 fa_pre_r1 [[user(locn9)]];\n    float3 fa_pre_r2 [[user(locn10)]];\n    float3 fa_vel_cur [[user(locn11)]];\n    float3 fa_vel_prev [[user(locn12)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _209 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_209 >> 16) & 255), float((_209 >> 8) & 255), float(_209 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1, thread float4& fa_inst_v0, thread float4& fa_inst_v1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _630 = int(_383.fa_skin_info.y);\n    if (_630 < 0)\n    {\n        return;\n    }\n    int param = _630;\n    float4 _639 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _645 = min(int(_639.x), 64);\n    int _649 = int(_639.y);\n    int _654 = max(int(_639.z), 1);\n    int _658 = int(_639.w);\n    int _661 = _658 & 1;\n    int _662 = 1 + _661;\n    int _666 = _662 + ((_658 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _649)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _706;\n    for (int i = 0; i < _645; i++)\n    {\n        int param_1 = (_630 + 1) + (i >> 1);\n        float4 _701 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int _724 = ((int(_706.x) * _649) + int(gl_VertexIndex)) * _666;\n        int param_2 = _724;\n        int param_3 = _654;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _706.y);\n        if (shading)\n        {\n            if (_661 != 0)\n            {\n                int param_4 = _724 + 1;\n                int param_5 = _654;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _706.y);\n            }\n            if ((_658 & 2) != 0)\n            {\n                int param_6 = _724 + _662;\n                int param_7 = _654;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _706.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _783 = tangent;\n    float3 _785 = _783.xyz + dt;\n    tangent.x = _785.x;\n    tangent.y = _785.y;\n    tangent.z = _785.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _383, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_383.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _411 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _411;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _411 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _411 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _130)\n{\n    return _130.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _130)\n{\n    float3 _275 = cross(model[1].xyz, model[2].xyz);\n    float _279 = (dot(model[0].xyz, _275) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_275 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _279, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _279), texcoord0 * _130.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _130)\n{\n    bool _137 = _130.fa_retro.x > 0.0;\n    bool _144;\n    if (_137)\n    {\n        _144 = p.w > 0.0;\n    }\n    else\n    {\n        _144 = _137;\n    }\n    if (_144)\n    {\n        float2 _158 = float2(_130.fa_retro.x * _130.fa_retro.y, _130.fa_retro.x) * 0.5;\n        float4 _159 = p;\n        float _162 = p.w;\n        float _173 = p.w;\n        float2 _174 = (floor(((_159.xy / float2(_162)) * _158) + float2(0.5)) / _158) * _173;\n        p.x = _174.x;\n        p.y = _174.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _130)\n{\n    float2 _186;\n    if (_130.fa_retro.z > 0.5)\n    {\n        _186 = uv * p.w;\n    }\n    else\n    {\n        _186 = uv;\n    }\n    return _186;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_383.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _531 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _531;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _531 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _531 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _812 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _817 = min(int(_812.x), 64);\n    int _821 = int(_812.y);\n    int _826 = max(int(_812.z), 1);\n    int _830 = int(_812.w);\n    int _838 = (1 + (_830 & 1)) + ((_830 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _821)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _869;\n    for (int i = 0; i < _817; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _864 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _869 = _864.xy;\n        }\n        else\n        {\n            _869 = _864.zw;\n        }\n        int param_2 = ((int(_869.x) * _821) + int(gl_VertexIndex)) * _838;\n        int param_3 = _826;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _869.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _905 = int(_383.fa_skin_info.z);\n    if (_905 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _905;\n    int param_1 = int(_383.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1207 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _383, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1207) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, _383, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _130, thread float& raise, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _383, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1006, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1010;\n    if (has_prev)\n    {\n        _1010 = _1006.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1010 = has_prev;\n    }\n    fa_vtime = fa_time_now(_130);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1025 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _130);\n    float2 _1330 = _1025.uv;\n    VertexData param_6 = _1025;\n    vertex0(param_6, raise);\n    _1330 = param_6.uv;\n    float4 _1040 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _130.fa_view_proj * _1040;\n    float4 _1061 = fa_retro_snap(param_7, _130);\n    float2 param_8 = _1330;\n    float4 param_9 = _1061;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _130);\n    fa_pre_depth = -(_130.fa_light_vp * _1040).z;\n    fa_pre_r0 = float3(_130.fa_light_vp[0].x, _130.fa_light_vp[1].x, _130.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_130.fa_light_vp[0].y, _130.fa_light_vp[1].y, _130.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_130.fa_light_vp[0].z, _130.fa_light_vp[1].z, _130.fa_light_vp[2].z);\n    gl_Position = _1061;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1010)\n    {\n        fa_vtime.x = _1006.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, _383, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _130);\n        vertex0(param_16, raise);\n        fa_vel_cur = float3((_1006.fa_vel_vp * _1040).xyw);\n        fa_vel_prev = float3((_1006.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _130 [[buffer(0)]], constant fa_vel_params& _1006 [[buffer(2)]], constant fa_skin& _383 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1, out.fa_inst_v0, out.fa_inst_v1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _383, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1289 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _383);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1289;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _130, raise, fa_pal_tex, fa_pal_smp, _383, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1006, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _62 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_62 >> 16) & 255), float((_62 >> 8) & 255), float(_62 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _184)\n{\n    float3 _126 = cross(model[1].xyz, model[2].xyz);\n    float _131 = (dot(model[0].xyz, _126) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_126 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _131, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _131), texcoord0 * _184.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _184 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _184);\n    vertex0(param_6, raise);\n    out.gl_Position = _184.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_184",
            "msl_buffer_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float4 fa_inst_d0 [[attribute(9)]];\n    float4 fa_inst_d1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _272, thread uint& gl_VertexIndex)\n{\n    int _276 = int(_272.fa_skin_info.y);\n    if (_276 < 0)\n    {\n        return;\n    }\n    int param = _276;\n    float4 _285 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _291 = min(int(_285.x), 64);\n    int _295 = int(_285.y);\n    int _300 = max(int(_285.z), 1);\n    int _304 = int(_285.w);\n    int _307 = _304 & 1;\n    int _308 = 1 + _307;\n    int _312 = _308 + ((_304 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _295)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _352;\n    for (int i = 0; i < _291; i++)\n    {\n        int param_1 = (_276 + 1) + (i >> 1);\n        float4 _347 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _352 = _347.xy;\n        }\n        else\n        {\n            _352 = _347.zw;\n        }\n        int _370 = ((int(_352.x) * _295) + int(gl_VertexIndex)) * _312;\n        int param_2 = _370;\n        int param_3 = _300;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _352.y);\n        if (shading)\n        {\n            if (_307 != 0)\n            {\n                int param_4 = _370 + 1;\n                int param_5 = _300;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _352.y);\n            }\n            if ((_304 & 2) != 0)\n            {\n                int param_6 = _370 + _308;\n                int param_7 = _300;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _352.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _429 = tangent;\n    float3 _431 = _429.xyz + dt;\n    tangent.x = _431.x;\n    tangent.y = _431.y;\n    tangent.z = _431.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _272, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _272, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _207)\n{\n    float3 _149 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _149) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_149 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * _207.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _207 [[buffer(0)]], constant fa_skin& _272 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 p = in.fa_position;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _272, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _207);\n    vertex0(param_9, raise);\n    out.gl_Position = _207.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 208,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _253)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_253.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _283 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _283;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _283 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _283 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _72 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_72 >> 16) & 255), float((_72 >> 8) & 255), float(_72 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _194)\n{\n    float3 _136 = cross(model[1].xyz, model[2].xyz);\n    float _141 = (dot(model[0].xyz, _136) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_136 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _141, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _141), texcoord0 * _194.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _194 [[buffer(0)]], constant fa_skin& _253 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _438 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _253);\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _438;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _194);\n    vertex0(param_9, raise);\n    out.gl_Position = _194.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 208,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float4 fa_inst_d0 [[attribute(11)]];\n    float4 fa_inst_d1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _272)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_272.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _302 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _302;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _302 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _302 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _91 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_91 >> 16) & 255), float((_91 >> 8) & 255), float(_91 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_instance_unpack(thread const float4& fa_d0, thread const float4& fa_d1, thread const float4& fa_d2, thread float& raise, thread float4& tint)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float& raise, thread float4& tint, thread float4& fa_inst_m2, thread float4& fa_inst_d0, thread float4& fa_inst_d1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    float4 param_1 = fa_inst_d0;\n    float4 param_2 = fa_inst_d1;\n    float4 param_3 = float4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3, raise, tint);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _272, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _401 = int(_272.fa_skin_info.y);\n    if (_401 < 0)\n    {\n        return;\n    }\n    int param = _401;\n    float4 _410 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _416 = min(int(_410.x), 64);\n    int _420 = int(_410.y);\n    int _425 = max(int(_410.z), 1);\n    int _429 = int(_410.w);\n    int _432 = _429 & 1;\n    int _433 = 1 + _432;\n    int _437 = _433 + ((_429 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _420)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _477;\n    for (int i = 0; i < _416; i++)\n    {\n        int param_1 = (_401 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _420) + int(gl_VertexIndex)) * _437;\n        int param_2 = _495;\n        int param_3 = _425;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n        if (shading)\n        {\n            if (_432 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _425;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n            if ((_429 & 2) != 0)\n            {\n                int param_6 = _495 + _433;\n                int param_7 = _425;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _272, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _272, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _213)\n{\n    float3 _155 = cross(model[1].xyz, model[2].xyz);\n    float _160 = (dot(model[0].xyz, _155) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_155 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _160, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _160), texcoord0 * _213.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float& raise)\n{\n    v.world_pos.y += raise;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _213 [[buffer(0)]], constant fa_skin& _272 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _649 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _272);\n    float3 p = in.fa_position;\n    float raise;\n    float4 tint;\n    fa_inst_begin(fa_inst_tint, raise, tint, in.fa_inst_m2, in.fa_inst_d0, in.fa_inst_d1);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _272, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _649;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _213);\n    vertex0(param_12, raise);\n    out.gl_Position = _213.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 208,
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
