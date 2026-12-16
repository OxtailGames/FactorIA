{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "4735049bb062cda108f407d64039113bcbd435494fd20e9ba698d3ddf76d1f42",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _4980 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _708, thread float4& gl_FragCoord)\n{\n    float2 _8124;\n    if (_708.fa_retro_b.z > 0.5)\n    {\n        _8124 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8124 = uv;\n    }\n    return _8124;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1646 = _708.fa_cl_info.x < 0.0;\n    bool _1653;\n    if (!_1646)\n    {\n        _1653 = _708.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1653 = _1646;\n    }\n    bool _1661;\n    if (!_1653)\n    {\n        _1661 = _708.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1661 = _1653;\n    }\n    bool _1668;\n    if (!_1661)\n    {\n        _1668 = _708.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1668 = _1661;\n    }\n    bool _1675;\n    if (!_1668)\n    {\n        _1675 = _708.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1675 = _1668;\n    }\n    if (_1675)\n    {\n        return float4(0.0);\n    }\n    float4 _1685 = float4(world_pos, 1.0);\n    float _1691 = dot(_708.fa_cl_vpw, _1685);\n    if (!(_1691 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1713 = float2(dot(_708.fa_cl_vpx, _1685), dot(_708.fa_cl_vpy, _1685)) / float2(_1691);\n    int _1717 = int(_708.fa_cl_grid.x);\n    int _1721 = int(_708.fa_cl_grid.y);\n    int param = (int(_708.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_708.fa_cl_fwd.xyz, world_pos) + _708.fa_cl_fwd.w, _708.fa_cl_grid.w) / _708.fa_cl_grid.w) * _708.fa_cl_grid.z)), 0, int(_708.fa_cl_info.y) - 1) * _1721) + clamp(int(floor(((_1713.y * 0.5) + 0.5) * _708.fa_cl_grid.y)), 0, _1721 - 1)) * _1717)) + clamp(int(floor(((_1713.x * 0.5) + 0.5) * _708.fa_cl_grid.x)), 0, _1717 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1797 = fa_cluster_texel(param, _708, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1797.x), int(_1797.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6909 = dot(_708.fa_ct_fwd.xyz, world_pos) + _708.fa_ct_fwd.w;\n    float _6912 = fwidth(_6909);\n    bool _6915 = _708.fa_ct_b.y > 0.5;\n    bool _6922;\n    if (!_6915)\n    {\n        _6922 = _708.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6922 = _6915;\n    }\n    if (_6922)\n    {\n        fa_rt_slope = fast::min(1.5 * _6912, 0.100000001490116119384765625 * _6909);\n    }\n    fa_cl_ndir = int(_708.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6938 = fa_cluster_lookup(param, _708, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6938.x;\n    fa_cl_local = _6938.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8108 = fa_linear_to_srgb(param);\n        c = _8108;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8116 = fa_srgb_to_linear(param_1);\n            c = _8116;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _591;\n    if (bool(i.front_facing))\n    {\n        _591 = i.world_normal;\n    }\n    else\n    {\n        _591 = -i.world_normal;\n    }\n    float3 _615 = fast::normalize(i.world_tangent.xyz - (_591 * dot(_591, i.world_tangent.xyz)));\n    float3 _642 = fast::normalize(((_615 * m.x) + ((cross(_591, _615) * i.world_tangent.w) * m.y)) + (_591 * m.z));\n    float3 _645;\n    if (bool(i.front_facing))\n    {\n        _645 = _642;\n    }\n    else\n    {\n        _645 = -_642;\n    }\n    return _645;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _708, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_708.fa_env_horizon.w));\n    float param = _708.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8256 = fa_tex_fix(param_2, param_3);\n    float4 _11525 = base_t;\n    _11525.x = _8256.x;\n    _11525.y = _8256.y;\n    _11525.z = _8256.z;\n    base_t = _11525;\n    float4 _8270 = (_11525 * _708.fa_base_color) * i.vertex_color;\n    float3 _11252 = i.world_normal;\n    float2 _11275 = float2(0.0);\n    if (_708.fa_maps.z > 0.5)\n    {\n        float param_4 = _708.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_708.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8305 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8305 * 2.0) - float3(1.0);\n        bool _8312 = _708.fa_layers_f.w > 0.5;\n        bool _8319;\n        if (_8312)\n        {\n            _8319 = _708.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8319 = _8312;\n        }\n        if (_8319)\n        {\n            _11275 = m.xy;\n        }\n        else\n        {\n            float3 _8328 = m;\n            float2 _8330 = _8328.xy * _708.fa_maps.x;\n            float3 _11533 = _8328;\n            _11533.x = _8330.x;\n            _11533.y = _8330.y;\n            m = _11533;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11533;\n            _11252 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_708.fa_env_horizon.w));\n    float param_10 = _708.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8360 = fa_tex_fix(param_12, param_13);\n    float4 _11536 = mrt;\n    _11536.x = _8360.x;\n    _11536.y = _8360.y;\n    _11536.z = _8360.z;\n    mrt = _11536;\n    float4 _8390 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_708.fa_env_horizon.w));\n    float param_14 = _708.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8390.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8401 = fa_tex_fix(param_16, param_17);\n    float param_18 = _708.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_708.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8433 = fa_tex_fix(param_20, param_21);\n    float _11257 = _708.fa_layers_a.x;\n    float _11258 = _708.fa_layers_a.y;\n    float _11261 = _708.fa_layers_a.z;\n    float _11260 = _708.fa_layers_b.w;\n    float _11263 = _708.fa_layers_c.x;\n    if (_708.fa_layers_c.z > 0.5)\n    {\n        if (mod(_708.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11257 *= _8401.y;\n            _11258 *= _8401.z;\n            _11260 *= _8390.w;\n        }\n        if (_708.fa_layers_c.z > 1.5)\n        {\n            _11261 *= mrt.x;\n            _11263 *= mrt.w;\n        }\n    }\n    return Surface{ _8270.xyz, _8270.w, _11252, fast::clamp(_708.fa_pbr.x * _8360.z, 0.0, 1.0), fast::clamp(_708.fa_pbr.y * _8360.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_708.fa_maps.y * (_8401.x - 1.0)), _708.fa_emissive.xyz + (_708.fa_model_emissive.xyz * _8433), _11257, _11258, _708.fa_layers_b.xyz, _11260, _11261, _708.fa_layers_a.w, _11263, _708.fa_layers_c.y, _708.fa_layers_d.xyz, _708.fa_tr_a.x, _708.fa_tr_a.y, _708.fa_tr_b.xyz, _708.fa_tr_a.z, _708.fa_layers_e.x, _708.fa_layers_e.y, _708.fa_layers_e.z, _708.fa_layers_f.xyz, _708.fa_layers_e.w, _11275 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1877 = rect.zw - rect.xy;\n    float2 _1881 = _1877 * atlas;\n    float2 _1885 = ddx * _1881;\n    float2 _1889 = ddy * _1881;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1877)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1885, _1885), dot(_1889, _1889)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1922 = _708.fa_counts.y < 0.5;\n    bool _1929;\n    if (!_1922)\n    {\n        _1929 = _708.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1929 = _1922;\n    }\n    if (_1929)\n    {\n        return;\n    }\n    float3 _1935 = dfdx(world_pos);\n    float3 _1938 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1942 = fa_cluster_texel(param, _708, fa_light_tex, fa_shadow_smp);\n    int _1946 = int(_1942.w);\n    if (_1946 < 1)\n    {\n        return;\n    }\n    int _1956 = int(_708.fa_counts.y + 0.5);\n    int param_1 = _1956;\n    float4 _1960 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1963 = _1960.yz;\n    int _1967 = int(_1960.w);\n    int param_2 = _1956 + 1;\n    float4 _1972 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1973 = _1972.x;\n    int _1979 = int(_708.fa_counts.w + 0.5) - 1;\n    int _1983 = int(_1942.z);\n    float3 _2248;\n    for (int k = 0; k < _1946; k++)\n    {\n        int _1996 = _1983 + k;\n        int param_3 = _1967 + (_1996 >> 2);\n        int _2013 = (_1956 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1996 & 3]) * 7);\n        int param_4 = _2013 + 6;\n        float4 _2018 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2018.w + 0.5) >> _1979) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2013;\n        float4 _2033 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2013 + 1;\n        float4 _2038 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2013 + 2;\n        float4 _2043 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2046 = _2033.xyz;\n        float _2051 = dot(_2046, world_pos) + _2033.w;\n        float3 _2053 = _2038.xyz;\n        float _2058 = dot(_2053, world_pos) + _2038.w;\n        float3 _2060 = _2043.xyz;\n        float _2065 = dot(_2060, world_pos) + _2043.w;\n        bool _2070 = abs(_2051) > 0.5;\n        bool _2078;\n        if (!_2070)\n        {\n            _2078 = abs(_2058) > 0.5;\n        }\n        else\n        {\n            _2078 = _2070;\n        }\n        bool _2086;\n        if (!_2078)\n        {\n            _2086 = abs(_2065) > 0.5;\n        }\n        else\n        {\n            _2086 = _2078;\n        }\n        if (_2086)\n        {\n            continue;\n        }\n        float _2101 = fast::clamp(dot(geo_normal, fast::normalize(_2060)) * _2018.z, 0.0, 1.0);\n        if (_2101 <= 0.0)\n        {\n            continue;\n        }\n        float _2121 = (fast::clamp((0.5 - abs(_2065)) * 10.0, 0.0, 1.0) * _2101) * _2018.x;\n        float2 _2129 = float2(_2051 + 0.5, 0.5 - _2058);\n        float2 _2139 = float2(dot(_2046, _1935), dot(_2053, _1935));\n        float2 _2149 = float2(dot(_2046, _1938), dot(_2053, _1938));\n        int param_8 = _2013 + 5;\n        float4 _2154 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2013 + 3;\n        float4 _2159 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2013 + 4;\n        float4 _2164 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2154.xyz;\n        bool _2174 = _2159.z > _2159.x;\n        if (_2174)\n        {\n            float4 param_11 = _2159;\n            float2 param_12 = _2129;\n            float2 param_13 = _1963;\n            float2 param_14 = _2139;\n            float2 param_15 = _2149;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1973 > 0.5) && (_1973 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2200 = fa_dc_to_linear(param_16);\n                float4 _11352 = tx;\n                _11352.x = _2200.x;\n                _11352.y = _2200.y;\n                _11352.z = _2200.z;\n                tx = _11352;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2121 * tex_a) * _2154.w, 0.0, 1.0)));\n        if (_2164.z > _2164.x)\n        {\n            float4 param_17 = _2164;\n            float2 param_18 = _2129;\n            float2 param_19 = _1963;\n            float2 param_20 = _2139;\n            float2 param_21 = _2149;\n            float4 _2244 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1973 > 1.5)\n            {\n                float3 param_22 = _2244.xyz;\n                float3 _2254 = fa_dc_to_srgb(param_22);\n                _2248 = _2254;\n            }\n            else\n            {\n                _2248 = _2244.xyz;\n            }\n            float3 _2263 = (_2248 * 2.0) - float3(1.0);\n            float2 _2268 = _2263.xy * _2018.y;\n            float3 _2290 = (fast::normalize(_2046) * _2268.x) + (fast::normalize(_2053) * _2268.y);\n            float3 _2293 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2293, fast::normalize((_2293 * fast::max(_2263.z, 0.0500000007450580596923828125)) + (_2290 - (_2293 * dot(_2293, _2290)))), float3(fast::clamp(_2121 * (_2174 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8762 = ix < org.x;\n    bool _8771;\n    if (!_8762)\n    {\n        _8771 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8771 = _8762;\n    }\n    bool _8779;\n    if (!_8771)\n    {\n        _8779 = iz < org.y;\n    }\n    else\n    {\n        _8779 = _8771;\n    }\n    bool _8788;\n    if (!_8779)\n    {\n        _8788 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8788 = _8779;\n    }\n    if (_8788)\n    {\n        return 0.0;\n    }\n    int _8798 = ((ix & 31) * 32) + (iz & 31);\n    int _8803 = base + (_8798 >> 2);\n    float4 _8814 = fa_light_tex.read(uint2(int2(_8803 & 1023, _8803 >> 10)), 0);\n    int _8817 = _8798 & 3;\n    float _8821;\n    if (_8817 == 0)\n    {\n        _8821 = _8814.x;\n    }\n    else\n    {\n        float _8829;\n        if (_8817 == 1)\n        {\n            _8829 = _8814.y;\n        }\n        else\n        {\n            float _8837;\n            if (_8817 == 2)\n            {\n                _8837 = _8814.z;\n            }\n            else\n            {\n                _8837 = _8814.w;\n            }\n            _8829 = _8837;\n        }\n        _8821 = _8829;\n    }\n    return float(y < (_8821 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_708.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8867 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8872 = _8867.xz - float2(0.5);\n    float2 _8875 = floor(_8872);\n    float2 _8879 = _8872 - _8875;\n    int _8883 = int(_8875.x);\n    int _8887 = int(_8875.y);\n    int _8891 = int(_708.fa_weather3.x);\n    int2 _8899 = int2(int(_708.fa_weather3.y), int(_708.fa_weather3.z));\n    int param = _8883;\n    int param_1 = _8887;\n    float _8907 = _8867.y;\n    float param_2 = _8907;\n    int param_3 = _8891;\n    int2 param_4 = _8899;\n    int _8915 = _8883 + 1;\n    int param_5 = _8915;\n    int param_6 = _8887;\n    float param_7 = _8907;\n    int param_8 = _8891;\n    int2 param_9 = _8899;\n    int _8929 = _8887 + 1;\n    int param_10 = _8883;\n    int param_11 = _8929;\n    float param_12 = _8907;\n    int param_13 = _8891;\n    int2 param_14 = _8899;\n    int param_15 = _8915;\n    int param_16 = _8929;\n    float param_17 = _8907;\n    int param_18 = _8891;\n    int2 param_19 = _8899;\n    float _8959 = _8879.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _8959), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _8959), _8879.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _708)\n{\n    return _708.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8549 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8559 = _8549 + float3(dot(_8549, _8549.yzx + float3(33.3300018310546875)));\n    return fract((_8559.x + _8559.y) * _8559.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8573 = floor(p);\n    float2 _8576 = fract(p);\n    float2 _8584 = (_8576 * _8576) * (float2(3.0) - (_8576 * 2.0));\n    float2 _8589 = mod(_8573, float2(period));\n    float2 _8596 = mod(_8573 + float2(1.0), float2(period));\n    float2 param = _8589;\n    float2 param_1 = float2(_8596.x, _8589.y);\n    float _8608 = _8584.x;\n    float2 param_2 = float2(_8589.x, _8596.y);\n    float2 param_3 = _8596;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8608), mix(fa_hash21(param_2), fa_hash21(param_3), _8608), _8584.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _708)\n{\n    float _8651 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8651 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8659 = xz * 3.0;\n    float2 _8665 = mod(floor(_8659), float2(3840.0));\n    float2 param = _8665 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8683 = fract(_8659) - float2(0.5);\n    float2 param_1 = _8665 + float2(3.0);\n    float2 param_2 = _8665 + float2(29.0);\n    float2 _8701 = _8683 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8665 + float2(17.0);\n    float _8713 = fract((_708.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8716 = length(_8701);\n    float _8721 = _8716 - (_8713 * 0.3499999940395355224609375);\n    return (_8701 / float2(fast::max(_8716, 9.9999997473787516355514526367188e-05))) * ((sin(_8721 * 70.0) * (((1.0 - _8713) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8721)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8683.x), abs(_8683.y))))) * _8651);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _8975 = fast::clamp(_708.fa_weather.x, 0.0, 1.0);\n    float wet = _8975;\n    float _8979 = fast::clamp(_708.fa_weather.y, 0.0, 1.0);\n    float snow = _8979;\n    float _8983 = fast::clamp(_708.fa_weather.w, 0.0, 1.0);\n    float pud = _8983;\n    if (((_8975 <= 0.0) && (_8979 <= 0.0)) && (_8983 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9001 = 1.0 - fa_shelter(param, _708, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9003 = wet;\n    float _9004 = _9003 * _9001;\n    wet = _9004;\n    float _9006 = snow;\n    float _9007 = _9006 * _9001;\n    snow = _9007;\n    float _9009 = pud;\n    float _9010 = _9009 * _9001;\n    pud = _9010;\n    if (((_9004 <= 0.0) && (_9007 <= 0.0)) && (_9010 <= 0.0))\n    {\n        return;\n    }\n    float3 _9025 = s.normal;\n    float _9029 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9025).y);\n    float _9032 = s.metallic;\n    float _9034 = 1.0 - fast::clamp(_9032, 0.0, 1.0);\n    float _9038 = 1.0 - _9029;\n    float _9039 = wet * _9038;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9039) * _9034));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9039);\n    float _9062 = (0.300000011920928955078125 * _9039) * _9034;\n    if (_9062 > s.clearcoat)\n    {\n        s.clearcoat = _9062;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9075;\n    if (pud > 0.0)\n    {\n        _9075 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9075 = 0.0;\n    }\n    if (_9075 > 0.0)\n    {\n        float2 _9093 = fa_world_pos.xz + fa_weather_origin(_708);\n        float2 param_1 = _9093 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9093 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9126 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9075) * _9038;\n        if (_9126 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9126));\n            float _9141 = fast::clamp(_708.fa_weather2.x, 0.0, 1.0);\n            if (_9141 > 0.0)\n            {\n                float2 param_5 = _9093;\n                float param_6 = _9141;\n                float param_7 = fa_footprint;\n                float2 _9153 = fa_ripples(param_5, param_6, param_7, _708);\n                n += (float3(_9153.x, 0.0, _9153.y) * _9126);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9126));\n            s.metallic *= (1.0 - _9126);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9126);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9126);\n            s.clearcoat = fast::max(s.clearcoat, _9126);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_708.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9029 * 0.949999988079071044921875));\n    s.metallic *= _9038;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9029);\n    s.clearcoat *= _9038;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4905 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4913 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4916 = int(_4905);\n    int _4919 = int(_4913);\n    float _4929 = _4913 - float(_4919);\n    int _4984 = (_4916 * 9) + _4919;\n    int _5004 = ((_4916 + 1) * 9) + _4919;\n    return mix(mix(_4980[_4984], _4980[_4984 + 1], _4929), mix(_4980[_5004], _4980[_5004 + 1], _4929), _4905 - float(_4916));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11161 = false;\n    float _11162 = 1.0;\n    float _11163 = 1.0;\n    float _11164 = 1.0;\n    float _11165 = 0.0;\n    float _11166 = 0.0;\n    float _11167 = 0.0;\n    float _11168 = 0.0;\n    float _11170 = 1.0;\n    bool _11171 = false;\n    float3 _11172 = float3(0.0);\n    float _11173 = 1.0;\n    float _11174 = 1.0;\n    float _11175 = 1.0;\n    float _11176 = 0.0;\n    float _11177 = 0.0;\n    float3 _11178 = float3(1.0, 0.0, 0.0);\n    float3 _11179 = float3(0.0, 0.0, 1.0);\n    float _11180 = 1.0;\n    float _11181 = 1.0;\n    bool _11182 = false;\n    float _11183 = 0.0;\n    float3 _11184 = float3(1.0, 0.0, 0.0);\n    float _11185 = 0.0;\n    float _11186 = 0.0;\n    float3 _11187 = float3(1.0);\n    float _11188 = 0.0;\n    float _5064 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5068 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5073 = (_5064 != 1.0) || (_5068 != 1.5);\n    bool _5082;\n    if (!_5073)\n    {\n        _5082 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5082 = _5073;\n    }\n    if (_5082)\n    {\n        float _5090 = (_5068 - 1.0) / (_5068 + 1.0);\n        f0 = mix(fast::min(float3(_5090 * _5090) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5064, s.albedo, float3(metallic));\n        _11162 = mix(_5064, 1.0, metallic);\n        _11161 = true;\n    }\n    float _5117 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5117 > 0.0)\n    {\n        float _5125 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11165 = _5117;\n        _11166 = _5125;\n        float _5132 = _5125 * _5125;\n        _11167 = _5132;\n        _11168 = _5132 * _5132;\n        float _5144 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11170 = _5144;\n        _11163 = 1.0 - (_5117 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5144, 0.0, 1.0), 5.0))));\n        _11161 = true;\n    }\n    float3 _5163 = fast::max(s.sheen_color, float3(0.0));\n    float _5172 = fast::max(_5163.x, fast::max(_5163.y, _5163.z));\n    if (_5172 > 0.0)\n    {\n        float _5180 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11171 = true;\n        _11172 = _5163;\n        _11173 = _5180;\n        _11174 = _5180 * _5180;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5180;\n        float _5197 = fa_sheen_albedo(param, param_1);\n        _11176 = _5197;\n        _11175 = 1.0 - fast::min(_5172 * _5197, 1.0);\n        _11161 = true;\n    }\n    _11164 = _11163 * _11175;\n    float _5216 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5216 != 0.0)\n    {\n        float3 _5231 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5231;\n        if (dot(_5231, _5231) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5247 = t;\n        float3 _5248 = fast::normalize(_5247);\n        t = _5248;\n        float3 _5273 = fast::normalize((_5248 * cos(s.anisotropy_rotation)) + ((cross(n, _5248) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11178 = _5273;\n        _11179 = cross(n, _5273);\n        float _5283 = roughness * roughness;\n        float _5289 = mix(_5283, 1.0, _5216 * _5216);\n        bool _5291 = _5216 > 0.0;\n        _11180 = _5291 ? _5289 : _5283;\n        _11181 = _5291 ? _5283 : _5289;\n        _11177 = _5216;\n        _11161 = true;\n    }\n    float _5308 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5308 > 0.0)\n    {\n        float3 _5323 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5323;\n        if (dot(_5323, _5323) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5338 = t_1;\n        float3 _5339 = fast::normalize(_5338);\n        t_1 = _5339;\n        float3 _5348 = cross(n, _5339) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11184 = fast::normalize((t_1 * s.hair_flow.x) + (_5348 * s.hair_flow.y));\n        }\n        else\n        {\n            _11184 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5348 * sin(s.anisotropy_rotation)));\n        }\n        _11182 = true;\n        _11183 = _5308;\n        _11185 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11186 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11187 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11188 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5308;\n        _11161 = true;\n    }\n    return FaLayers{ short(_11161), _11162, _11163, _11164, _11165, _11166, _11167, _11168, i.world_normal, _11170, short(_11171), _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, short(_11182), _11183, _11184, _11185, _11186, _11187, _11188 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _708, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_708.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4060 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4060;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _708)\n{\n    return 1.0 + (3.0 * fast::clamp(_708.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _708, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4716 = (1.0 - _708.fa_rpa_tile.w) - _708.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4721 = _708.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4716 > 0.0005000000237487256526947021484375)\n    {\n        if (_4721)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _708.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _708, fa_env_smp, fa_probe_atlas) * _4716;\n            }\n        }\n        else\n        {\n            amb = _708.fa_ambient.xyz * _4716;\n        }\n    }\n    bool _4772 = _708.fa_rpa_tile.w > 0.0;\n    if (_4772)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _708.fa_rpa_tile.xy;\n            float param_4 = _708.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _708, fa_env_smp, fa_probe_atlas) * _708.fa_rpa_tile.w);\n        }\n    }\n    bool _4803 = _708.fa_rpb_tile.w > 0.0;\n    if (_4803)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _708.fa_rpb_tile.xy;\n            float param_7 = _708.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _708, fa_env_smp, fa_probe_atlas) * _708.fa_rpb_tile.w);\n        }\n    }\n    if ((_4721 || _4772) || _4803)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_708);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4080 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4083 = _4080.x;\n    float _4085 = _4080.z;\n    float2 e = float2(_4083, _4085);\n    if (_4080.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4085)) * ((_4083 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4083)) * ((_4085 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9242 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9247 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9252 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9257 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9260 = _9257.z < 0.5;\n    bool _9268;\n    if (!_9260)\n    {\n        _9268 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9268 = _9260;\n    }\n    if (_9268)\n    {\n        return float3(0.0);\n    }\n    float _9275 = fast::max(_9242.w, 9.9999997473787516355514526367188e-05);\n    float3 _9278 = _9247.xyz;\n    float3 _9282 = _9242.xyz;\n    float3 _9286 = (fa_world_pos - _9282) / float3(_9275);\n    float3 _9295 = fast::min(_9286 + float3(0.5), (_9278 - float3(0.5)) - _9286);\n    float _9304 = fast::min(_9295.x, fast::min(_9295.y, _9295.z));\n    if (!(_9304 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9319 = _9278 - float3(1.0);\n    float3 _9320 = fast::clamp(_9286, float3(0.0), _9319);\n    float3 _9328 = fast::min(floor(_9320), fast::max(_9278 - float3(2.0), float3(0.0)));\n    float3 _9332 = _9320 - _9328;\n    float3 _9343 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9275));\n    int _9348 = int(_9252.y + 0.5);\n    float _9353 = 0.3257350027561187744140625 * n.y;\n    float _9357 = 0.3257350027561187744140625 * n.z;\n    float _9361 = 0.3257350027561187744140625 * n.x;\n    float _9368 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9375 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9384 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9391 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9404 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9411 = 8 + int(_9257.w);\n    float _9438;\n    float _9451;\n    float _9465;\n    for (int k = 0; k < _9411; k++)\n    {\n        float _9424 = float(k & 1);\n        float _9428 = float((k >> 1) & 1);\n        float _9432 = float((k >> 2) & 1);\n        if (_9424 > 0.5)\n        {\n            _9438 = _9332.x;\n        }\n        else\n        {\n            _9438 = 1.0 - _9332.x;\n        }\n        if (_9428 > 0.5)\n        {\n            _9451 = _9332.y;\n        }\n        else\n        {\n            _9451 = 1.0 - _9332.y;\n        }\n        if (_9432 > 0.5)\n        {\n            _9465 = _9332.z;\n        }\n        else\n        {\n            _9465 = 1.0 - _9332.z;\n        }\n        float _9475 = (_9438 * _9451) * _9465;\n        if (!(_9475 > 0.0))\n        {\n            continue;\n        }\n        float3 _9488 = fast::min(_9328 + float3(_9424, _9428, _9432), _9319);\n        int _9508 = int(((_9252.x + _9488.x) + (_9247.x * (_9488.y + (_9247.y * _9488.z)))) + 0.5);\n        float2 _9523 = float2(float(_9508 % _9348) * 10.0, 1024.0 + (float(_9508 / _9348) * 11.0));\n        float2 param_4 = _9523 + float2(9.5, 10.5);\n        float4 _9531 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9534 = _9531.y < 0.5;\n        bool _9543;\n        if (!_9534)\n        {\n            _9543 = _9531.x > _9257.y;\n        }\n        else\n        {\n            _9543 = _9534;\n        }\n        if (_9543)\n        {\n            continue;\n        }\n        float3 _9555 = _9343 - (_9282 + (_9488 * _9275));\n        float _9558 = length(_9555);\n        float3 _9564 = _9555 / float3(fast::max(_9558, 9.9999997473787516355514526367188e-05));\n        float _9574 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9564, n) + 1.0) * 0.5);\n        float w = _9475 * (_9574 * _9574);\n        float3 param_5 = _9564;\n        float2 param_6 = (_9523 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9593 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9600 = _9558 / fast::max(_9252.z, 9.9999997473787516355514526367188e-05);\n        float _9603 = _9593.x;\n        if (_9600 > _9603)\n        {\n            float _9616 = fast::max(_9593.y - (_9603 * _9603), 0.0);\n            float _9621 = _9600 - _9603;\n            float _9630 = _9616 / fast::max(_9616 + (_9621 * _9621), 9.9999999600419720025001879548654e-13);\n            w *= ((_9630 * _9630) * _9630);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9523 + float2(0.5, 10.5);\n        float2 param_8 = _9523 + float2(1.5, 10.5);\n        float2 param_9 = _9523 + float2(2.5, 10.5);\n        float2 param_10 = _9523 + float2(3.5, 10.5);\n        float2 param_11 = _9523 + float2(4.5, 10.5);\n        float2 param_12 = _9523 + float2(5.5, 10.5);\n        float2 param_13 = _9523 + float2(6.5, 10.5);\n        float2 param_14 = _9523 + float2(7.5, 10.5);\n        float2 param_15 = _9523 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9353)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9357)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9361)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9368)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9375)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9384)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9391)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9404)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9304 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9754;\n    if (_708.fa_gi.z > 0.5)\n    {\n        _9754 = _9257.x;\n    }\n    else\n    {\n        _9754 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9252.w * _9754);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _9778 = fast::normalize(_708.fa_camera_pos.xyz - fa_world_pos);\n    int _9783 = int(_708.fa_gi.x + 0.5);\n    int _9788 = int(_708.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9788) && (k < 8); k++)\n    {\n        int param = _9783 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9778;\n        float3 _9813 = fa_gi_grid(param, param_1, param_2, param_3, _708, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9818 = param_3 * left;\n        acc += (_9813 * _9818);\n        left -= _9818;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_708.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9847 = fa_gi_light(param, param_1, _708, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9847;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _708, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_708.fa_gi_px.x > 0.5)\n    {\n        float4 _9889 = float4(fa_world_pos, 1.0);\n        float2 _9908 = float2(dot(_708.fa_ct_vpx, _9889), dot(_708.fa_ct_vpy, _9889)) / float2(fast::max(dot(_708.fa_ct_vpw, _9889), 9.9999997473787516355514526367188e-05));\n        float _9917;\n        if (_708.fa_ct_a.y > 0.5)\n        {\n            _9917 = (_9908.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9917 = 0.5 - (_9908.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_9908.x * 0.5) + 0.5, _9917) * _708.fa_ct_a.zw), int2(0), int2(_708.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_708.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _708.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _708, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_708.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _708, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_708.fa_cl_info.x) + int(_708.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _708, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _708)\n{\n    return li * ((_708.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _708) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6879;\n    if (fa_lm.z > 0.5)\n    {\n        _6879 = 0.0;\n    }\n    else\n    {\n        _6879 = 1.0 - fast::clamp(_708.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6890 = _6879 < 1.0;\n    bool _6896;\n    if (_6890)\n    {\n        int param = li;\n        _6896 = fa_light_baked(param, _708, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6896 = _6890;\n    }\n    return _6896 ? _6879 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _708) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _895 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _908 = (c - (ru * hx)) - p;\n        float3 _914 = ru * (2.0 * hx);\n        float _920 = fast::max(dot(_914, _914), 9.9999999392252902907785028219223e-09);\n        float _924 = dot(_908, _914);\n        float t = fast::clamp((-_924) / _920, 0.0, 1.0);\n        if (_895)\n        {\n            float _939 = dot(r, _914);\n            float _945 = _920 - (_939 * _939);\n            if (abs(_945) > (9.9999997473787516355514526367188e-06 * _920))\n            {\n                t = fast::clamp(((dot(r, _908) * _939) - _924) / _945, 0.0, 1.0);\n            }\n        }\n        return (p + _908) + (_914 * t);\n    }\n    float3 q = p;\n    float _977 = dot(r, axis);\n    bool _985;\n    if (_895)\n    {\n        _985 = abs(_977) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _985 = _895;\n    }\n    if (_985)\n    {\n        float _995 = dot(c - p, axis) / _977;\n        if (_995 > 0.0)\n        {\n            q = p + (r * _995);\n        }\n    }\n    float3 _1008 = q - c;\n    float2 xy = float2(dot(_1008, ru), dot(_1008, uu));\n    if (shape > 0.5)\n    {\n        float _1023 = length(xy);\n        if (_1023 > hx)\n        {\n            xy *= (hx / _1023);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _657 = abs(d);\n    float _659 = _657.x;\n    float _661 = _657.y;\n    bool _662 = _659 >= _661;\n    bool _670;\n    if (_662)\n    {\n        _670 = _659 >= _657.z;\n    }\n    else\n    {\n        _670 = _662;\n    }\n    int _671;\n    if (_670)\n    {\n        _671 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _685;\n        if (_661 >= _657.z)\n        {\n            _685 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _685 = (d.z > 0.0) ? 4 : 5;\n        }\n        _671 = _685;\n    }\n    return _671;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _815 = dot(d, right);\n    float _819 = dot(d, up);\n    float _830;\n    if (((_815 * _815) + (_819 * _819)) > 1.0000000133514319600180897396058e-10)\n    {\n        _830 = precise::atan2(_819, _815) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _830 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_830 - floor(_830)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1061 = fa_light_base(param, _708);\n    bool _1065 = _708.fa_ambient.w > 4.5;\n    int param_1 = _1061;\n    float4 _1069 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1061 + 1;\n    float4 _1074 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1077 = _1074.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1089 = _1065 && (_1077 > 2.5);\n    fa_light_is_area = _1089;\n    bool _1091 = _1077 < 0.5;\n    float3 l;\n    if (_1091)\n    {\n        l = fast::normalize(_1069.xyz);\n        if (_1065)\n        {\n            int param_3 = _1061 + 6;\n            float4 _1105 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1105.z > 0.5)\n            {\n                int param_4 = _1061 + 4;\n                float4 _1115 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1061 + 5;\n                float4 _1120 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1105.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1115.xyz) * _1115.w, (-dot(world_pos, _1120.xyz)) * _1120.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1150 = _1069.xyz;\n        float3 _1152 = _1150 - world_pos;\n        float3 to_light = _1152;\n        float _1155 = length(_1152);\n        float reach = _1155;\n        bool front = true;\n        if (_1089)\n        {\n            int param_8 = _1061 + 7;\n            reach = fast::max(_1155 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1061 + 4;\n            float4 _1179 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1061 + 5;\n            float4 _1184 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1061 + 6;\n            float4 _1189 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1190 = _1189.w;\n            int param_12 = _1061 + 2;\n            float3 _1197 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1199 = _1190 > 1.5;\n            bool _1207;\n            if (!_1199)\n            {\n                _1207 = dot(_1197, to_light) < 0.0;\n            }\n            else\n            {\n                _1207 = _1199;\n            }\n            front = _1207;\n            float3 r = float3(0.0);\n            float3 _1216 = _708.fa_camera_pos.xyz - world_pos;\n            bool _1220 = dot(n, n) > 0.5;\n            bool _1228;\n            if (_1220)\n            {\n                _1228 = dot(_1216, _1216) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1228 = _1220;\n            }\n            if (_1228)\n            {\n                r = reflect(-fast::normalize(_1216), fast::normalize(n));\n            }\n            float3 param_13 = _1150;\n            float3 param_14 = _1197;\n            float3 param_15 = _1179.xyz;\n            float3 param_16 = _1184.xyz;\n            float param_17 = _1179.w;\n            float param_18 = _1184.w;\n            float param_19 = _1190;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1264 = length(to_light);\n        dist = _1264;\n        l = to_light / float3(fast::max(_1264, 9.9999997473787516355514526367188e-05));\n        float _1278 = reach / fast::max(_1069.w, 0.001000000047497451305389404296875);\n        float _1284 = fast::clamp(1.0 - (_1278 * _1278), 0.0, 1.0);\n        float _1286;\n        if (front)\n        {\n            _1286 = _1284 * _1284;\n        }\n        else\n        {\n            _1286 = 0.0;\n        }\n        atten = _1286;\n        bool _1297 = _1077 < 2.5;\n        if ((_1077 > 1.5) && _1297)\n        {\n            int param_22 = _1061 + 2;\n            float4 _1305 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1315 = _1305.w;\n            int param_23 = _1061 + 3;\n            float4 _1320 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1321 = _1320.x;\n            float cos_inner = _1321;\n            if (_1321 > 1.5)\n            {\n                cos_inner = mix(_1315, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1315, cos_inner, dot(-l, fast::normalize(_1305.xyz)));\n        }\n        if (_1065 && (_1077 < 1.5))\n        {\n            int param_24 = _1061 + 6;\n            float4 _1345 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1345.z > 0.5)\n            {\n                float3 _1353 = -to_light;\n                int param_25 = _1061 + 4;\n                int param_26 = _1061 + 5;\n                float3 _1367 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1371 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1380 = float3(dot(_1353, _1367), dot(_1353, _1371), dot(_1353, cross(_1367, _1371)));\n                float3 param_27 = _1380;\n                int _1384 = fa_cube_face(param_27);\n                int param_28 = _1384;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1411 = float2(dot(_1380, cross(param_29, param_30)), dot(_1380, param_30)) / float2(fast::max(dot(_1380, param_29), 9.9999997473787516355514526367188e-05));\n                int _1415 = _1384 / 3;\n                float2 param_31 = _1345.xy + (float2(float(_1384 - (_1415 * 3)), float(_1415)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1411.x), 0.5 - (0.5 * _1411.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1061 + 7;\n            float4 _1445 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1445.z > 0.5)\n            {\n                int param_34 = _1061 + 2;\n                int param_35 = _1061 + 4;\n                int param_36 = _1061 + 5;\n                float2 param_37 = _1445.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1065 && _1297)\n            {\n                int param_42 = _1061 + 6;\n                float4 _1492 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1061 + 7;\n                float4 _1497 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1500 = _1492.z > 0.5;\n                bool _1507;\n                if (!_1500)\n                {\n                    _1507 = _1497.z > 0.5;\n                }\n                else\n                {\n                    _1507 = _1500;\n                }\n                if (_1507)\n                {\n                    int param_44 = _1061 + 2;\n                    float4 _1514 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1518 = fast::normalize(_1514.xyz);\n                    int param_45 = _1061 + 4;\n                    float4 _1523 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1061 + 5;\n                    float4 _1528 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1500)\n                    {\n                        float3 _1536 = -to_light;\n                        float _1543 = _1514.w;\n                        float _1559 = 0.5 / fast::max(dot(_1536, _1518) * (sqrt(fast::max(1.0 - (_1543 * _1543), 0.0)) / fast::max(_1543, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1492.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1536, _1523.xyz) * _1559), 0.5 - (dot(_1536, _1528.xyz) * _1559));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1497.z > 0.5)\n                    {\n                        float2 param_49 = _1497.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1518;\n                        float3 param_52 = _1523.xyz;\n                        float3 param_53 = _1528.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11149 = _1074.xyz * atten;\n    if (_1065)\n    {\n        _11149 *= fa_light_tint;\n    }\n    int _1628;\n    if (_1091)\n    {\n        _1628 = 0;\n    }\n    else\n    {\n        _1628 = ((_1077 > 1.5) && (_1077 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11149, atten, 1.0, dist, _1628 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2370)\n{\n    float _2360;\n    if (i == 0)\n    {\n        _2360 = _2370.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2376;\n        if (i == 1)\n        {\n            _2376 = _2370.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2384;\n            if (i == 2)\n            {\n                _2384 = _2370.fa_shadow_split.z;\n            }\n            else\n            {\n                _2384 = _2370.fa_shadow_split.w;\n            }\n            _2376 = _2384;\n        }\n        _2360 = _2376;\n    }\n    return _2360;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2417 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2421;\n    if (conv.x < 0.5)\n    {\n        _2421 = _2417;\n    }\n    else\n    {\n        _2421 = (conv.y * conv.z) / (conv.z - (_2417 * (conv.z - conv.y)));\n    }\n    return _2421;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2370, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2467 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2473 = float2(cos(_2467), sin(_2467));\n    float2 dir = _2473;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2482;\n        if (k < 0.0)\n        {\n            _2482 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2482 = k;\n        }\n        float _2501 = fast::clamp((_2482 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2520 = sqrt((float(i) + 0.5) * 0.0625) * _2501;\n            float2 param_3 = uv + (dir * (_2370.fa_shadow_bias.zw * _2520));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2534 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2534 < (zr - (_2520 * plane)))\n            {\n                sum += _2534;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2562 = sum / cnt;\n        float _2572;\n        if (k < 0.0)\n        {\n            _2572 = (-k) / fast::max(_2562, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2572 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2562, 0.0) * unit) * _2572) / texel_m, 1.5, 16.0);\n        dir = _2473;\n    }\n    float lit = 0.0;\n    int _2598 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2598; i_1++)\n    {\n        float _2617 = sqrt((float(i_1) + 0.5) / float(_2598)) * radius;\n        float2 param_7 = uv + (dir * (_2370.fa_shadow_bias.zw * _2617));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2617 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2598);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2370, texture2d<float> fa_shadow_tex)\n{\n    float _2663 = fast::max(_2370.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2668 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2674 = sqrt(1.0 - (_2668 * _2668));\n    float _2682 = fast::min(_2674 / fast::max(_2668, 0.20000000298023223876953125), 4.0);\n    float _2687;\n    if (_2370.fa_shadow_bias.y > 0.0)\n    {\n        _2687 = _2370.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2687 = 1.5 * _2370.fa_shadow_info[ci].x;\n    }\n    float4 _2712 = _2370.fa_shadow_mat[ci] * float4(world + (n * (_2687 * _2674)), 1.0);\n    float _2719 = _2712.x;\n    bool _2722 = _2719 < _2370.fa_shadow_rect[ci].x;\n    bool _2731;\n    if (!_2722)\n    {\n        _2731 = _2719 > _2370.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2731 = _2722;\n    }\n    bool _2740;\n    if (!_2731)\n    {\n        _2740 = _2712.y < _2370.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2740 = _2731;\n    }\n    bool _2749;\n    if (!_2740)\n    {\n        _2749 = _2712.y > _2370.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2749 = _2740;\n    }\n    bool _2756;\n    if (!_2749)\n    {\n        _2756 = _2712.z > 1.0;\n    }\n    else\n    {\n        _2756 = _2749;\n    }\n    if (_2756)\n    {\n        return -1.0;\n    }\n    float _2764;\n    if (_2370.fa_shadow_bias.x > 0.0)\n    {\n        _2764 = _2370.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2764 = 1.5 * _2370.fa_shadow_info[ci].x;\n    }\n    float2 param = _2712.xy;\n    float4 param_1 = _2370.fa_shadow_rect[ci];\n    float param_2 = _2712.z - ((_2764 * (1.0 + (0.5 * _2682))) / _2663);\n    float param_3 = _2370.fa_shadow_info[ci].x;\n    float param_4 = _2663;\n    float param_5 = _2663 * 0.25;\n    float param_6 = ((_2370.fa_shadow_info[ci].x * fast::min(_2682, 3.0)) * 0.5) / _2663;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2370.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2370.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2370, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _708, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2370, texture2d<float> fa_shadow_tex)\n{\n    if (_708.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3142 = int(_2370.fa_shadow_cfg.x + 0.5);\n    if (_3142 < 1)\n    {\n        return 1.0;\n    }\n    float _3157 = dot(world - _2370.fa_shadow_eye.xyz, _2370.fa_shadow_fwd.xyz);\n    int param = _3142 - 1;\n    if (_3157 > fa_shadow_split_at(param, _2370))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3169 = _3142 > 1;\n    bool _3176;\n    if (_3169)\n    {\n        _3176 = _3157 > _2370.fa_shadow_split.x;\n    }\n    else\n    {\n        _3176 = _3169;\n    }\n    if (_3176)\n    {\n        ci = 1;\n    }\n    bool _3180 = _3142 > 2;\n    bool _3187;\n    if (_3180)\n    {\n        _3187 = _3157 > _2370.fa_shadow_split.y;\n    }\n    else\n    {\n        _3187 = _3180;\n    }\n    if (_3187)\n    {\n        ci = 2;\n    }\n    bool _3191 = _3142 > 3;\n    bool _3198;\n    if (_3191)\n    {\n        _3198 = _3157 > _2370.fa_shadow_split.z;\n    }\n    else\n    {\n        _3198 = _3191;\n    }\n    if (_3198)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3209 = min(_3142, 4);\n    float _3250;\n    for (int c = ci; c < _3209; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3229 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2370, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3229;\n            break;\n        }\n        if (_3229 < 0.0)\n        {\n            continue;\n        }\n        s = _3229;\n        ci = c;\n        if (_2370.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3250 = fa_shadow_split_at(param_5, _2370);\n            }\n            else\n            {\n                _3250 = _2370.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3269 = _2370.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2370) - _3250, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3157 - (fa_shadow_split_at(param_7, _2370) - _3269)) / _3269, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3301;\n        if ((ci + 1) < _3142)\n        {\n            _3301 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3301 = 1.0;\n        }\n        s = mix(s, _3301, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _708, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2370, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3409 = _708.fa_ct_b.y > 0.5;\n    bool _3415;\n    if (_3409)\n    {\n        _3415 = _708.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3415 = _3409;\n    }\n    if (_3415)\n    {\n        float _3429 = dot(_708.fa_ct_fwd.xyz, fa_world_pos) + _708.fa_ct_fwd.w;\n        float4 _3437 = float4(fa_world_pos, 1.0);\n        float _3443 = dot(_708.fa_ct_vpw, _3437);\n        if (_3443 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3462 = float2(dot(_708.fa_ct_vpx, _3437), dot(_708.fa_ct_vpy, _3437)) / float2(_3443);\n            float _3467 = (_3462.x * 0.5) + 0.5;\n            float _3471;\n            if (_708.fa_ct_a.y > 0.5)\n            {\n                _3471 = (_3462.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3471 = 0.5 - (_3462.y * 0.5);\n            }\n            bool _3487 = _3467 >= 0.0;\n            bool _3493;\n            if (_3487)\n            {\n                _3493 = _3467 < 1.0;\n            }\n            else\n            {\n                _3493 = _3487;\n            }\n            bool _3499;\n            if (_3493)\n            {\n                _3499 = _3471 >= 0.0;\n            }\n            else\n            {\n                _3499 = _3493;\n            }\n            bool _3505;\n            if (_3499)\n            {\n                _3505 = _3471 < 1.0;\n            }\n            else\n            {\n                _3505 = _3499;\n            }\n            if (_3505)\n            {\n                float4 _3530 = fa_screen_tex.read(uint2(clamp(int2(float2(_3467, _3471) * _708.fa_ct_a.zw), int2(0), int2(_708.fa_ct_a.zw) - int2(1))), 0);\n                bool _3533 = _3530.w > 0.5;\n                bool _3549;\n                if (_3533)\n                {\n                    _3549 = abs(_3429 - _3530.x) <= (((0.00200000009499490261077880859375 * _3429) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3549 = _3533;\n                }\n                if (_3549)\n                {\n                    rt_hit = true;\n                    rt_vis = _3530.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3556 = !rt_hit;\n    bool _3563;\n    if (!_3556)\n    {\n        _3563 = _708.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3563 = _3556;\n    }\n    if (_3563)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _708, fa_shadow_smp, gl_FragCoord, _2370, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3579;\n        if (_708.fa_ct_b.z > 0.5)\n        {\n            _3579 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3579 = rt_vis;\n        }\n        return _3579;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3602 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3605 = _3602.w > 0.5;\n    bool _3615;\n    if (_3605)\n    {\n        _3615 = abs(d - _3602.x) <= tol;\n    }\n    else\n    {\n        _3615 = _3605;\n    }\n    if (_3615)\n    {\n        best = fast::min(best, mod(floor(_3602.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2370, texture2d<float> fa_shadow_tex)\n{\n    bool _2822 = _708.fa_pbr.z < 0.5;\n    bool _2829;\n    if (!_2822)\n    {\n        _2829 = _2370.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2829 = _2822;\n    }\n    if (_2829)\n    {\n        return 1.0;\n    }\n    int param = (int(_2370.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2842 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2843 = _2842.x;\n    if (_2843 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2852 = int(_2843 + 0.5);\n    int param_1 = _2852;\n    float4 _2856 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2852 + 1;\n    float4 _2861 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2864 = _2856.y;\n    if (_2864 > 0.0)\n    {\n        float _2881 = 1.0 - smoothstep(0.75 * _2864, _2864, length(world - _2370.fa_shadow_eye.xyz));\n        fade = _2881;\n        if (_2881 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2856.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2905 = (_2852 + 2) + (face * 6);\n    int param_4 = _2905;\n    int param_5 = _2905 + 1;\n    int param_6 = _2905 + 3;\n    float4 _2919 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2905 + 4;\n    float4 _2924 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2905 + 5;\n    float4 _2929 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2941 = _2929.x * fast::max(dot(_2919, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2946 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2969 = fast::clamp(dot(n, _2919.xyz), -1.0, 1.0);\n    float _2988 = fast::min(sqrt(1.0 - (_2969 * _2969)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2919, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2991 = _2861.y;\n    float _2993;\n    if (_2991 > 0.0)\n    {\n        _2993 = _2991;\n    }\n    else\n    {\n        _2993 = 1.5 * _2941;\n    }\n    float4 _3013 = float4(world + (n * (_2993 * sqrt(1.0 - (_2946 * _2946)))), 1.0);\n    float _3017 = dot(_2919, _3013);\n    float _3020 = _2929.y;\n    if (_3017 < _3020)\n    {\n        return 1.0;\n    }\n    float2 _3035 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3013), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3013)) / float2(_3017);\n    float _3037 = _3035.x;\n    bool _3040 = _3037 < _2924.x;\n    bool _3049;\n    if (!_3040)\n    {\n        _3049 = _3037 > _2924.z;\n    }\n    else\n    {\n        _3049 = _3040;\n    }\n    bool _3058;\n    if (!_3049)\n    {\n        _3058 = _3035.y < _2924.y;\n    }\n    else\n    {\n        _3058 = _3049;\n    }\n    bool _3067;\n    if (!_3058)\n    {\n        _3067 = _3035.y > _2924.w;\n    }\n    else\n    {\n        _3067 = _3058;\n    }\n    if (_3067)\n    {\n        return 1.0;\n    }\n    float _3073 = _2861.x;\n    float _3075;\n    if (_3073 > 0.0)\n    {\n        _3075 = _3073;\n    }\n    else\n    {\n        _3075 = 1.5 * _2941;\n    }\n    float2 param_9 = _3035;\n    float4 param_10 = _2924;\n    float param_11 = _3017 - (_3075 * (1.0 + (0.5 * _2988)));\n    float param_12 = _2941;\n    float param_13 = 1.0;\n    float param_14 = _2929.z * 0.25;\n    float param_15 = (_2941 * fast::min(_2988, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3020, _2929.z);\n    int param_17 = int(_2856.z + 0.5);\n    float param_18 = _2856.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2370, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2370, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3635 = _708.fa_ct_b.w > 0.5;\n    bool _3641;\n    if (_3635)\n    {\n        _3641 = _708.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3641 = _3635;\n    }\n    bool _3647;\n    if (_3641)\n    {\n        _3647 = _2370.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3647 = _3641;\n    }\n    if (_3647)\n    {\n        int param = (int(_2370.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3659 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3660 = _3659.z;\n        if (_3660 > 0.5)\n        {\n            traced = true;\n            float _3673 = dot(_708.fa_ct_fwd.xyz, world) + _708.fa_ct_fwd.w;\n            float _3679 = ((0.00200000009499490261077880859375 * _3673) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3685 = float4(world, 1.0);\n            float _3690 = dot(_708.fa_ct_vpw, _3685);\n            if (_3690 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3707 = float2(dot(_708.fa_ct_vpx, _3685), dot(_708.fa_ct_vpy, _3685)) / float2(_3690);\n                float _3712 = (_3707.x * 0.5) + 0.5;\n                float _3716;\n                if (_708.fa_ct_a.y > 0.5)\n                {\n                    _3716 = (_3707.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3716 = 0.5 - (_3707.y * 0.5);\n                }\n                bool _3732 = _3712 >= 0.0;\n                bool _3738;\n                if (_3732)\n                {\n                    _3738 = _3712 < 1.0;\n                }\n                else\n                {\n                    _3738 = _3732;\n                }\n                bool _3744;\n                if (_3738)\n                {\n                    _3744 = _3716 >= 0.0;\n                }\n                else\n                {\n                    _3744 = _3738;\n                }\n                bool _3750;\n                if (_3744)\n                {\n                    _3750 = _3716 < 1.0;\n                }\n                else\n                {\n                    _3750 = _3744;\n                }\n                if (_3750)\n                {\n                    int2 _3757 = int2(_708.fa_ct_a.zw);\n                    int2 _3768 = clamp(int2(float2(_3712, _3716) * _708.fa_ct_a.zw), int2(0), _3757 - int2(1));\n                    float _3772;\n                    if (_3660 < 1.5)\n                    {\n                        _3772 = 1.0;\n                    }\n                    else\n                    {\n                        _3772 = (_3660 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3787 = fa_screen_tex.read(uint2(_3768), 0);\n                    bool _3790 = _3787.w > 0.5;\n                    bool _3800;\n                    if (_3790)\n                    {\n                        _3800 = abs(_3673 - _3787.x) <= _3679;\n                    }\n                    else\n                    {\n                        _3800 = _3790;\n                    }\n                    if (_3800)\n                    {\n                        best = mod(floor(_3787.z / _3772), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3768 + int2(-1);\n                        int2 param_2 = _3757;\n                        float param_3 = _3673;\n                        float param_4 = _3679;\n                        float param_5 = _3772;\n                        float param_6 = best;\n                        float _3826 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3826;\n                        int2 param_7 = _3768 + int2(0, -1);\n                        int2 param_8 = _3757;\n                        float param_9 = _3673;\n                        float param_10 = _3679;\n                        float param_11 = _3772;\n                        float param_12 = _3826;\n                        float _3841 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3841;\n                        int2 param_13 = _3768 + int2(1, -1);\n                        int2 param_14 = _3757;\n                        float param_15 = _3673;\n                        float param_16 = _3679;\n                        float param_17 = _3772;\n                        float param_18 = _3841;\n                        float _3856 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3856;\n                        int2 param_19 = _3768 + int2(-1, 0);\n                        int2 param_20 = _3757;\n                        float param_21 = _3673;\n                        float param_22 = _3679;\n                        float param_23 = _3772;\n                        float param_24 = _3856;\n                        float _3871 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3871;\n                        int2 param_25 = _3768 + int2(1, 0);\n                        int2 param_26 = _3757;\n                        float param_27 = _3673;\n                        float param_28 = _3679;\n                        float param_29 = _3772;\n                        float param_30 = _3871;\n                        float _3886 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3886;\n                        int2 param_31 = _3768 + int2(-1, 1);\n                        int2 param_32 = _3757;\n                        float param_33 = _3673;\n                        float param_34 = _3679;\n                        float param_35 = _3772;\n                        float param_36 = _3886;\n                        float _3901 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3901;\n                        int2 param_37 = _3768 + int2(0, 1);\n                        int2 param_38 = _3757;\n                        float param_39 = _3673;\n                        float param_40 = _3679;\n                        float param_41 = _3772;\n                        float param_42 = _3901;\n                        float _3916 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3916;\n                        int2 param_43 = _3768 + int2(1);\n                        int2 param_44 = _3757;\n                        float param_45 = _3673;\n                        float param_46 = _3679;\n                        float param_47 = _3772;\n                        float param_48 = _3916;\n                        float _3931 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3931;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3934 = !traced;\n    bool _3941;\n    if (!_3934)\n    {\n        _3941 = _708.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3941 = _3934;\n    }\n    if (_3941)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _708, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2370, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2370, texture2d<float> fa_screen_tex)\n{\n    bool _6093 = _708.fa_ct_a.x < 0.5;\n    bool _6100;\n    if (!_6093)\n    {\n        _6100 = _2370.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6100 = _6093;\n    }\n    if (_6100)\n    {\n        return 1.0;\n    }\n    int param = (int(_2370.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6113 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6114 = _6113.y;\n    float len = _6114;\n    if (_6114 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6126 = length(world - _708.fa_camera_pos.xyz);\n    float _6135 = 1.0 - smoothstep(0.5 * _708.fa_ct_b.x, _708.fa_ct_b.x, _6126);\n    if (_6135 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6141 = len;\n    float _6144 = fast::min(_6141, 0.89999997615814208984375 * dist);\n    len = _6144;\n    float _6149 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6126);\n    float _6154 = _6149 + (0.5 * _6144);\n    float3 _6160 = world + (gn * _6149);\n    float _6162 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _6223;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6177 = (float(k) + _6162) * 0.083333335816860198974609375;\n        float3 _6185 = _6160 + (l * (_6177 * len));\n        float4 _6191 = float4(_6185, 1.0);\n        float _6196 = dot(_708.fa_ct_vpw, _6191);\n        if (_6196 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6214 = float2(dot(_708.fa_ct_vpx, _6191), dot(_708.fa_ct_vpy, _6191)) / float2(_6196);\n        float _6218 = _6214.x * 0.5;\n        float _6219 = _6218 + 0.5;\n        if (_708.fa_ct_a.y > 0.5)\n        {\n            _6223 = (_6214.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6223 = 0.5 - (_6214.y * 0.5);\n        }\n        bool _6239 = _6219 < 0.0;\n        bool _6246;\n        if (!_6239)\n        {\n            _6246 = _6219 >= 1.0;\n        }\n        else\n        {\n            _6246 = _6239;\n        }\n        bool _6253;\n        if (!_6246)\n        {\n            _6253 = _6223 < 0.0;\n        }\n        else\n        {\n            _6253 = _6246;\n        }\n        bool _6260;\n        if (!_6253)\n        {\n            _6260 = _6223 >= 1.0;\n        }\n        else\n        {\n            _6260 = _6253;\n        }\n        if (_6260)\n        {\n            break;\n        }\n        float4 _6284 = fa_screen_tex.read(uint2(clamp(int2(float2(_6219, _6223) * _708.fa_ct_a.zw), int2(0), int2(_708.fa_ct_a.zw) - int2(1))), 0);\n        if (_6284.w < 0.5)\n        {\n            continue;\n        }\n        float _6302 = (dot(_708.fa_ct_fwd.xyz, _6185) + _708.fa_ct_fwd.w) - _6284.x;\n        if ((_6302 > _6149) && (_6302 < _6154))\n        {\n            occ = fast::max(occ, (1.0 - (_6177 * _6177)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6219, 0.5 - _6218), fast::min(_6223, 1.0 - _6223))));\n        }\n    }\n    return 1.0 - (occ * _6135);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2370, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6964 = fa_baked_keep(param, _708, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6964 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _708, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6990 = fa_light_sample_n(param_2, param_3, param_4, _708, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _11232 = _6990.color;\n    float _11233 = _6990.attenuation;\n    float _11234 = _6990.shadow;\n    bool _6993 = _6990.type == 0;\n    if (_6993 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6990.direction;\n        float _7004 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _708, fa_shadow_smp, gl_FragCoord, _2370, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11234 = _7004;\n        _11232 *= _7004;\n    }\n    else\n    {\n        bool _7015 = _6990.type != 0;\n        bool _7021;\n        if (_7015)\n        {\n            _7021 = _11233 > 0.0;\n        }\n        else\n        {\n            _7021 = _7015;\n        }\n        if (_7021)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _708);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6990.direction;\n            float _7040 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _708, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2370, fa_shadow_tex, fa_screen_tex);\n            _11234 = _7040;\n            _11232 *= _7040;\n        }\n    }\n    bool _7050 = _708.fa_ct_a.x > 0.5;\n    bool _7056;\n    if (_7050)\n    {\n        _7056 = _11233 > 0.0;\n    }\n    else\n    {\n        _7056 = _7050;\n    }\n    if (_7056)\n    {\n        float _7063;\n        if (_6993)\n        {\n            _7063 = 1000000000.0;\n        }\n        else\n        {\n            _7063 = _6990._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6990.direction;\n        float param_18 = _7063;\n        float _7081 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _708, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2370, fa_screen_tex);\n        _11234 *= _7081;\n        _11232 *= _7081;\n    }\n    float _7094 = _11233;\n    float _7095 = _7094 * _6964;\n    _11233 = _7095;\n    float3 _7099 = _11232;\n    float3 _7100 = _7099 * _6964;\n    _11232 = _7100;\n    return LightSample{ _6990.direction, _7100, _7095, _11234, _6990._distance, _6990.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7134 = v - (n * dot(v, n));\n    float3 t = _7134;\n    float _7138 = dot(_7134, _7134);\n    float l2 = _7138;\n    if (_7138 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7148;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7148 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7148 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7148;\n        l2 = dot(_7148, _7148);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7535;\n    if ((j == 0) || (j == 7))\n    {\n        _7535 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7545;\n        if ((j == 3) || (j == 4))\n        {\n            _7545 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7545 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7535 = _7545;\n    }\n    float _7566;\n    if ((j == 1) || (j == 2))\n    {\n        _7566 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7575;\n        if ((j == 5) || (j == 6))\n        {\n            _7575 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7575 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7566 = _7575;\n    }\n    return (pc + (ex * _7535)) + (ey * _7566);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7183 = dot(a, a);\n    float _7187 = dot(b, b);\n    if ((_7183 < 1.0000000195414813782625560981111e-24) || (_7187 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7201 = a * rsqrt(_7183);\n    float3 _7206 = b * rsqrt(_7187);\n    float _7210 = dot(_7201, _7206);\n    float _7213 = abs(_7210);\n    float g = (((((((((((0.0416471660137176513671875 * _7213) - 0.1924748718738555908203125) * _7213) + 0.4179156124591827392578125) * _7213) - 0.616057217121124267578125) * _7213) + 0.777722418308258056640625) * _7213) - 0.999542415142059326171875) * _7213) + 1.570791721343994140625;\n    if (_7210 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7210 * _7210), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7201, _7206) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7270 = a.z > 0.0;\n    bool _7274 = b.z > 0.0;\n    if (_7270 && _7274)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7270 != _7274)\n        {\n            float3 _7309 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7309.z = 0.0;\n            if (_7270)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7309;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7309;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7309;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7309;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7358 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7384 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7410 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7436 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7358;\n    float3 param_1 = _7384;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7384;\n    float3 param_7 = _7410;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7410;\n    float3 param_13 = _7436;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7436;\n    float3 param_19 = _7358;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7604 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7622;\n    for (int k = 0; k < (2 * _7604); k++)\n    {\n        bool _7619 = k >= _7604;\n        if (_7619)\n        {\n            _7622 = k - _7604;\n        }\n        else\n        {\n            _7622 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7604 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7668 = 2 * _7622;\n            int param_4 = _7668 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7668 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7668 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7619));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7716 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7619)\n        {\n            float2 _11502 = sum;\n            _11502.y = _11502.y + _7716;\n            sum = _11502;\n        }\n        else\n        {\n            float2 _11505 = sum;\n            _11505.x = _11505.x + _7716;\n            sum = _11505;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7740 = fa_light_base(param, _708);\n    int param_1 = _7740;\n    int param_2 = _7740 + 1;\n    int param_3 = _7740 + 2;\n    int param_4 = _7740 + 4;\n    float4 _7762 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7740 + 5;\n    float4 _7767 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7740 + 6;\n    float4 _7772 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7773 = _7772.w;\n    float3 _7778 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7780 = _7773 < 1.5;\n    bool _7787;\n    if (_7780)\n    {\n        _7787 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7778) >= 0.0;\n    }\n    else\n    {\n        _7787 = _7780;\n    }\n    if (_7787)\n    {\n        return float3(0.0);\n    }\n    bool _7796 = (_7773 > 0.5) && _7780;\n    float _7800 = _7796 ? 1.0539000034332275390625 : 1.0;\n    float3 _7803 = _7762.xyz;\n    float _7805 = _7762.w;\n    float3 _7811 = _7767.xyz;\n    float _7813 = _7767.w;\n    float3 up = _7811 * (_7813 * _7800);\n    float _7819;\n    if (_7796)\n    {\n        _7819 = (3.1415927410125732421875 * _7805) * _7805;\n    }\n    else\n    {\n        _7819 = (4.0 * _7805) * _7813;\n    }\n    if (_7773 > 1.5)\n    {\n        float3 _7845 = cross(_7803, -_7778);\n        float3 perp = _7845;\n        float _7849 = dot(_7845, _7845);\n        float3 _7852;\n        if (_7849 > 1.0000000133514319600180897396058e-10)\n        {\n            _7852 = perp * rsqrt(_7849);\n        }\n        else\n        {\n            _7852 = _7811;\n        }\n        perp = _7852;\n        up = _7852 * _7813;\n    }\n    float _7873 = fast::max(_7819, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7883 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7883;\n    float3 param_10 = n;\n    float3 param_11 = _7778;\n    float3 param_12 = _7883;\n    float3 param_13 = n;\n    float3 param_14 = _7803 * (_7805 * _7800);\n    float3 param_15 = _7883;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7914 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _7914;\n    float2 param_21 = _7914 + float2(64.0, 0.0);\n    float4 _7924 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7773;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7936 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7936.x) + (((f0 * _7924.x) + ((float3(f90) - f0) * _7924.y)) * _7936.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7778, _7778)) + _7873) / _7873) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _708) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5704 = 1.0 / alpha;\n    return ((2.0 + _5704) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5704)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5739 = fast::max(dot(L.nc, l), 0.0);\n    float _5745 = fast::max(dot(L.nc, h), 0.0);\n    float _5754 = ((_5745 * _5745) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5754) * _5754)) * (0.5 / fast::max(mix((2.0 * _5739) * L.coat_ndv, _5739 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5739)) * _5739;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _708, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7973;\n    if (bool(L.sheen_on))\n    {\n        _7973 = L.sheen_scale;\n    }\n    else\n    {\n        _7973 = 1.0;\n    }\n    float3 result = base * (L.keep * _7973);\n    float3 _7986 = fast::normalize(l + v);\n    int param = li;\n    float3 _7997 = fa_light_rgb(param, _708, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8006 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _7986), 0.0);\n        float param_3 = _8006;\n        float param_4 = ndv;\n        result += ((L.sheen * _7997) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8006)) * _8006) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7986;\n        float param_8 = fast::max(dot(v, _7986), 0.0);\n        result += (_7997 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5607 = tdh / at;\n    float _5611 = bdh / ab;\n    float _5623 = ((_5607 * _5607) + (_5611 * _5611)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5623) * _5623);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5807 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5811 = fast::max(_5807 * 0.25, 1.0);\n    float _5833 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5837 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5833) * powr(sqrt(fast::max(1.0 - (_5833 * _5833), 0.0)), _5807)) * (_5807 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5837) * powr(sqrt(fast::max(1.0 - (_5837 * _5837), 0.0)), _5811)) * (_5811 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5884 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5897 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5963 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5963) * _5963);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5897 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5884);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5897;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5897 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5884, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5884));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4869 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4872 = _4869.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4872 * _4872, exp2((-9.27999973297119140625) * ndv)) * _4872) + _4869.y)) + _4869.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4300 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4307 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4314 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4320 = dot(bx.xyz, d);\n    float _4324 = dot(by.xyz, d);\n    float _4328 = dot(bz.xyz, d);\n    float _4334;\n    if (_4320 > 9.9999999747524270787835121154785e-07)\n    {\n        _4334 = (1.0 - _4300) / _4320;\n    }\n    else\n    {\n        float _4348;\n        if (_4320 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4348 = ((-1.0) - _4300) / _4320;\n        }\n        else\n        {\n            _4348 = 1000000015047466219876688855040.0;\n        }\n        _4334 = _4348;\n    }\n    float tx = _4334;\n    float _4365;\n    if (_4324 > 9.9999999747524270787835121154785e-07)\n    {\n        _4365 = (1.0 - _4307) / _4324;\n    }\n    else\n    {\n        float _4378;\n        if (_4324 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4378 = ((-1.0) - _4307) / _4324;\n        }\n        else\n        {\n            _4378 = 1000000015047466219876688855040.0;\n        }\n        _4365 = _4378;\n    }\n    float ty = _4365;\n    float _4394;\n    if (_4328 > 9.9999999747524270787835121154785e-07)\n    {\n        _4394 = (1.0 - _4314) / _4328;\n    }\n    else\n    {\n        float _4407;\n        if (_4328 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4407 = ((-1.0) - _4314) / _4328;\n        }\n        else\n        {\n            _4407 = 1000000015047466219876688855040.0;\n        }\n        _4394 = _4407;\n    }\n    float _4419 = tx;\n    float _4422 = (_4419 > 0.0) ? _4419 : 1000000015047466219876688855040.0;\n    tx = _4422;\n    float _4423 = ty;\n    float _4426 = (_4423 > 0.0) ? _4423 : 1000000015047466219876688855040.0;\n    ty = _4426;\n    float _4436 = fast::min(_4422, fast::min(_4426, (_4394 > 0.0) ? _4394 : 1000000015047466219876688855040.0));\n    if (_4436 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4452 = (fa_world_pos + (d * _4436)) - posw.xyz;\n    float3 _4457;\n    if (dot(_4452, _4452) > 1.0000000133514319600180897396058e-10)\n    {\n        _4457 = fast::normalize(_4452);\n    }\n    else\n    {\n        _4457 = d;\n    }\n    return _4457;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4132;\n    if (lv == 0)\n    {\n        _4132 = 0.0;\n    }\n    else\n    {\n        _4132 = res + 2.0;\n    }\n    float _4142;\n    if (lv == 0)\n    {\n        _4142 = 0.0;\n    }\n    else\n    {\n        _4142 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4132, _4142)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4188;\n    if (res > 64.5)\n    {\n        _4188 = 5.0;\n    }\n    else\n    {\n        _4188 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4203 = fast::clamp(rough, 0.0, 1.0) * (_4188 - 1.0);\n    int _4210 = int(fast::min(floor(_4203), _4188 - 2.0));\n    float _4215 = _4203 - float(_4210);\n    float3 param = d;\n    float2 _4219 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4210;\n    float2 param_4 = _4219;\n    float3 _4229 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4215 < 0.00200000009499490261077880859375)\n    {\n        return _4229;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4210 + 1;\n    float2 param_8 = _4219;\n    return mix(_4229, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4215));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _708, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4483 = (1.0 - _708.fa_rpa_tile.w) - _708.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4487 = _4483 > 0.0005000000237487256526947021484375;\n    bool _4494;\n    if (_4487)\n    {\n        _4494 = _708.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4494 = _4487;\n    }\n    if (_4494)\n    {\n        float _4500 = rough * rough;\n        float _4531 = 0.60000002384185791015625 * _4500;\n        outc = mix(mix(_708.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_708.fa_env_horizon.xyz, _708.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4500)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4531, 0.0500000007450580596923828125 + _4531, d.y))), ((_708.fa_env_sky.xyz + _708.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4500 * 0.60000002384185791015625)) * _4483;\n    }\n    float4 _4595;\n    float4 _4616;\n    float4 _4630;\n    float4 _4644;\n    float4 _4658;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _708.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4483;\n        bool _4585;\n        if (_4487)\n        {\n            _4585 = _708.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4585 = _4487;\n        }\n        bool run = _4585;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4595 = _708.fa_rpa_tile;\n            }\n            else\n            {\n                _4595 = _708.fa_rpb_tile;\n            }\n            origin = _4595.xy;\n            res = _4595.z;\n            wgt = _4595.w;\n            run = _4595.w > 0.0;\n            if (t == 1)\n            {\n                _4616 = _708.fa_rpa_pos;\n            }\n            else\n            {\n                _4616 = _708.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4630 = _708.fa_rpa_bx;\n            }\n            else\n            {\n                _4630 = _708.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4644 = _708.fa_rpa_by;\n            }\n            else\n            {\n                _4644 = _708.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4658 = _708.fa_rpa_bz;\n            }\n            else\n            {\n                _4658 = _708.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4616;\n                float4 param_2 = _4630;\n                float4 param_3 = _4644;\n                float4 param_4 = _4658;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_708);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _708, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5427 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5427, _5427) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5427), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5455;\n            if (L.aniso >= 0.0)\n            {\n                _5455 = L.b;\n            }\n            else\n            {\n                _5455 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5455, v), _5455), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5486 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5486.x) + (float3(L.f90) * _5486.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5556 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5556.x) + _5556.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _708, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _708)\n{\n    return fast::max(floor(_708.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _708)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _708).y;\n    }\n    return float2(_708.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _708, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6406 = fa_xm_size(param, _708);\n    int param_1 = k;\n    float2 _6410 = fa_xm_origin(param_1, _708);\n    float2 _6416 = (uv * _6406) - float2(0.5);\n    float2 _6419 = fract(_6416);\n    float2 _6422 = floor(_6416);\n    float2 param_2 = _6406;\n    float2 param_3 = _6410;\n    float2 param_4 = _6422;\n    float2 param_5 = _6406;\n    float2 param_6 = _6410;\n    float2 param_7 = _6422 + float2(1.0, 0.0);\n    float2 param_8 = _6406;\n    float2 param_9 = _6410;\n    float2 param_10 = _6422 + float2(0.0, 1.0);\n    float2 param_11 = _6406;\n    float2 param_12 = _6410;\n    float2 param_13 = _6422 + float2(1.0);\n    float3 _6464 = float3(_6419.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6464), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6464), float3(_6419.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _708, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6483 = fast::max(_708.fa_tr_b.w - 1.0, 0.0);\n    float _6487 = fast::clamp(lod, 0.0, _6483);\n    int _6491 = int(floor(_6487));\n    int param = _6491;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _708, fa_shadow_smp, fa_screen_tex);\n    float _6501 = float(_6491);\n    float _6502 = _6487 - _6501;\n    bool _6504 = _6502 > 0.001000000047497451305389404296875;\n    bool _6511;\n    if (_6504)\n    {\n        _6511 = _6501 < _6483;\n    }\n    else\n    {\n        _6511 = _6504;\n    }\n    if (_6511)\n    {\n        int param_2 = _6491 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _708, fa_shadow_smp, fa_screen_tex), float3(_6502));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _708, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6537 = fa_env_brdf(param, param_1);\n    float3 _6561 = ((float3(1.0) - fast::clamp((f0 * _6537.x) + (float3(f90) * _6537.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6561;\n    float _6567 = fast::max(s.thickness, 0.0);\n    bool _6572 = _6567 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6572)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6567);\n    }\n    bool _6597 = _708.fa_tr_a.w > 1.5;\n    bool _6603;\n    if (_6597)\n    {\n        _6603 = _708.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6603 = _6597;\n    }\n    bool _6610;\n    if (!_6603)\n    {\n        _6610 = _708.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6610 = _6603;\n    }\n    if (_6610)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6625 = float4(fa_world_pos, 1.0);\n    float _6630 = dot(_708.fa_ct_vpw, _6625);\n    float2 uv0 = float2(0.5);\n    if (_6630 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6648 = float2(dot(_708.fa_ct_vpx, _6625), dot(_708.fa_ct_vpy, _6625)) / float2(_6630);\n        float _6656;\n        if (_708.fa_ct_a.y > 0.5)\n        {\n            _6656 = (_6648.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6656 = 0.5 - (_6648.y * 0.5);\n        }\n        uv0 = float2((_6648.x * 0.5) + 0.5, _6656);\n    }\n    if (_708.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6677 = fa_xm_size(param_2, _708);\n        float2 _6685 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6677);\n        if (fa_screen_tex.read(uint2(int2(_6685)), 0).w > 0.5)\n        {\n            int _6705 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6728 = abs(dx) > _6705;\n                    bool _6736;\n                    if (!_6728)\n                    {\n                        _6736 = abs(dy) > _6705;\n                    }\n                    else\n                    {\n                        _6736 = _6728;\n                    }\n                    if (_6736)\n                    {\n                        continue;\n                    }\n                    float4 _6757 = fa_screen_tex.read(uint2(int2(fast::clamp(_6685 + float2(float(dx), float(dy)), float2(0.0), _6677 - float2(1.0)))), 0);\n                    if (_6757.w > 0.5)\n                    {\n                        acc += _6757.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6561 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6572)\n    {\n        float4 _6805 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6567), 1.0);\n        float _6810 = dot(_708.fa_ct_vpw, _6805);\n        uv = float2(0.5);\n        if (_6810 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6827 = float2(dot(_708.fa_ct_vpx, _6805), dot(_708.fa_ct_vpy, _6805)) / float2(_6810);\n            float _6835;\n            if (_708.fa_ct_a.y > 0.5)\n            {\n                _6835 = (_6827.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6835 = 0.5 - (_6827.y * 0.5);\n            }\n            uv = float2((_6827.x * 0.5) + 0.5, _6835);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_708.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _708, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2370)\n{\n    if (_2370.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3329 = int(_2370.fa_shadow_cfg.x + 0.5);\n    float _3339 = dot(world - _2370.fa_shadow_eye.xyz, _2370.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3344 = _3329 > 0;\n    bool _3353;\n    if (_3344)\n    {\n        int param = _3329 - 1;\n        _3353 = _3339 <= fa_shadow_split_at(param, _2370);\n    }\n    else\n    {\n        _3353 = _3344;\n    }\n    if (_3353)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3359 = _3329 > 1;\n        bool _3366;\n        if (_3359)\n        {\n            _3366 = _3339 > _2370.fa_shadow_split.x;\n        }\n        else\n        {\n            _3366 = _3359;\n        }\n        if (_3366)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3372 = _3329 > 2;\n        bool _3379;\n        if (_3372)\n        {\n            _3379 = _3339 > _2370.fa_shadow_split.y;\n        }\n        else\n        {\n            _3379 = _3372;\n        }\n        if (_3379)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3385 = _3329 > 3;\n        bool _3392;\n        if (_3385)\n        {\n            _3392 = _3339 > _2370.fa_shadow_split.z;\n        }\n        else\n        {\n            _3392 = _3385;\n        }\n        if (_3392)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8140 = int2(frag) & int2(3);\n    int _8143 = _8140.x;\n    int _8146 = _8140.y;\n    int _8147 = _8146 & 1;\n    int _8160 = _8146 >> 1;\n    return (float((4 * ((2 * ((_8143 & 1) ^ _8147)) + _8147)) + ((2 * ((_8143 >> 1) ^ _8160)) + _8160)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _708, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8183 = _708.fa_retro.z > 0.5;\n    if (_8183)\n    {\n        float3 param = c;\n        float3 _8188 = fa_linear_to_srgb(param);\n        c = _8188;\n    }\n    float _8193 = exp2(_708.fa_retro.x) - 1.0;\n    float _8198;\n    if (_708.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8198 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8198 = 0.5;\n    }\n    c = floor((c * _8193) + float3(_8198)) / float3(_8193);\n    if (_8183)\n    {\n        float3 param_2 = c;\n        float3 _8224 = fa_srgb_to_linear(param_2);\n        c = _8224;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _708 [[buffer(1)]], constant fa_shadows& _2370 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _10753 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _10753 = -_10753;\n    }\n    float2 param = in.fa_uv;\n    float2 _10023 = fa_retro_uv(param, _708, gl_FragCoord);\n    float3 _10033 = fast::normalize(_708.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _708, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _10753, in.fa_world_tangent, _10023, in.fa_vertex_color, _10033, short(gl_FrontFacing) };\n    Surface _10041 = fa_standard_surface(param_2, _708, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10784 = _10041.albedo;\n    float _10785 = _10041.alpha;\n    float3 _10786 = _10041.normal;\n    float _10787 = _10041.metallic;\n    float _10788 = _10041.roughness;\n    float _10789 = _10041.occlusion;\n    float3 _10790 = _10041.emission;\n    float _10791 = _10041.clearcoat;\n    float _10792 = _10041.clearcoat_roughness;\n    float3 _10793 = _10041.sheen_color;\n    float _10794 = _10041.sheen_roughness;\n    float _10795 = _10041.anisotropy;\n    float _10796 = _10041.anisotropy_rotation;\n    float _10797 = _10041.specular;\n    float _10798 = _10041.ior;\n    float3 _10799 = _10041.specular_color;\n    float _10800 = _10041.transmission;\n    float _10801 = _10041.thickness;\n    float3 _10802 = _10041.attenuation_color;\n    float _10803 = _10041.attenuation_distance;\n    float _10804 = _10041.hair;\n    float _10805 = _10041.hair_shift;\n    float _10806 = _10041.hair_secondary_shift;\n    float3 _10807 = _10041.hair_secondary_color;\n    float _10808 = _10041.hair_wrap;\n    float2 _10809 = _10041.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _10753, in.fa_world_tangent, _10023, in.fa_vertex_color, _10033, short(gl_FrontFacing) };\n    Surface param_4 = _10041;\n    surface(param_3, param_4);\n    _10784 = param_4.albedo;\n    _10785 = param_4.alpha;\n    _10786 = param_4.normal;\n    _10787 = param_4.metallic;\n    _10788 = param_4.roughness;\n    _10789 = param_4.occlusion;\n    _10790 = param_4.emission;\n    _10791 = param_4.clearcoat;\n    _10792 = param_4.clearcoat_roughness;\n    _10793 = param_4.sheen_color;\n    _10794 = param_4.sheen_roughness;\n    _10795 = param_4.anisotropy;\n    _10796 = param_4.anisotropy_rotation;\n    _10797 = param_4.specular;\n    _10798 = param_4.ior;\n    _10799 = param_4.specular_color;\n    _10800 = param_4.transmission;\n    _10801 = param_4.thickness;\n    _10802 = param_4.attenuation_color;\n    _10803 = param_4.attenuation_distance;\n    _10804 = param_4.hair;\n    _10805 = param_4.hair_shift;\n    _10806 = param_4.hair_secondary_shift;\n    _10807 = param_4.hair_secondary_color;\n    _10808 = param_4.hair_wrap;\n    _10809 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _10753;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _708, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10784 = param_7;\n    _10786 = param_8;\n    if (_708.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809 };\n        float3 param_10 = _10753;\n        fa_apply_weather(param_9, param_10, fa_footprint, _708, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _10784 = param_9.albedo;\n        _10785 = param_9.alpha;\n        _10786 = param_9.normal;\n        _10787 = param_9.metallic;\n        _10788 = param_9.roughness;\n        _10789 = param_9.occlusion;\n        _10790 = param_9.emission;\n        _10791 = param_9.clearcoat;\n        _10792 = param_9.clearcoat_roughness;\n        _10793 = param_9.sheen_color;\n        _10794 = param_9.sheen_roughness;\n        _10795 = param_9.anisotropy;\n        _10796 = param_9.anisotropy_rotation;\n        _10797 = param_9.specular;\n        _10798 = param_9.ior;\n        _10799 = param_9.specular_color;\n        _10800 = param_9.transmission;\n        _10801 = param_9.thickness;\n        _10802 = param_9.attenuation_color;\n        _10803 = param_9.attenuation_distance;\n        _10804 = param_9.hair;\n        _10805 = param_9.hair_shift;\n        _10806 = param_9.hair_secondary_shift;\n        _10807 = param_9.hair_secondary_color;\n        _10808 = param_9.hair_wrap;\n        _10809 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_708.fa_emissive.w > 0.5)\n    {\n        result = _10784;\n    }\n    else\n    {\n        float3 _10093 = fast::normalize(_10786);\n        float _10100 = fast::clamp(_10787, 0.0, 1.0);\n        float _10104 = fast::clamp(_10788, 0.0500000007450580596923828125, 1.0);\n        float _10108 = _10104 * _10104;\n        float _10112 = _10108 * _10108;\n        float _10117 = fast::max(dot(_10093, _10033), 9.9999997473787516355514526367188e-05);\n        float _10123 = 1.0 - _10100;\n        float _10124 = fast::clamp(_10800, 0.0, 1.0) * _10123;\n        float3 _10133 = (_10784 * _10123) * (1.0 - _10124);\n        float3 _10140 = mix(float3(0.039999999105930328369140625), _10784, float3(_10100));\n        float3 f0 = _10140;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _10753, in.fa_world_tangent, _10023, in.fa_vertex_color, _10033, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809 };\n        float3 param_13 = _10093;\n        float3 param_14 = _10033;\n        float param_15 = _10100;\n        float param_16 = _10104;\n        float3 param_17 = _10140;\n        FaLayers _10156 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10093;\n        float3 lit = (fa_indirect_diffuse(param_18, _708, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10133) * _10789;\n        if (_10156.on)\n        {\n            lit *= _10156.base_scale;\n        }\n        int _10178 = fa_cl_ndir + fa_cl_local;\n        float _10243;\n        for (int ln = 0; ln < _10178; ln++)\n        {\n            int param_19 = ln;\n            int _10191 = fa_cl_light(param_19, _708, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _10191;\n            if (fa_baked_keep(param_20, _708, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _10191;\n            float3 param_22 = in.fa_world_pos;\n            float3 param_23 = _10753;\n            LightSample _10207 = fa_light_shadowed(param_21, param_22, param_23, fa_rt_slope, _708, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2370, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _10215 = fast::max(dot(_10093, _10207.direction), 0.0);\n            float _10221 = _10207.attenuation * _10207.shadow;\n            float3 _10226 = fast::normalize(_10207.direction + _10033);\n            float _10231 = fast::max(dot(_10093, _10226), 0.0);\n            float _10236 = fast::max(dot(_10033, _10226), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10156.on)\n                {\n                    _10243 = _10156.f90;\n                }\n                else\n                {\n                    _10243 = 1.0;\n                }\n                int param_24 = _10191;\n                float3 param_25 = in.fa_world_pos;\n                float3 param_26 = _10093;\n                float3 param_27 = _10033;\n                float3 param_28 = _10133;\n                float3 param_29 = f0;\n                float param_30 = _10243;\n                float param_31 = _10104;\n                float param_32 = _10117;\n                float param_33 = _10221;\n                float3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33, _708, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_10156.on)\n                {\n                    FaLayers param_34 = _10156;\n                    float3 param_35 = area;\n                    int param_36 = _10191;\n                    float3 param_37 = _10093;\n                    float3 param_38 = _10033;\n                    float3 param_39 = _10207.direction;\n                    float param_40 = _10117;\n                    float param_41 = _10221;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, _708, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10156.on)\n                {\n                    FaLayers param_42 = _10156;\n                    float3 param_43 = _10133;\n                    float3 param_44 = f0;\n                    float3 param_45 = _10093;\n                    float3 param_46 = _10033;\n                    float3 param_47 = _10207.direction;\n                    float3 param_48 = _10226;\n                    float param_49 = _10215;\n                    float param_50 = _10117;\n                    float param_51 = _10231;\n                    float param_52 = _10236;\n                    float param_53 = _10108;\n                    float param_54 = _10112;\n                    int param_55 = _10191;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55, _708, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10221));\n                }\n                else\n                {\n                    float _10345 = ((_10231 * _10231) * (_10112 - 1.0)) + 1.0;\n                    int param_56 = _10191;\n                    lit += (((_10133 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10236, 5.0))) * (((_10112 / ((3.1415927410125732421875 * _10345) * _10345)) * (0.5 / fast::max(mix((2.0 * _10215) * _10117, _10215 + _10117, _10108), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10215))) * (fa_light_rgb(param_56, _708, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10215 * _10221));\n                }\n            }\n        }\n        FaLayers param_57 = _10156;\n        float3 param_58 = _10093;\n        float3 param_59 = _10033;\n        float3 param_60 = f0;\n        float param_61 = _10104;\n        float param_62 = _10789;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62, _708, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_10124 > 0.0)\n        {\n            float _10424;\n            if (_10156.on)\n            {\n                _10424 = _10156.f90;\n            }\n            else\n            {\n                _10424 = 1.0;\n            }\n            float _10432;\n            if (_10156.on)\n            {\n                _10432 = _10156.base_scale;\n            }\n            else\n            {\n                _10432 = 1.0;\n            }\n            Surface param_63 = Surface{ _10784, _10785, _10786, _10787, _10788, _10789, _10790, _10791, _10792, _10793, _10794, _10795, _10796, _10797, _10798, _10799, _10800, _10801, _10802, _10803, _10804, _10805, _10806, _10807, _10808, _10809 };\n            float3 param_64 = _10093;\n            float3 param_65 = _10033;\n            float param_66 = _10104;\n            float3 param_67 = f0;\n            float param_68 = _10424;\n            float param_69 = _10432;\n            float param_70 = _10124;\n            float param_71 = fa_tr_blend;\n            float3 _10456 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71, _708, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_71;\n            lit += _10456;\n        }\n        result = lit;\n    }\n    float3 _10463 = result;\n    float3 _10464 = _10463 + _10790;\n    result = _10464;\n    float3 param_72 = _10464;\n    float3 param_73 = in.fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73, _2370);\n    bool _10473 = _708.fa_fog.w > 0.0;\n    bool _10480;\n    if (!_10473)\n    {\n        _10480 = _708.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10480 = _10473;\n    }\n    if (_10480)\n    {\n        float3 _10489 = in.fa_world_pos - _708.fa_camera_pos.xyz;\n        float _10495 = dot(_10489, _708.fa_fog_c.xyz);\n        bool _10499 = _708.fa_fog_c.w > 0.5;\n        float _10500;\n        if (_10499)\n        {\n            _10500 = _10495;\n        }\n        else\n        {\n            _10500 = length(_10489);\n        }\n        float _10512 = _10500 - _708.fa_fog_b.x;\n        if (_10512 > 0.0)\n        {\n            float _10521 = _708.fa_fog.w * _10512;\n            float tau = _10521 * _10521;\n            if (_708.fa_fog_b.y > 0.0)\n            {\n                float _10537;\n                if (_10499)\n                {\n                    _10537 = in.fa_world_pos.y - (_708.fa_fog_c.y * _10495);\n                }\n                else\n                {\n                    _10537 = _708.fa_camera_pos.y;\n                }\n                float _10558 = mix(_10537, in.fa_world_pos.y, fast::clamp(_708.fa_fog_b.x / _10500, 0.0, 1.0));\n                float _10562 = in.fa_world_pos.y - _10558;\n                float _10567 = _10558 - _708.fa_fog_b.z;\n                float _10572 = in.fa_world_pos.y - _708.fa_fog_b.z;\n                bool _10575 = _10567 <= 0.0;\n                bool _10576 = !_10575;\n                bool _10582;\n                if (_10576)\n                {\n                    _10582 = _708.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10582 = _10575;\n                }\n                float _10583;\n                if (_10582)\n                {\n                    _10583 = _708.fa_fog_b.y;\n                }\n                else\n                {\n                    _10583 = _708.fa_fog_b.y * exp(-fast::min(_708.fa_fog_b.w * _10567, 80.0));\n                }\n                bool _10610;\n                if (_10576)\n                {\n                    _10610 = _708.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10610 = _10575;\n                }\n                float _10611;\n                if (_10610)\n                {\n                    _10611 = _708.fa_fog_b.y * _10567;\n                }\n                else\n                {\n                    _10611 = (_708.fa_fog_b.y * (1.0 - exp(-fast::min(_708.fa_fog_b.w * _10567, 80.0)))) / _708.fa_fog_b.w;\n                }\n                bool _10636 = _10572 <= 0.0;\n                bool _10643;\n                if (!_10636)\n                {\n                    _10643 = _708.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10643 = _10636;\n                }\n                float _10644;\n                if (_10643)\n                {\n                    _10644 = _708.fa_fog_b.y * _10572;\n                }\n                else\n                {\n                    _10644 = (_708.fa_fog_b.y * (1.0 - exp(-fast::min(_708.fa_fog_b.w * _10572, 80.0)))) / _708.fa_fog_b.w;\n                }\n                float _10671;\n                if (abs(_10562) < 0.001000000047497451305389404296875)\n                {\n                    _10671 = _10583;\n                }\n                else\n                {\n                    _10671 = (_10644 - _10611) / _10562;\n                }\n                tau += (_10512 * fast::max(_10671, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_708.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10500 - _708.fa_retro_b.x) / fast::max(_708.fa_retro_b.y - _708.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _708.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10724 = 1.0 - fa_tr_blend;\n        result /= float3(_10724);\n        _10785 *= _10724;\n    }\n    if (_708.fa_retro.x > 0.0)\n    {\n        float3 param_74 = result;\n        float3 _10741 = fa_retro_depth(param_74, _708, gl_FragCoord);\n        result = _10741;\n    }\n    out.fa_frag_color = float4(result, _10785);\n    return out;\n}\n\n",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_708",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2370",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _213, thread float4& gl_FragCoord)\n{\n    float2 _219;\n    if (_213.fa_retro_b.z > 0.5)\n    {\n        _219 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _219 = uv;\n    }\n    return _219;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _196 = fa_linear_to_srgb(param);\n        c = _196;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _205 = fa_srgb_to_linear(param_1);\n            c = _205;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _213, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_213.fa_env_horizon.w));\n    float param = _213.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _271 = fa_tex_fix(param_2, param_3);\n    float4 _961 = base_t;\n    _961.x = _271.x;\n    _961.y = _271.y;\n    _961.z = _271.z;\n    base_t = _961;\n    float4 _286 = (_961 * _213.fa_base_color) * i.vertex_color;\n    float3 _904 = i.world_normal;\n    float2 _927 = float2(0.0);\n    if (_213.fa_maps.z > 0.5)\n    {\n        float param_4 = _213.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_213.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _325 = fa_tex_fix(param_6, param_7);\n        float3 m = (_325 * 2.0) - float3(1.0);\n        bool _332 = _213.fa_layers_f.w > 0.5;\n        bool _339;\n        if (_332)\n        {\n            _339 = _213.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _339 = _332;\n        }\n        if (_339)\n        {\n            _927 = m.xy;\n        }\n        else\n        {\n            float3 _348 = m;\n            float2 _350 = _348.xy * _213.fa_maps.x;\n            float3 _969 = _348;\n            _969.x = _350.x;\n            _969.y = _350.y;\n            m = _969;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _969;\n            _904 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_213.fa_env_horizon.w));\n    float param_10 = _213.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _381 = fa_tex_fix(param_12, param_13);\n    float4 _972 = mrt;\n    _972.x = _381.x;\n    _972.y = _381.y;\n    _972.z = _381.z;\n    mrt = _972;\n    float4 _413 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_213.fa_env_horizon.w));\n    float param_14 = _213.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _413.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _425 = fa_tex_fix(param_16, param_17);\n    float param_18 = _213.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_213.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _457 = fa_tex_fix(param_20, param_21);\n    float _909 = _213.fa_layers_a.x;\n    float _910 = _213.fa_layers_a.y;\n    float _913 = _213.fa_layers_a.z;\n    float _912 = _213.fa_layers_b.w;\n    float _915 = _213.fa_layers_c.x;\n    if (_213.fa_layers_c.z > 0.5)\n    {\n        if (mod(_213.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _909 *= _425.y;\n            _910 *= _425.z;\n            _912 *= _413.w;\n        }\n        if (_213.fa_layers_c.z > 1.5)\n        {\n            _913 *= mrt.x;\n            _915 *= mrt.w;\n        }\n    }\n    return Surface{ _286.xyz, _286.w, _904, fast::clamp(_213.fa_pbr.x * _381.z, 0.0, 1.0), fast::clamp(_213.fa_pbr.y * _381.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_213.fa_maps.y * (_425.x - 1.0)), _213.fa_emissive.xyz + (_213.fa_model_emissive.xyz * _457), _909, _910, _213.fa_layers_b.xyz, _912, _913, _213.fa_layers_a.w, _915, _213.fa_layers_c.y, _213.fa_layers_d.xyz, _213.fa_tr_a.x, _213.fa_tr_a.y, _213.fa_tr_b.xyz, _213.fa_tr_a.z, _213.fa_layers_e.x, _213.fa_layers_e.y, _213.fa_layers_e.z, _213.fa_layers_f.xyz, _213.fa_layers_e.w, _927 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _213 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _775 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _775 = -_775;\n    }\n    float2 param = in.fa_uv;\n    float2 _627 = fa_retro_uv(param, _213, gl_FragCoord);\n    float3 _637 = fast::normalize(_213.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _775, in.fa_world_tangent, _627, in.fa_vertex_color, _637, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _775, in.fa_world_tangent, _627, in.fa_vertex_color, _637, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _213, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _652 = fast::normalize(param_3.normal);\n    float3 _667 = fast::normalize(float3(dot(in.fa_pre_r0, _652), dot(in.fa_pre_r1, _652), dot(in.fa_pre_r2, _652)));\n    float _679 = _667.z;\n    float2 e = _667.xy / float2((abs(_667.x) + abs(_667.y)) + abs(_679));\n    if (_679 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _722 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _729;\n    if (_722)\n    {\n        _729 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _729 = _722;\n    }\n    if (_729)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
            "size": 992,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
