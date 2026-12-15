{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "5b788fd37570a1af052bd06552059ff7f47ee1b3e6572d308c358f0e08a9c0a4",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "vertexAttributes": [
    "color1",
    "uv1"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _207 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _207, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _207), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _71 = _62.fa_retro.x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        float2 _92 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        float2 _108 = (floor(((_93.xy / float2(_96)) * _92) + float2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _120;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _290 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float2 _450 = _290.uv;\n    VertexData param_6 = _290;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _450 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _62.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _323 = fa_retro_snap(param_7, _62);\n    float2 param_8 = _450;\n    float4 param_9 = _323;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _62);\n    gl_Position = _323;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3((in.fa_attr_uv1 * _62.fa_lm_so.xy) + _62.fa_lm_so.zw, float(_62.fa_lm_so.x > 0.0));\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _4948 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _676, thread float4& gl_FragCoord)\n{\n    float2 _8092;\n    if (_676.fa_retro_b.z > 0.5)\n    {\n        _8092 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8092 = uv;\n    }\n    return _8092;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1614 = _676.fa_cl_info.x < 0.0;\n    bool _1621;\n    if (!_1614)\n    {\n        _1621 = _676.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1621 = _1614;\n    }\n    bool _1629;\n    if (!_1621)\n    {\n        _1629 = _676.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1629 = _1621;\n    }\n    bool _1636;\n    if (!_1629)\n    {\n        _1636 = _676.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1636 = _1629;\n    }\n    bool _1643;\n    if (!_1636)\n    {\n        _1643 = _676.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1643 = _1636;\n    }\n    if (_1643)\n    {\n        return float4(0.0);\n    }\n    float4 _1653 = float4(world_pos, 1.0);\n    float _1659 = dot(_676.fa_cl_vpw, _1653);\n    if (!(_1659 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1681 = float2(dot(_676.fa_cl_vpx, _1653), dot(_676.fa_cl_vpy, _1653)) / float2(_1659);\n    int _1685 = int(_676.fa_cl_grid.x);\n    int _1689 = int(_676.fa_cl_grid.y);\n    int param = (int(_676.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_676.fa_cl_fwd.xyz, world_pos) + _676.fa_cl_fwd.w, _676.fa_cl_grid.w) / _676.fa_cl_grid.w) * _676.fa_cl_grid.z)), 0, int(_676.fa_cl_info.y) - 1) * _1689) + clamp(int(floor(((_1681.y * 0.5) + 0.5) * _676.fa_cl_grid.y)), 0, _1689 - 1)) * _1685)) + clamp(int(floor(((_1681.x * 0.5) + 0.5) * _676.fa_cl_grid.x)), 0, _1685 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1765 = fa_cluster_texel(param, _676, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1765.x), int(_1765.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6877 = dot(_676.fa_ct_fwd.xyz, world_pos) + _676.fa_ct_fwd.w;\n    float _6880 = fwidth(_6877);\n    bool _6883 = _676.fa_ct_b.y > 0.5;\n    bool _6890;\n    if (!_6883)\n    {\n        _6890 = _676.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6890 = _6883;\n    }\n    if (_6890)\n    {\n        fa_rt_slope = fast::min(1.5 * _6880, 0.100000001490116119384765625 * _6877);\n    }\n    fa_cl_ndir = int(_676.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6906 = fa_cluster_lookup(param, _676, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6906.x;\n    fa_cl_local = _6906.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8076 = fa_linear_to_srgb(param);\n        c = _8076;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8084 = fa_srgb_to_linear(param_1);\n            c = _8084;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _559;\n    if (bool(i.front_facing))\n    {\n        _559 = i.world_normal;\n    }\n    else\n    {\n        _559 = -i.world_normal;\n    }\n    float3 _583 = fast::normalize(i.world_tangent.xyz - (_559 * dot(_559, i.world_tangent.xyz)));\n    float3 _610 = fast::normalize(((_583 * m.x) + ((cross(_559, _583) * i.world_tangent.w) * m.y)) + (_559 * m.z));\n    float3 _613;\n    if (bool(i.front_facing))\n    {\n        _613 = _610;\n    }\n    else\n    {\n        _613 = -_610;\n    }\n    return _613;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _676, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_676.fa_env_horizon.w));\n    float param = _676.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8224 = fa_tex_fix(param_2, param_3);\n    float4 _10903 = base_t;\n    _10903.x = _8224.x;\n    _10903.y = _8224.y;\n    _10903.z = _8224.z;\n    base_t = _10903;\n    float4 _8238 = (_10903 * _676.fa_base_color) * i.vertex_color;\n    float3 _10630 = i.world_normal;\n    float2 _10653 = float2(0.0);\n    if (_676.fa_maps.z > 0.5)\n    {\n        float param_4 = _676.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_676.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8273 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8273 * 2.0) - float3(1.0);\n        bool _8280 = _676.fa_layers_f.w > 0.5;\n        bool _8287;\n        if (_8280)\n        {\n            _8287 = _676.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8287 = _8280;\n        }\n        if (_8287)\n        {\n            _10653 = m.xy;\n        }\n        else\n        {\n            float3 _8296 = m;\n            float2 _8298 = _8296.xy * _676.fa_maps.x;\n            float3 _10911 = _8296;\n            _10911.x = _8298.x;\n            _10911.y = _8298.y;\n            m = _10911;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10911;\n            _10630 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_676.fa_env_horizon.w));\n    float param_10 = _676.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8328 = fa_tex_fix(param_12, param_13);\n    float4 _10914 = mrt;\n    _10914.x = _8328.x;\n    _10914.y = _8328.y;\n    _10914.z = _8328.z;\n    mrt = _10914;\n    float4 _8358 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_676.fa_env_horizon.w));\n    float param_14 = _676.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8358.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8369 = fa_tex_fix(param_16, param_17);\n    float param_18 = _676.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_676.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8401 = fa_tex_fix(param_20, param_21);\n    float _10635 = _676.fa_layers_a.x;\n    float _10636 = _676.fa_layers_a.y;\n    float _10639 = _676.fa_layers_a.z;\n    float _10638 = _676.fa_layers_b.w;\n    float _10641 = _676.fa_layers_c.x;\n    if (_676.fa_layers_c.z > 0.5)\n    {\n        if (mod(_676.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _10635 *= _8369.y;\n            _10636 *= _8369.z;\n            _10638 *= _8358.w;\n        }\n        if (_676.fa_layers_c.z > 1.5)\n        {\n            _10639 *= mrt.x;\n            _10641 *= mrt.w;\n        }\n    }\n    return Surface{ _8238.xyz, _8238.w, _10630, fast::clamp(_676.fa_pbr.x * _8328.z, 0.0, 1.0), fast::clamp(_676.fa_pbr.y * _8328.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_676.fa_maps.y * (_8369.x - 1.0)), _676.fa_emissive.xyz + (_676.fa_model_emissive.xyz * _8401), _10635, _10636, _676.fa_layers_b.xyz, _10638, _10639, _676.fa_layers_a.w, _10641, _676.fa_layers_c.y, _676.fa_layers_d.xyz, _676.fa_tr_a.x, _676.fa_tr_a.y, _676.fa_tr_b.xyz, _676.fa_tr_a.z, _676.fa_layers_e.x, _676.fa_layers_e.y, _676.fa_layers_e.z, _676.fa_layers_f.xyz, _676.fa_layers_e.w, _10653 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1845 = rect.zw - rect.xy;\n    float2 _1849 = _1845 * atlas;\n    float2 _1853 = ddx * _1849;\n    float2 _1857 = ddy * _1849;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1845)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1853, _1853), dot(_1857, _1857)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1890 = _676.fa_counts.y < 0.5;\n    bool _1897;\n    if (!_1890)\n    {\n        _1897 = _676.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1897 = _1890;\n    }\n    if (_1897)\n    {\n        return;\n    }\n    float3 _1903 = dfdx(world_pos);\n    float3 _1906 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1910 = fa_cluster_texel(param, _676, fa_light_tex, fa_shadow_smp);\n    int _1914 = int(_1910.w);\n    if (_1914 < 1)\n    {\n        return;\n    }\n    int _1924 = int(_676.fa_counts.y + 0.5);\n    int param_1 = _1924;\n    float4 _1928 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1931 = _1928.yz;\n    int _1935 = int(_1928.w);\n    int param_2 = _1924 + 1;\n    float4 _1940 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1941 = _1940.x;\n    int _1947 = int(_676.fa_counts.w + 0.5) - 1;\n    int _1951 = int(_1910.z);\n    float3 _2216;\n    for (int k = 0; k < _1914; k++)\n    {\n        int _1964 = _1951 + k;\n        int param_3 = _1935 + (_1964 >> 2);\n        int _1981 = (_1924 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1964 & 3]) * 7);\n        int param_4 = _1981 + 6;\n        float4 _1986 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1986.w + 0.5) >> _1947) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1981;\n        float4 _2001 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1981 + 1;\n        float4 _2006 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1981 + 2;\n        float4 _2011 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2014 = _2001.xyz;\n        float _2019 = dot(_2014, world_pos) + _2001.w;\n        float3 _2021 = _2006.xyz;\n        float _2026 = dot(_2021, world_pos) + _2006.w;\n        float3 _2028 = _2011.xyz;\n        float _2033 = dot(_2028, world_pos) + _2011.w;\n        bool _2038 = abs(_2019) > 0.5;\n        bool _2046;\n        if (!_2038)\n        {\n            _2046 = abs(_2026) > 0.5;\n        }\n        else\n        {\n            _2046 = _2038;\n        }\n        bool _2054;\n        if (!_2046)\n        {\n            _2054 = abs(_2033) > 0.5;\n        }\n        else\n        {\n            _2054 = _2046;\n        }\n        if (_2054)\n        {\n            continue;\n        }\n        float _2069 = fast::clamp(dot(geo_normal, fast::normalize(_2028)) * _1986.z, 0.0, 1.0);\n        if (_2069 <= 0.0)\n        {\n            continue;\n        }\n        float _2089 = (fast::clamp((0.5 - abs(_2033)) * 10.0, 0.0, 1.0) * _2069) * _1986.x;\n        float2 _2097 = float2(_2019 + 0.5, 0.5 - _2026);\n        float2 _2107 = float2(dot(_2014, _1903), dot(_2021, _1903));\n        float2 _2117 = float2(dot(_2014, _1906), dot(_2021, _1906));\n        int param_8 = _1981 + 5;\n        float4 _2122 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1981 + 3;\n        float4 _2127 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1981 + 4;\n        float4 _2132 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2122.xyz;\n        bool _2142 = _2127.z > _2127.x;\n        if (_2142)\n        {\n            float4 param_11 = _2127;\n            float2 param_12 = _2097;\n            float2 param_13 = _1931;\n            float2 param_14 = _2107;\n            float2 param_15 = _2117;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1941 > 0.5) && (_1941 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2168 = fa_dc_to_linear(param_16);\n                float4 _10730 = tx;\n                _10730.x = _2168.x;\n                _10730.y = _2168.y;\n                _10730.z = _2168.z;\n                tx = _10730;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2089 * tex_a) * _2122.w, 0.0, 1.0)));\n        if (_2132.z > _2132.x)\n        {\n            float4 param_17 = _2132;\n            float2 param_18 = _2097;\n            float2 param_19 = _1931;\n            float2 param_20 = _2107;\n            float2 param_21 = _2117;\n            float4 _2212 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1941 > 1.5)\n            {\n                float3 param_22 = _2212.xyz;\n                float3 _2222 = fa_dc_to_srgb(param_22);\n                _2216 = _2222;\n            }\n            else\n            {\n                _2216 = _2212.xyz;\n            }\n            float3 _2231 = (_2216 * 2.0) - float3(1.0);\n            float2 _2236 = _2231.xy * _1986.y;\n            float3 _2258 = (fast::normalize(_2014) * _2236.x) + (fast::normalize(_2021) * _2236.y);\n            float3 _2261 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2261, fast::normalize((_2261 * fast::max(_2231.z, 0.0500000007450580596923828125)) + (_2258 - (_2261 * dot(_2261, _2258)))), float3(fast::clamp(_2089 * (_2142 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, constant fa_mesh_fs_params& _676)\n{\n    float _8515 = fast::clamp(_676.fa_weather.x, 0.0, 1.0);\n    float _8519 = fast::clamp(_676.fa_weather.y, 0.0, 1.0);\n    if ((_8515 <= 0.0) && (_8519 <= 0.0))\n    {\n        return;\n    }\n    float3 _8531 = s.normal;\n    float _8535 = _8519 * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8531).y);\n    float _8538 = s.metallic;\n    float _8540 = 1.0 - fast::clamp(_8538, 0.0, 1.0);\n    float _8544 = 1.0 - _8535;\n    float _8545 = _8515 * _8544;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8545) * _8540));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8545);\n    float _8568 = (0.300000011920928955078125 * _8545) * _8540;\n    if (_8568 > s.clearcoat)\n    {\n        s.clearcoat = _8568;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    s.albedo = mix(s.albedo, float3((_676.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8535 * 0.949999988079071044921875));\n    s.metallic *= _8544;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8535);\n    s.clearcoat *= _8544;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4873 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4881 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4884 = int(_4873);\n    int _4887 = int(_4881);\n    float _4897 = _4881 - float(_4887);\n    int _4952 = (_4884 * 9) + _4887;\n    int _4972 = ((_4884 + 1) * 9) + _4887;\n    return mix(mix(_4948[_4952], _4948[_4952 + 1], _4897), mix(_4948[_4972], _4948[_4972 + 1], _4897), _4873 - float(_4884));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _10539 = false;\n    float _10540 = 1.0;\n    float _10541 = 1.0;\n    float _10542 = 1.0;\n    float _10543 = 0.0;\n    float _10544 = 0.0;\n    float _10545 = 0.0;\n    float _10546 = 0.0;\n    float _10548 = 1.0;\n    bool _10549 = false;\n    float3 _10550 = float3(0.0);\n    float _10551 = 1.0;\n    float _10552 = 1.0;\n    float _10553 = 1.0;\n    float _10554 = 0.0;\n    float _10555 = 0.0;\n    float3 _10556 = float3(1.0, 0.0, 0.0);\n    float3 _10557 = float3(0.0, 0.0, 1.0);\n    float _10558 = 1.0;\n    float _10559 = 1.0;\n    bool _10560 = false;\n    float _10561 = 0.0;\n    float3 _10562 = float3(1.0, 0.0, 0.0);\n    float _10563 = 0.0;\n    float _10564 = 0.0;\n    float3 _10565 = float3(1.0);\n    float _10566 = 0.0;\n    float _5032 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5036 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5041 = (_5032 != 1.0) || (_5036 != 1.5);\n    bool _5050;\n    if (!_5041)\n    {\n        _5050 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5050 = _5041;\n    }\n    if (_5050)\n    {\n        float _5058 = (_5036 - 1.0) / (_5036 + 1.0);\n        f0 = mix(fast::min(float3(_5058 * _5058) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5032, s.albedo, float3(metallic));\n        _10540 = mix(_5032, 1.0, metallic);\n        _10539 = true;\n    }\n    float _5085 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5085 > 0.0)\n    {\n        float _5093 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10543 = _5085;\n        _10544 = _5093;\n        float _5100 = _5093 * _5093;\n        _10545 = _5100;\n        _10546 = _5100 * _5100;\n        float _5112 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10548 = _5112;\n        _10541 = 1.0 - (_5085 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5112, 0.0, 1.0), 5.0))));\n        _10539 = true;\n    }\n    float3 _5131 = fast::max(s.sheen_color, float3(0.0));\n    float _5140 = fast::max(_5131.x, fast::max(_5131.y, _5131.z));\n    if (_5140 > 0.0)\n    {\n        float _5148 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10549 = true;\n        _10550 = _5131;\n        _10551 = _5148;\n        _10552 = _5148 * _5148;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5148;\n        float _5165 = fa_sheen_albedo(param, param_1);\n        _10554 = _5165;\n        _10553 = 1.0 - fast::min(_5140 * _5165, 1.0);\n        _10539 = true;\n    }\n    _10542 = _10541 * _10553;\n    float _5184 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5184 != 0.0)\n    {\n        float3 _5199 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5199;\n        if (dot(_5199, _5199) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5215 = t;\n        float3 _5216 = fast::normalize(_5215);\n        t = _5216;\n        float3 _5241 = fast::normalize((_5216 * cos(s.anisotropy_rotation)) + ((cross(n, _5216) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10556 = _5241;\n        _10557 = cross(n, _5241);\n        float _5251 = roughness * roughness;\n        float _5257 = mix(_5251, 1.0, _5184 * _5184);\n        bool _5259 = _5184 > 0.0;\n        _10558 = _5259 ? _5257 : _5251;\n        _10559 = _5259 ? _5251 : _5257;\n        _10555 = _5184;\n        _10539 = true;\n    }\n    float _5276 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5276 > 0.0)\n    {\n        float3 _5291 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5291;\n        if (dot(_5291, _5291) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5306 = t_1;\n        float3 _5307 = fast::normalize(_5306);\n        t_1 = _5307;\n        float3 _5316 = cross(n, _5307) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10562 = fast::normalize((t_1 * s.hair_flow.x) + (_5316 * s.hair_flow.y));\n        }\n        else\n        {\n            _10562 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5316 * sin(s.anisotropy_rotation)));\n        }\n        _10560 = true;\n        _10561 = _5276;\n        _10563 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _10564 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10565 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _10566 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5276;\n        _10539 = true;\n    }\n    return FaLayers{ short(_10539), _10540, _10541, _10542, _10543, _10544, _10545, _10546, i.world_normal, _10548, short(_10549), _10550, _10551, _10552, _10553, _10554, _10555, _10556, _10557, _10558, _10559, short(_10560), _10561, _10562, _10563, _10564, _10565, _10566 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _676, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_676.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4028 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4028;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _676)\n{\n    return 1.0 + (3.0 * fast::clamp(_676.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _676, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4684 = (1.0 - _676.fa_rpa_tile.w) - _676.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4689 = _676.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4684 > 0.0005000000237487256526947021484375)\n    {\n        if (_4689)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _676.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _676, fa_env_smp, fa_probe_atlas) * _4684;\n            }\n        }\n        else\n        {\n            amb = _676.fa_ambient.xyz * _4684;\n        }\n    }\n    bool _4740 = _676.fa_rpa_tile.w > 0.0;\n    if (_4740)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _676.fa_rpa_tile.xy;\n            float param_4 = _676.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _676, fa_env_smp, fa_probe_atlas) * _676.fa_rpa_tile.w);\n        }\n    }\n    bool _4771 = _676.fa_rpb_tile.w > 0.0;\n    if (_4771)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _676.fa_rpb_tile.xy;\n            float param_7 = _676.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _676, fa_env_smp, fa_probe_atlas) * _676.fa_rpb_tile.w);\n        }\n    }\n    if ((_4689 || _4740) || _4771)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_676);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4048 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4051 = _4048.x;\n    float _4053 = _4048.z;\n    float2 e = float2(_4051, _4053);\n    if (_4048.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4053)) * ((_4051 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4051)) * ((_4053 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _8623 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _8628 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _8633 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _8638 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _8641 = _8638.z < 0.5;\n    bool _8649;\n    if (!_8641)\n    {\n        _8649 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _8649 = _8641;\n    }\n    if (_8649)\n    {\n        return float3(0.0);\n    }\n    float _8656 = fast::max(_8623.w, 9.9999997473787516355514526367188e-05);\n    float3 _8659 = _8628.xyz;\n    float3 _8663 = _8623.xyz;\n    float3 _8667 = (fa_world_pos - _8663) / float3(_8656);\n    float3 _8676 = fast::min(_8667 + float3(0.5), (_8659 - float3(0.5)) - _8667);\n    float _8685 = fast::min(_8676.x, fast::min(_8676.y, _8676.z));\n    if (!(_8685 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _8700 = _8659 - float3(1.0);\n    float3 _8701 = fast::clamp(_8667, float3(0.0), _8700);\n    float3 _8709 = fast::min(floor(_8701), fast::max(_8659 - float3(2.0), float3(0.0)));\n    float3 _8713 = _8701 - _8709;\n    float3 _8724 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8656));\n    int _8729 = int(_8633.y + 0.5);\n    float _8734 = 0.3257350027561187744140625 * n.y;\n    float _8738 = 0.3257350027561187744140625 * n.z;\n    float _8742 = 0.3257350027561187744140625 * n.x;\n    float _8749 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8756 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8765 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8772 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8785 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _8792 = 8 + int(_8638.w);\n    float _8819;\n    float _8832;\n    float _8846;\n    for (int k = 0; k < _8792; k++)\n    {\n        float _8805 = float(k & 1);\n        float _8809 = float((k >> 1) & 1);\n        float _8813 = float((k >> 2) & 1);\n        if (_8805 > 0.5)\n        {\n            _8819 = _8713.x;\n        }\n        else\n        {\n            _8819 = 1.0 - _8713.x;\n        }\n        if (_8809 > 0.5)\n        {\n            _8832 = _8713.y;\n        }\n        else\n        {\n            _8832 = 1.0 - _8713.y;\n        }\n        if (_8813 > 0.5)\n        {\n            _8846 = _8713.z;\n        }\n        else\n        {\n            _8846 = 1.0 - _8713.z;\n        }\n        float _8856 = (_8819 * _8832) * _8846;\n        if (!(_8856 > 0.0))\n        {\n            continue;\n        }\n        float3 _8869 = fast::min(_8709 + float3(_8805, _8809, _8813), _8700);\n        int _8889 = int(((_8633.x + _8869.x) + (_8628.x * (_8869.y + (_8628.y * _8869.z)))) + 0.5);\n        float2 _8904 = float2(float(_8889 % _8729) * 10.0, 1024.0 + (float(_8889 / _8729) * 11.0));\n        float2 param_4 = _8904 + float2(9.5, 10.5);\n        float4 _8912 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _8915 = _8912.y < 0.5;\n        bool _8924;\n        if (!_8915)\n        {\n            _8924 = _8912.x > _8638.y;\n        }\n        else\n        {\n            _8924 = _8915;\n        }\n        if (_8924)\n        {\n            continue;\n        }\n        float3 _8936 = _8724 - (_8663 + (_8869 * _8656));\n        float _8939 = length(_8936);\n        float3 _8945 = _8936 / float3(fast::max(_8939, 9.9999997473787516355514526367188e-05));\n        float _8955 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_8945, n) + 1.0) * 0.5);\n        float w = _8856 * (_8955 * _8955);\n        float3 param_5 = _8945;\n        float2 param_6 = (_8904 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _8974 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _8981 = _8939 / fast::max(_8633.z, 9.9999997473787516355514526367188e-05);\n        float _8984 = _8974.x;\n        if (_8981 > _8984)\n        {\n            float _8997 = fast::max(_8974.y - (_8984 * _8984), 0.0);\n            float _9002 = _8981 - _8984;\n            float _9011 = _8997 / fast::max(_8997 + (_9002 * _9002), 9.9999999600419720025001879548654e-13);\n            w *= ((_9011 * _9011) * _9011);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _8904 + float2(0.5, 10.5);\n        float2 param_8 = _8904 + float2(1.5, 10.5);\n        float2 param_9 = _8904 + float2(2.5, 10.5);\n        float2 param_10 = _8904 + float2(3.5, 10.5);\n        float2 param_11 = _8904 + float2(4.5, 10.5);\n        float2 param_12 = _8904 + float2(5.5, 10.5);\n        float2 param_13 = _8904 + float2(6.5, 10.5);\n        float2 param_14 = _8904 + float2(7.5, 10.5);\n        float2 param_15 = _8904 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _8734)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _8738)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _8742)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _8749)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _8756)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _8765)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _8772)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _8785)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_8685 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9136;\n    if (_676.fa_gi.z > 0.5)\n    {\n        _9136 = _8638.x;\n    }\n    else\n    {\n        _9136 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_8633.w * _9136);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _9160 = fast::normalize(_676.fa_camera_pos.xyz - fa_world_pos);\n    int _9165 = int(_676.fa_gi.x + 0.5);\n    int _9170 = int(_676.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9170) && (k < 8); k++)\n    {\n        int param = _9165 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9160;\n        float3 _9195 = fa_gi_grid(param, param_1, param_2, param_3, _676, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9200 = param_3 * left;\n        acc += (_9195 * _9200);\n        left -= _9200;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_676.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9229 = fa_gi_light(param, param_1, _676, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9229;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _676, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_676.fa_gi_px.x > 0.5)\n    {\n        float4 _9271 = float4(fa_world_pos, 1.0);\n        float2 _9290 = float2(dot(_676.fa_ct_vpx, _9271), dot(_676.fa_ct_vpy, _9271)) / float2(fast::max(dot(_676.fa_ct_vpw, _9271), 9.9999997473787516355514526367188e-05));\n        float _9299;\n        if (_676.fa_ct_a.y > 0.5)\n        {\n            _9299 = (_9290.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9299 = 0.5 - (_9290.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_9290.x * 0.5) + 0.5, _9299) * _676.fa_ct_a.zw), int2(0), int2(_676.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_676.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _676.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _676, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_676.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _676, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_676.fa_cl_info.x) + int(_676.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _676, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _676)\n{\n    return li * ((_676.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _676) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6847;\n    if (fa_lm.z > 0.5)\n    {\n        _6847 = 0.0;\n    }\n    else\n    {\n        _6847 = 1.0 - fast::clamp(_676.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6858 = _6847 < 1.0;\n    bool _6864;\n    if (_6858)\n    {\n        int param = li;\n        _6864 = fa_light_baked(param, _676, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6864 = _6858;\n    }\n    return _6864 ? _6847 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _676) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _863 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _876 = (c - (ru * hx)) - p;\n        float3 _882 = ru * (2.0 * hx);\n        float _888 = fast::max(dot(_882, _882), 9.9999999392252902907785028219223e-09);\n        float _892 = dot(_876, _882);\n        float t = fast::clamp((-_892) / _888, 0.0, 1.0);\n        if (_863)\n        {\n            float _907 = dot(r, _882);\n            float _913 = _888 - (_907 * _907);\n            if (abs(_913) > (9.9999997473787516355514526367188e-06 * _888))\n            {\n                t = fast::clamp(((dot(r, _876) * _907) - _892) / _913, 0.0, 1.0);\n            }\n        }\n        return (p + _876) + (_882 * t);\n    }\n    float3 q = p;\n    float _945 = dot(r, axis);\n    bool _953;\n    if (_863)\n    {\n        _953 = abs(_945) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _953 = _863;\n    }\n    if (_953)\n    {\n        float _963 = dot(c - p, axis) / _945;\n        if (_963 > 0.0)\n        {\n            q = p + (r * _963);\n        }\n    }\n    float3 _976 = q - c;\n    float2 xy = float2(dot(_976, ru), dot(_976, uu));\n    if (shape > 0.5)\n    {\n        float _991 = length(xy);\n        if (_991 > hx)\n        {\n            xy *= (hx / _991);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _625 = abs(d);\n    float _627 = _625.x;\n    float _629 = _625.y;\n    bool _630 = _627 >= _629;\n    bool _638;\n    if (_630)\n    {\n        _638 = _627 >= _625.z;\n    }\n    else\n    {\n        _638 = _630;\n    }\n    int _639;\n    if (_638)\n    {\n        _639 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _653;\n        if (_629 >= _625.z)\n        {\n            _653 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _653 = (d.z > 0.0) ? 4 : 5;\n        }\n        _639 = _653;\n    }\n    return _639;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _783 = dot(d, right);\n    float _787 = dot(d, up);\n    float _798;\n    if (((_783 * _783) + (_787 * _787)) > 1.0000000133514319600180897396058e-10)\n    {\n        _798 = precise::atan2(_787, _783) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _798 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_798 - floor(_798)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1029 = fa_light_base(param, _676);\n    bool _1033 = _676.fa_ambient.w > 4.5;\n    int param_1 = _1029;\n    float4 _1037 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1029 + 1;\n    float4 _1042 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1045 = _1042.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1057 = _1033 && (_1045 > 2.5);\n    fa_light_is_area = _1057;\n    bool _1059 = _1045 < 0.5;\n    float3 l;\n    if (_1059)\n    {\n        l = fast::normalize(_1037.xyz);\n        if (_1033)\n        {\n            int param_3 = _1029 + 6;\n            float4 _1073 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1073.z > 0.5)\n            {\n                int param_4 = _1029 + 4;\n                float4 _1083 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1029 + 5;\n                float4 _1088 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1073.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1083.xyz) * _1083.w, (-dot(world_pos, _1088.xyz)) * _1088.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1118 = _1037.xyz;\n        float3 _1120 = _1118 - world_pos;\n        float3 to_light = _1120;\n        float _1123 = length(_1120);\n        float reach = _1123;\n        bool front = true;\n        if (_1057)\n        {\n            int param_8 = _1029 + 7;\n            reach = fast::max(_1123 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1029 + 4;\n            float4 _1147 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1029 + 5;\n            float4 _1152 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1029 + 6;\n            float4 _1157 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1158 = _1157.w;\n            int param_12 = _1029 + 2;\n            float3 _1165 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1167 = _1158 > 1.5;\n            bool _1175;\n            if (!_1167)\n            {\n                _1175 = dot(_1165, to_light) < 0.0;\n            }\n            else\n            {\n                _1175 = _1167;\n            }\n            front = _1175;\n            float3 r = float3(0.0);\n            float3 _1184 = _676.fa_camera_pos.xyz - world_pos;\n            bool _1188 = dot(n, n) > 0.5;\n            bool _1196;\n            if (_1188)\n            {\n                _1196 = dot(_1184, _1184) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1196 = _1188;\n            }\n            if (_1196)\n            {\n                r = reflect(-fast::normalize(_1184), fast::normalize(n));\n            }\n            float3 param_13 = _1118;\n            float3 param_14 = _1165;\n            float3 param_15 = _1147.xyz;\n            float3 param_16 = _1152.xyz;\n            float param_17 = _1147.w;\n            float param_18 = _1152.w;\n            float param_19 = _1158;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1232 = length(to_light);\n        dist = _1232;\n        l = to_light / float3(fast::max(_1232, 9.9999997473787516355514526367188e-05));\n        float _1246 = reach / fast::max(_1037.w, 0.001000000047497451305389404296875);\n        float _1252 = fast::clamp(1.0 - (_1246 * _1246), 0.0, 1.0);\n        float _1254;\n        if (front)\n        {\n            _1254 = _1252 * _1252;\n        }\n        else\n        {\n            _1254 = 0.0;\n        }\n        atten = _1254;\n        bool _1265 = _1045 < 2.5;\n        if ((_1045 > 1.5) && _1265)\n        {\n            int param_22 = _1029 + 2;\n            float4 _1273 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1283 = _1273.w;\n            int param_23 = _1029 + 3;\n            float4 _1288 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1289 = _1288.x;\n            float cos_inner = _1289;\n            if (_1289 > 1.5)\n            {\n                cos_inner = mix(_1283, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1283, cos_inner, dot(-l, fast::normalize(_1273.xyz)));\n        }\n        if (_1033 && (_1045 < 1.5))\n        {\n            int param_24 = _1029 + 6;\n            float4 _1313 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1313.z > 0.5)\n            {\n                float3 _1321 = -to_light;\n                int param_25 = _1029 + 4;\n                int param_26 = _1029 + 5;\n                float3 _1335 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1339 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1348 = float3(dot(_1321, _1335), dot(_1321, _1339), dot(_1321, cross(_1335, _1339)));\n                float3 param_27 = _1348;\n                int _1352 = fa_cube_face(param_27);\n                int param_28 = _1352;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1379 = float2(dot(_1348, cross(param_29, param_30)), dot(_1348, param_30)) / float2(fast::max(dot(_1348, param_29), 9.9999997473787516355514526367188e-05));\n                int _1383 = _1352 / 3;\n                float2 param_31 = _1313.xy + (float2(float(_1352 - (_1383 * 3)), float(_1383)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1379.x), 0.5 - (0.5 * _1379.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1029 + 7;\n            float4 _1413 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1413.z > 0.5)\n            {\n                int param_34 = _1029 + 2;\n                int param_35 = _1029 + 4;\n                int param_36 = _1029 + 5;\n                float2 param_37 = _1413.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1033 && _1265)\n            {\n                int param_42 = _1029 + 6;\n                float4 _1460 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1029 + 7;\n                float4 _1465 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1468 = _1460.z > 0.5;\n                bool _1475;\n                if (!_1468)\n                {\n                    _1475 = _1465.z > 0.5;\n                }\n                else\n                {\n                    _1475 = _1468;\n                }\n                if (_1475)\n                {\n                    int param_44 = _1029 + 2;\n                    float4 _1482 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1486 = fast::normalize(_1482.xyz);\n                    int param_45 = _1029 + 4;\n                    float4 _1491 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1029 + 5;\n                    float4 _1496 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1468)\n                    {\n                        float3 _1504 = -to_light;\n                        float _1511 = _1482.w;\n                        float _1527 = 0.5 / fast::max(dot(_1504, _1486) * (sqrt(fast::max(1.0 - (_1511 * _1511), 0.0)) / fast::max(_1511, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1460.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1504, _1491.xyz) * _1527), 0.5 - (dot(_1504, _1496.xyz) * _1527));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1465.z > 0.5)\n                    {\n                        float2 param_49 = _1465.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1486;\n                        float3 param_52 = _1491.xyz;\n                        float3 param_53 = _1496.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10527 = _1042.xyz * atten;\n    if (_1033)\n    {\n        _10527 *= fa_light_tint;\n    }\n    int _1596;\n    if (_1059)\n    {\n        _1596 = 0;\n    }\n    else\n    {\n        _1596 = ((_1045 > 1.5) && (_1045 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _10527, atten, 1.0, dist, _1596 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2338)\n{\n    float _2328;\n    if (i == 0)\n    {\n        _2328 = _2338.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2344;\n        if (i == 1)\n        {\n            _2344 = _2338.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2352;\n            if (i == 2)\n            {\n                _2352 = _2338.fa_shadow_split.z;\n            }\n            else\n            {\n                _2352 = _2338.fa_shadow_split.w;\n            }\n            _2344 = _2352;\n        }\n        _2328 = _2344;\n    }\n    return _2328;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2385 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2389;\n    if (conv.x < 0.5)\n    {\n        _2389 = _2385;\n    }\n    else\n    {\n        _2389 = (conv.y * conv.z) / (conv.z - (_2385 * (conv.z - conv.y)));\n    }\n    return _2389;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2338, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2435 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2441 = float2(cos(_2435), sin(_2435));\n    float2 dir = _2441;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2450;\n        if (k < 0.0)\n        {\n            _2450 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2450 = k;\n        }\n        float _2469 = fast::clamp((_2450 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2488 = sqrt((float(i) + 0.5) * 0.0625) * _2469;\n            float2 param_3 = uv + (dir * (_2338.fa_shadow_bias.zw * _2488));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2502 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2502 < (zr - (_2488 * plane)))\n            {\n                sum += _2502;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2530 = sum / cnt;\n        float _2540;\n        if (k < 0.0)\n        {\n            _2540 = (-k) / fast::max(_2530, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2540 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2530, 0.0) * unit) * _2540) / texel_m, 1.5, 16.0);\n        dir = _2441;\n    }\n    float lit = 0.0;\n    int _2566 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2566; i_1++)\n    {\n        float _2585 = sqrt((float(i_1) + 0.5) / float(_2566)) * radius;\n        float2 param_7 = uv + (dir * (_2338.fa_shadow_bias.zw * _2585));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2585 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2566);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2338, texture2d<float> fa_shadow_tex)\n{\n    float _2631 = fast::max(_2338.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2636 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2642 = sqrt(1.0 - (_2636 * _2636));\n    float _2650 = fast::min(_2642 / fast::max(_2636, 0.20000000298023223876953125), 4.0);\n    float _2655;\n    if (_2338.fa_shadow_bias.y > 0.0)\n    {\n        _2655 = _2338.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2655 = 1.5 * _2338.fa_shadow_info[ci].x;\n    }\n    float4 _2680 = _2338.fa_shadow_mat[ci] * float4(world + (n * (_2655 * _2642)), 1.0);\n    float _2687 = _2680.x;\n    bool _2690 = _2687 < _2338.fa_shadow_rect[ci].x;\n    bool _2699;\n    if (!_2690)\n    {\n        _2699 = _2687 > _2338.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2699 = _2690;\n    }\n    bool _2708;\n    if (!_2699)\n    {\n        _2708 = _2680.y < _2338.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2708 = _2699;\n    }\n    bool _2717;\n    if (!_2708)\n    {\n        _2717 = _2680.y > _2338.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2717 = _2708;\n    }\n    bool _2724;\n    if (!_2717)\n    {\n        _2724 = _2680.z > 1.0;\n    }\n    else\n    {\n        _2724 = _2717;\n    }\n    if (_2724)\n    {\n        return -1.0;\n    }\n    float _2732;\n    if (_2338.fa_shadow_bias.x > 0.0)\n    {\n        _2732 = _2338.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2732 = 1.5 * _2338.fa_shadow_info[ci].x;\n    }\n    float2 param = _2680.xy;\n    float4 param_1 = _2338.fa_shadow_rect[ci];\n    float param_2 = _2680.z - ((_2732 * (1.0 + (0.5 * _2650))) / _2631);\n    float param_3 = _2338.fa_shadow_info[ci].x;\n    float param_4 = _2631;\n    float param_5 = _2631 * 0.25;\n    float param_6 = ((_2338.fa_shadow_info[ci].x * fast::min(_2650, 3.0)) * 0.5) / _2631;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2338.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2338.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2338, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _676, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2338, texture2d<float> fa_shadow_tex)\n{\n    if (_676.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3110 = int(_2338.fa_shadow_cfg.x + 0.5);\n    if (_3110 < 1)\n    {\n        return 1.0;\n    }\n    float _3125 = dot(world - _2338.fa_shadow_eye.xyz, _2338.fa_shadow_fwd.xyz);\n    int param = _3110 - 1;\n    if (_3125 > fa_shadow_split_at(param, _2338))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3137 = _3110 > 1;\n    bool _3144;\n    if (_3137)\n    {\n        _3144 = _3125 > _2338.fa_shadow_split.x;\n    }\n    else\n    {\n        _3144 = _3137;\n    }\n    if (_3144)\n    {\n        ci = 1;\n    }\n    bool _3148 = _3110 > 2;\n    bool _3155;\n    if (_3148)\n    {\n        _3155 = _3125 > _2338.fa_shadow_split.y;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        ci = 2;\n    }\n    bool _3159 = _3110 > 3;\n    bool _3166;\n    if (_3159)\n    {\n        _3166 = _3125 > _2338.fa_shadow_split.z;\n    }\n    else\n    {\n        _3166 = _3159;\n    }\n    if (_3166)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3177 = min(_3110, 4);\n    float _3218;\n    for (int c = ci; c < _3177; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3197 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2338, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3197;\n            break;\n        }\n        if (_3197 < 0.0)\n        {\n            continue;\n        }\n        s = _3197;\n        ci = c;\n        if (_2338.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3218 = fa_shadow_split_at(param_5, _2338);\n            }\n            else\n            {\n                _3218 = _2338.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3237 = _2338.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2338) - _3218, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3125 - (fa_shadow_split_at(param_7, _2338) - _3237)) / _3237, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3269;\n        if ((ci + 1) < _3110)\n        {\n            _3269 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3269 = 1.0;\n        }\n        s = mix(s, _3269, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _676, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2338, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3377 = _676.fa_ct_b.y > 0.5;\n    bool _3383;\n    if (_3377)\n    {\n        _3383 = _676.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3383 = _3377;\n    }\n    if (_3383)\n    {\n        float _3397 = dot(_676.fa_ct_fwd.xyz, fa_world_pos) + _676.fa_ct_fwd.w;\n        float4 _3405 = float4(fa_world_pos, 1.0);\n        float _3411 = dot(_676.fa_ct_vpw, _3405);\n        if (_3411 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3430 = float2(dot(_676.fa_ct_vpx, _3405), dot(_676.fa_ct_vpy, _3405)) / float2(_3411);\n            float _3435 = (_3430.x * 0.5) + 0.5;\n            float _3439;\n            if (_676.fa_ct_a.y > 0.5)\n            {\n                _3439 = (_3430.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3439 = 0.5 - (_3430.y * 0.5);\n            }\n            bool _3455 = _3435 >= 0.0;\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3435 < 1.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3439 >= 0.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            bool _3473;\n            if (_3467)\n            {\n                _3473 = _3439 < 1.0;\n            }\n            else\n            {\n                _3473 = _3467;\n            }\n            if (_3473)\n            {\n                float4 _3498 = fa_screen_tex.read(uint2(clamp(int2(float2(_3435, _3439) * _676.fa_ct_a.zw), int2(0), int2(_676.fa_ct_a.zw) - int2(1))), 0);\n                bool _3501 = _3498.w > 0.5;\n                bool _3517;\n                if (_3501)\n                {\n                    _3517 = abs(_3397 - _3498.x) <= (((0.00200000009499490261077880859375 * _3397) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3517 = _3501;\n                }\n                if (_3517)\n                {\n                    rt_hit = true;\n                    rt_vis = _3498.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3524 = !rt_hit;\n    bool _3531;\n    if (!_3524)\n    {\n        _3531 = _676.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3531 = _3524;\n    }\n    if (_3531)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _676, fa_shadow_smp, gl_FragCoord, _2338, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3547;\n        if (_676.fa_ct_b.z > 0.5)\n        {\n            _3547 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3547 = rt_vis;\n        }\n        return _3547;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3570 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3573 = _3570.w > 0.5;\n    bool _3583;\n    if (_3573)\n    {\n        _3583 = abs(d - _3570.x) <= tol;\n    }\n    else\n    {\n        _3583 = _3573;\n    }\n    if (_3583)\n    {\n        best = fast::min(best, mod(floor(_3570.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2338, texture2d<float> fa_shadow_tex)\n{\n    bool _2790 = _676.fa_pbr.z < 0.5;\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = _2338.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return 1.0;\n    }\n    int param = (int(_2338.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2810 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2811 = _2810.x;\n    if (_2811 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2820 = int(_2811 + 0.5);\n    int param_1 = _2820;\n    float4 _2824 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2820 + 1;\n    float4 _2829 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2832 = _2824.y;\n    if (_2832 > 0.0)\n    {\n        float _2849 = 1.0 - smoothstep(0.75 * _2832, _2832, length(world - _2338.fa_shadow_eye.xyz));\n        fade = _2849;\n        if (_2849 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2824.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2873 = (_2820 + 2) + (face * 6);\n    int param_4 = _2873;\n    int param_5 = _2873 + 1;\n    int param_6 = _2873 + 3;\n    float4 _2887 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2873 + 4;\n    float4 _2892 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2873 + 5;\n    float4 _2897 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2909 = _2897.x * fast::max(dot(_2887, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2914 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2937 = fast::clamp(dot(n, _2887.xyz), -1.0, 1.0);\n    float _2956 = fast::min(sqrt(1.0 - (_2937 * _2937)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2887, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2959 = _2829.y;\n    float _2961;\n    if (_2959 > 0.0)\n    {\n        _2961 = _2959;\n    }\n    else\n    {\n        _2961 = 1.5 * _2909;\n    }\n    float4 _2981 = float4(world + (n * (_2961 * sqrt(1.0 - (_2914 * _2914)))), 1.0);\n    float _2985 = dot(_2887, _2981);\n    float _2988 = _2897.y;\n    if (_2985 < _2988)\n    {\n        return 1.0;\n    }\n    float2 _3003 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2981), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2981)) / float2(_2985);\n    float _3005 = _3003.x;\n    bool _3008 = _3005 < _2892.x;\n    bool _3017;\n    if (!_3008)\n    {\n        _3017 = _3005 > _2892.z;\n    }\n    else\n    {\n        _3017 = _3008;\n    }\n    bool _3026;\n    if (!_3017)\n    {\n        _3026 = _3003.y < _2892.y;\n    }\n    else\n    {\n        _3026 = _3017;\n    }\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3003.y > _2892.w;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    if (_3035)\n    {\n        return 1.0;\n    }\n    float _3041 = _2829.x;\n    float _3043;\n    if (_3041 > 0.0)\n    {\n        _3043 = _3041;\n    }\n    else\n    {\n        _3043 = 1.5 * _2909;\n    }\n    float2 param_9 = _3003;\n    float4 param_10 = _2892;\n    float param_11 = _2985 - (_3043 * (1.0 + (0.5 * _2956)));\n    float param_12 = _2909;\n    float param_13 = 1.0;\n    float param_14 = _2897.z * 0.25;\n    float param_15 = (_2909 * fast::min(_2956, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2988, _2897.z);\n    int param_17 = int(_2824.z + 0.5);\n    float param_18 = _2824.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2338, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2338, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3603 = _676.fa_ct_b.w > 0.5;\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = _676.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    bool _3615;\n    if (_3609)\n    {\n        _3615 = _2338.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3615 = _3609;\n    }\n    if (_3615)\n    {\n        int param = (int(_2338.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3627 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3628 = _3627.z;\n        if (_3628 > 0.5)\n        {\n            traced = true;\n            float _3641 = dot(_676.fa_ct_fwd.xyz, world) + _676.fa_ct_fwd.w;\n            float _3647 = ((0.00200000009499490261077880859375 * _3641) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3653 = float4(world, 1.0);\n            float _3658 = dot(_676.fa_ct_vpw, _3653);\n            if (_3658 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3675 = float2(dot(_676.fa_ct_vpx, _3653), dot(_676.fa_ct_vpy, _3653)) / float2(_3658);\n                float _3680 = (_3675.x * 0.5) + 0.5;\n                float _3684;\n                if (_676.fa_ct_a.y > 0.5)\n                {\n                    _3684 = (_3675.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3684 = 0.5 - (_3675.y * 0.5);\n                }\n                bool _3700 = _3680 >= 0.0;\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3680 < 1.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3684 >= 0.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                bool _3718;\n                if (_3712)\n                {\n                    _3718 = _3684 < 1.0;\n                }\n                else\n                {\n                    _3718 = _3712;\n                }\n                if (_3718)\n                {\n                    int2 _3725 = int2(_676.fa_ct_a.zw);\n                    int2 _3736 = clamp(int2(float2(_3680, _3684) * _676.fa_ct_a.zw), int2(0), _3725 - int2(1));\n                    float _3740;\n                    if (_3628 < 1.5)\n                    {\n                        _3740 = 1.0;\n                    }\n                    else\n                    {\n                        _3740 = (_3628 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3755 = fa_screen_tex.read(uint2(_3736), 0);\n                    bool _3758 = _3755.w > 0.5;\n                    bool _3768;\n                    if (_3758)\n                    {\n                        _3768 = abs(_3641 - _3755.x) <= _3647;\n                    }\n                    else\n                    {\n                        _3768 = _3758;\n                    }\n                    if (_3768)\n                    {\n                        best = mod(floor(_3755.z / _3740), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3736 + int2(-1);\n                        int2 param_2 = _3725;\n                        float param_3 = _3641;\n                        float param_4 = _3647;\n                        float param_5 = _3740;\n                        float param_6 = best;\n                        float _3794 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3794;\n                        int2 param_7 = _3736 + int2(0, -1);\n                        int2 param_8 = _3725;\n                        float param_9 = _3641;\n                        float param_10 = _3647;\n                        float param_11 = _3740;\n                        float param_12 = _3794;\n                        float _3809 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3809;\n                        int2 param_13 = _3736 + int2(1, -1);\n                        int2 param_14 = _3725;\n                        float param_15 = _3641;\n                        float param_16 = _3647;\n                        float param_17 = _3740;\n                        float param_18 = _3809;\n                        float _3824 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3824;\n                        int2 param_19 = _3736 + int2(-1, 0);\n                        int2 param_20 = _3725;\n                        float param_21 = _3641;\n                        float param_22 = _3647;\n                        float param_23 = _3740;\n                        float param_24 = _3824;\n                        float _3839 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3839;\n                        int2 param_25 = _3736 + int2(1, 0);\n                        int2 param_26 = _3725;\n                        float param_27 = _3641;\n                        float param_28 = _3647;\n                        float param_29 = _3740;\n                        float param_30 = _3839;\n                        float _3854 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3854;\n                        int2 param_31 = _3736 + int2(-1, 1);\n                        int2 param_32 = _3725;\n                        float param_33 = _3641;\n                        float param_34 = _3647;\n                        float param_35 = _3740;\n                        float param_36 = _3854;\n                        float _3869 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3869;\n                        int2 param_37 = _3736 + int2(0, 1);\n                        int2 param_38 = _3725;\n                        float param_39 = _3641;\n                        float param_40 = _3647;\n                        float param_41 = _3740;\n                        float param_42 = _3869;\n                        float _3884 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3884;\n                        int2 param_43 = _3736 + int2(1);\n                        int2 param_44 = _3725;\n                        float param_45 = _3641;\n                        float param_46 = _3647;\n                        float param_47 = _3740;\n                        float param_48 = _3884;\n                        float _3899 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3899;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3902 = !traced;\n    bool _3909;\n    if (!_3902)\n    {\n        _3909 = _676.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3909 = _3902;\n    }\n    if (_3909)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _676, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2338, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2338, texture2d<float> fa_screen_tex)\n{\n    bool _6061 = _676.fa_ct_a.x < 0.5;\n    bool _6068;\n    if (!_6061)\n    {\n        _6068 = _2338.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6068 = _6061;\n    }\n    if (_6068)\n    {\n        return 1.0;\n    }\n    int param = (int(_2338.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6081 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6082 = _6081.y;\n    float len = _6082;\n    if (_6082 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6094 = length(world - _676.fa_camera_pos.xyz);\n    float _6103 = 1.0 - smoothstep(0.5 * _676.fa_ct_b.x, _676.fa_ct_b.x, _6094);\n    if (_6103 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6109 = len;\n    float _6112 = fast::min(_6109, 0.89999997615814208984375 * dist);\n    len = _6112;\n    float _6117 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6094);\n    float _6122 = _6117 + (0.5 * _6112);\n    float3 _6128 = world + (gn * _6117);\n    float _6130 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _6191;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6145 = (float(k) + _6130) * 0.083333335816860198974609375;\n        float3 _6153 = _6128 + (l * (_6145 * len));\n        float4 _6159 = float4(_6153, 1.0);\n        float _6164 = dot(_676.fa_ct_vpw, _6159);\n        if (_6164 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6182 = float2(dot(_676.fa_ct_vpx, _6159), dot(_676.fa_ct_vpy, _6159)) / float2(_6164);\n        float _6186 = _6182.x * 0.5;\n        float _6187 = _6186 + 0.5;\n        if (_676.fa_ct_a.y > 0.5)\n        {\n            _6191 = (_6182.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6191 = 0.5 - (_6182.y * 0.5);\n        }\n        bool _6207 = _6187 < 0.0;\n        bool _6214;\n        if (!_6207)\n        {\n            _6214 = _6187 >= 1.0;\n        }\n        else\n        {\n            _6214 = _6207;\n        }\n        bool _6221;\n        if (!_6214)\n        {\n            _6221 = _6191 < 0.0;\n        }\n        else\n        {\n            _6221 = _6214;\n        }\n        bool _6228;\n        if (!_6221)\n        {\n            _6228 = _6191 >= 1.0;\n        }\n        else\n        {\n            _6228 = _6221;\n        }\n        if (_6228)\n        {\n            break;\n        }\n        float4 _6252 = fa_screen_tex.read(uint2(clamp(int2(float2(_6187, _6191) * _676.fa_ct_a.zw), int2(0), int2(_676.fa_ct_a.zw) - int2(1))), 0);\n        if (_6252.w < 0.5)\n        {\n            continue;\n        }\n        float _6270 = (dot(_676.fa_ct_fwd.xyz, _6153) + _676.fa_ct_fwd.w) - _6252.x;\n        if ((_6270 > _6117) && (_6270 < _6122))\n        {\n            occ = fast::max(occ, (1.0 - (_6145 * _6145)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6187, 0.5 - _6186), fast::min(_6191, 1.0 - _6191))));\n        }\n    }\n    return 1.0 - (occ * _6103);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2338, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6932 = fa_baked_keep(param, _676, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6932 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _676, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6958 = fa_light_sample_n(param_2, param_3, param_4, _676, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _10610 = _6958.color;\n    float _10611 = _6958.attenuation;\n    float _10612 = _6958.shadow;\n    bool _6961 = _6958.type == 0;\n    if (_6961 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6958.direction;\n        float _6972 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _676, fa_shadow_smp, gl_FragCoord, _2338, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _10612 = _6972;\n        _10610 *= _6972;\n    }\n    else\n    {\n        bool _6983 = _6958.type != 0;\n        bool _6989;\n        if (_6983)\n        {\n            _6989 = _10611 > 0.0;\n        }\n        else\n        {\n            _6989 = _6983;\n        }\n        if (_6989)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _676);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6958.direction;\n            float _7008 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _676, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2338, fa_shadow_tex, fa_screen_tex);\n            _10612 = _7008;\n            _10610 *= _7008;\n        }\n    }\n    bool _7018 = _676.fa_ct_a.x > 0.5;\n    bool _7024;\n    if (_7018)\n    {\n        _7024 = _10611 > 0.0;\n    }\n    else\n    {\n        _7024 = _7018;\n    }\n    if (_7024)\n    {\n        float _7031;\n        if (_6961)\n        {\n            _7031 = 1000000000.0;\n        }\n        else\n        {\n            _7031 = _6958._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6958.direction;\n        float param_18 = _7031;\n        float _7049 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _676, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2338, fa_screen_tex);\n        _10612 *= _7049;\n        _10610 *= _7049;\n    }\n    float _7062 = _10611;\n    float _7063 = _7062 * _6932;\n    _10611 = _7063;\n    float3 _7067 = _10610;\n    float3 _7068 = _7067 * _6932;\n    _10610 = _7068;\n    return LightSample{ _6958.direction, _7068, _7063, _10612, _6958._distance, _6958.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7102 = v - (n * dot(v, n));\n    float3 t = _7102;\n    float _7106 = dot(_7102, _7102);\n    float l2 = _7106;\n    if (_7106 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7116;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7116 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7116 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7116;\n        l2 = dot(_7116, _7116);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7503;\n    if ((j == 0) || (j == 7))\n    {\n        _7503 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7513;\n        if ((j == 3) || (j == 4))\n        {\n            _7513 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7513 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7503 = _7513;\n    }\n    float _7534;\n    if ((j == 1) || (j == 2))\n    {\n        _7534 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7543;\n        if ((j == 5) || (j == 6))\n        {\n            _7543 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7543 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7534 = _7543;\n    }\n    return (pc + (ex * _7503)) + (ey * _7534);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7151 = dot(a, a);\n    float _7155 = dot(b, b);\n    if ((_7151 < 1.0000000195414813782625560981111e-24) || (_7155 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7169 = a * rsqrt(_7151);\n    float3 _7174 = b * rsqrt(_7155);\n    float _7178 = dot(_7169, _7174);\n    float _7181 = abs(_7178);\n    float g = (((((((((((0.0416471660137176513671875 * _7181) - 0.1924748718738555908203125) * _7181) + 0.4179156124591827392578125) * _7181) - 0.616057217121124267578125) * _7181) + 0.777722418308258056640625) * _7181) - 0.999542415142059326171875) * _7181) + 1.570791721343994140625;\n    if (_7178 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7178 * _7178), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7169, _7174) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7238 = a.z > 0.0;\n    bool _7242 = b.z > 0.0;\n    if (_7238 && _7242)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7238 != _7242)\n        {\n            float3 _7277 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7277.z = 0.0;\n            if (_7238)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7277;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7277;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7277;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7277;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7326 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7352 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7378 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7404 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7326;\n    float3 param_1 = _7352;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7352;\n    float3 param_7 = _7378;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7378;\n    float3 param_13 = _7404;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7404;\n    float3 param_19 = _7326;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7572 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7590;\n    for (int k = 0; k < (2 * _7572); k++)\n    {\n        bool _7587 = k >= _7572;\n        if (_7587)\n        {\n            _7590 = k - _7572;\n        }\n        else\n        {\n            _7590 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7572 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7636 = 2 * _7590;\n            int param_4 = _7636 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7636 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7636 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7587));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7684 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7587)\n        {\n            float2 _10880 = sum;\n            _10880.y = _10880.y + _7684;\n            sum = _10880;\n        }\n        else\n        {\n            float2 _10883 = sum;\n            _10883.x = _10883.x + _7684;\n            sum = _10883;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7708 = fa_light_base(param, _676);\n    int param_1 = _7708;\n    int param_2 = _7708 + 1;\n    int param_3 = _7708 + 2;\n    int param_4 = _7708 + 4;\n    float4 _7730 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7708 + 5;\n    float4 _7735 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7708 + 6;\n    float4 _7740 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7741 = _7740.w;\n    float3 _7746 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7748 = _7741 < 1.5;\n    bool _7755;\n    if (_7748)\n    {\n        _7755 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7746) >= 0.0;\n    }\n    else\n    {\n        _7755 = _7748;\n    }\n    if (_7755)\n    {\n        return float3(0.0);\n    }\n    bool _7764 = (_7741 > 0.5) && _7748;\n    float _7768 = _7764 ? 1.0539000034332275390625 : 1.0;\n    float3 _7771 = _7730.xyz;\n    float _7773 = _7730.w;\n    float3 _7779 = _7735.xyz;\n    float _7781 = _7735.w;\n    float3 up = _7779 * (_7781 * _7768);\n    float _7787;\n    if (_7764)\n    {\n        _7787 = (3.1415927410125732421875 * _7773) * _7773;\n    }\n    else\n    {\n        _7787 = (4.0 * _7773) * _7781;\n    }\n    if (_7741 > 1.5)\n    {\n        float3 _7813 = cross(_7771, -_7746);\n        float3 perp = _7813;\n        float _7817 = dot(_7813, _7813);\n        float3 _7820;\n        if (_7817 > 1.0000000133514319600180897396058e-10)\n        {\n            _7820 = perp * rsqrt(_7817);\n        }\n        else\n        {\n            _7820 = _7779;\n        }\n        perp = _7820;\n        up = _7820 * _7781;\n    }\n    float _7841 = fast::max(_7787, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7851 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7851;\n    float3 param_10 = n;\n    float3 param_11 = _7746;\n    float3 param_12 = _7851;\n    float3 param_13 = n;\n    float3 param_14 = _7771 * (_7773 * _7768);\n    float3 param_15 = _7851;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7882 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _7882;\n    float2 param_21 = _7882 + float2(64.0, 0.0);\n    float4 _7892 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7741;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7904 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7904.x) + (((f0 * _7892.x) + ((float3(f90) - f0) * _7892.y)) * _7904.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7746, _7746)) + _7841) / _7841) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _676) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5672 = 1.0 / alpha;\n    return ((2.0 + _5672) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5672)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5707 = fast::max(dot(L.nc, l), 0.0);\n    float _5713 = fast::max(dot(L.nc, h), 0.0);\n    float _5722 = ((_5713 * _5713) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5722) * _5722)) * (0.5 / fast::max(mix((2.0 * _5707) * L.coat_ndv, _5707 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5707)) * _5707;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _676, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7941;\n    if (bool(L.sheen_on))\n    {\n        _7941 = L.sheen_scale;\n    }\n    else\n    {\n        _7941 = 1.0;\n    }\n    float3 result = base * (L.keep * _7941);\n    float3 _7954 = fast::normalize(l + v);\n    int param = li;\n    float3 _7965 = fa_light_rgb(param, _676, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _7974 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _7954), 0.0);\n        float param_3 = _7974;\n        float param_4 = ndv;\n        result += ((L.sheen * _7965) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7974)) * _7974) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7954;\n        float param_8 = fast::max(dot(v, _7954), 0.0);\n        result += (_7965 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5575 = tdh / at;\n    float _5579 = bdh / ab;\n    float _5591 = ((_5575 * _5575) + (_5579 * _5579)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5591) * _5591);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5775 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5779 = fast::max(_5775 * 0.25, 1.0);\n    float _5801 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5805 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5801) * powr(sqrt(fast::max(1.0 - (_5801 * _5801), 0.0)), _5775)) * (_5775 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5805) * powr(sqrt(fast::max(1.0 - (_5805 * _5805), 0.0)), _5779)) * (_5779 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5852 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5865 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5931 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5931) * _5931);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5865 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5852);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5865;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5865 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5852, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5852));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4837 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4840 = _4837.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4840 * _4840, exp2((-9.27999973297119140625) * ndv)) * _4840) + _4837.y)) + _4837.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4268 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4275 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4282 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4288 = dot(bx.xyz, d);\n    float _4292 = dot(by.xyz, d);\n    float _4296 = dot(bz.xyz, d);\n    float _4302;\n    if (_4288 > 9.9999999747524270787835121154785e-07)\n    {\n        _4302 = (1.0 - _4268) / _4288;\n    }\n    else\n    {\n        float _4316;\n        if (_4288 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4316 = ((-1.0) - _4268) / _4288;\n        }\n        else\n        {\n            _4316 = 1000000015047466219876688855040.0;\n        }\n        _4302 = _4316;\n    }\n    float tx = _4302;\n    float _4333;\n    if (_4292 > 9.9999999747524270787835121154785e-07)\n    {\n        _4333 = (1.0 - _4275) / _4292;\n    }\n    else\n    {\n        float _4346;\n        if (_4292 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4346 = ((-1.0) - _4275) / _4292;\n        }\n        else\n        {\n            _4346 = 1000000015047466219876688855040.0;\n        }\n        _4333 = _4346;\n    }\n    float ty = _4333;\n    float _4362;\n    if (_4296 > 9.9999999747524270787835121154785e-07)\n    {\n        _4362 = (1.0 - _4282) / _4296;\n    }\n    else\n    {\n        float _4375;\n        if (_4296 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4375 = ((-1.0) - _4282) / _4296;\n        }\n        else\n        {\n            _4375 = 1000000015047466219876688855040.0;\n        }\n        _4362 = _4375;\n    }\n    float _4387 = tx;\n    float _4390 = (_4387 > 0.0) ? _4387 : 1000000015047466219876688855040.0;\n    tx = _4390;\n    float _4391 = ty;\n    float _4394 = (_4391 > 0.0) ? _4391 : 1000000015047466219876688855040.0;\n    ty = _4394;\n    float _4404 = fast::min(_4390, fast::min(_4394, (_4362 > 0.0) ? _4362 : 1000000015047466219876688855040.0));\n    if (_4404 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4420 = (fa_world_pos + (d * _4404)) - posw.xyz;\n    float3 _4425;\n    if (dot(_4420, _4420) > 1.0000000133514319600180897396058e-10)\n    {\n        _4425 = fast::normalize(_4420);\n    }\n    else\n    {\n        _4425 = d;\n    }\n    return _4425;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4100;\n    if (lv == 0)\n    {\n        _4100 = 0.0;\n    }\n    else\n    {\n        _4100 = res + 2.0;\n    }\n    float _4110;\n    if (lv == 0)\n    {\n        _4110 = 0.0;\n    }\n    else\n    {\n        _4110 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4100, _4110)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4156;\n    if (res > 64.5)\n    {\n        _4156 = 5.0;\n    }\n    else\n    {\n        _4156 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4171 = fast::clamp(rough, 0.0, 1.0) * (_4156 - 1.0);\n    int _4178 = int(fast::min(floor(_4171), _4156 - 2.0));\n    float _4183 = _4171 - float(_4178);\n    float3 param = d;\n    float2 _4187 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4178;\n    float2 param_4 = _4187;\n    float3 _4197 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4183 < 0.00200000009499490261077880859375)\n    {\n        return _4197;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4178 + 1;\n    float2 param_8 = _4187;\n    return mix(_4197, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4183));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _676, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4451 = (1.0 - _676.fa_rpa_tile.w) - _676.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4455 = _4451 > 0.0005000000237487256526947021484375;\n    bool _4462;\n    if (_4455)\n    {\n        _4462 = _676.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4462 = _4455;\n    }\n    if (_4462)\n    {\n        float _4468 = rough * rough;\n        float _4499 = 0.60000002384185791015625 * _4468;\n        outc = mix(mix(_676.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_676.fa_env_horizon.xyz, _676.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4468)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4499, 0.0500000007450580596923828125 + _4499, d.y))), ((_676.fa_env_sky.xyz + _676.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4468 * 0.60000002384185791015625)) * _4451;\n    }\n    float4 _4563;\n    float4 _4584;\n    float4 _4598;\n    float4 _4612;\n    float4 _4626;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _676.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4451;\n        bool _4553;\n        if (_4455)\n        {\n            _4553 = _676.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4553 = _4455;\n        }\n        bool run = _4553;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4563 = _676.fa_rpa_tile;\n            }\n            else\n            {\n                _4563 = _676.fa_rpb_tile;\n            }\n            origin = _4563.xy;\n            res = _4563.z;\n            wgt = _4563.w;\n            run = _4563.w > 0.0;\n            if (t == 1)\n            {\n                _4584 = _676.fa_rpa_pos;\n            }\n            else\n            {\n                _4584 = _676.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4598 = _676.fa_rpa_bx;\n            }\n            else\n            {\n                _4598 = _676.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4612 = _676.fa_rpa_by;\n            }\n            else\n            {\n                _4612 = _676.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4626 = _676.fa_rpa_bz;\n            }\n            else\n            {\n                _4626 = _676.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4584;\n                float4 param_2 = _4598;\n                float4 param_3 = _4612;\n                float4 param_4 = _4626;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_676);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _676, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5395 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5395, _5395) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5395), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5423;\n            if (L.aniso >= 0.0)\n            {\n                _5423 = L.b;\n            }\n            else\n            {\n                _5423 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5423, v), _5423), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5454 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5454.x) + (float3(L.f90) * _5454.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5524 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5524.x) + _5524.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _676, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _676)\n{\n    return fast::max(floor(_676.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _676)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _676).y;\n    }\n    return float2(_676.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _676, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6374 = fa_xm_size(param, _676);\n    int param_1 = k;\n    float2 _6378 = fa_xm_origin(param_1, _676);\n    float2 _6384 = (uv * _6374) - float2(0.5);\n    float2 _6387 = fract(_6384);\n    float2 _6390 = floor(_6384);\n    float2 param_2 = _6374;\n    float2 param_3 = _6378;\n    float2 param_4 = _6390;\n    float2 param_5 = _6374;\n    float2 param_6 = _6378;\n    float2 param_7 = _6390 + float2(1.0, 0.0);\n    float2 param_8 = _6374;\n    float2 param_9 = _6378;\n    float2 param_10 = _6390 + float2(0.0, 1.0);\n    float2 param_11 = _6374;\n    float2 param_12 = _6378;\n    float2 param_13 = _6390 + float2(1.0);\n    float3 _6432 = float3(_6387.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6432), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6432), float3(_6387.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _676, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6451 = fast::max(_676.fa_tr_b.w - 1.0, 0.0);\n    float _6455 = fast::clamp(lod, 0.0, _6451);\n    int _6459 = int(floor(_6455));\n    int param = _6459;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _676, fa_shadow_smp, fa_screen_tex);\n    float _6469 = float(_6459);\n    float _6470 = _6455 - _6469;\n    bool _6472 = _6470 > 0.001000000047497451305389404296875;\n    bool _6479;\n    if (_6472)\n    {\n        _6479 = _6469 < _6451;\n    }\n    else\n    {\n        _6479 = _6472;\n    }\n    if (_6479)\n    {\n        int param_2 = _6459 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _676, fa_shadow_smp, fa_screen_tex), float3(_6470));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _676, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6505 = fa_env_brdf(param, param_1);\n    float3 _6529 = ((float3(1.0) - fast::clamp((f0 * _6505.x) + (float3(f90) * _6505.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6529;\n    float _6535 = fast::max(s.thickness, 0.0);\n    bool _6540 = _6535 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6540)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6535);\n    }\n    bool _6565 = _676.fa_tr_a.w > 1.5;\n    bool _6571;\n    if (_6565)\n    {\n        _6571 = _676.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6571 = _6565;\n    }\n    bool _6578;\n    if (!_6571)\n    {\n        _6578 = _676.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6578 = _6571;\n    }\n    if (_6578)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6593 = float4(fa_world_pos, 1.0);\n    float _6598 = dot(_676.fa_ct_vpw, _6593);\n    float2 uv0 = float2(0.5);\n    if (_6598 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6616 = float2(dot(_676.fa_ct_vpx, _6593), dot(_676.fa_ct_vpy, _6593)) / float2(_6598);\n        float _6624;\n        if (_676.fa_ct_a.y > 0.5)\n        {\n            _6624 = (_6616.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6624 = 0.5 - (_6616.y * 0.5);\n        }\n        uv0 = float2((_6616.x * 0.5) + 0.5, _6624);\n    }\n    if (_676.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6645 = fa_xm_size(param_2, _676);\n        float2 _6653 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6645);\n        if (fa_screen_tex.read(uint2(int2(_6653)), 0).w > 0.5)\n        {\n            int _6673 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6696 = abs(dx) > _6673;\n                    bool _6704;\n                    if (!_6696)\n                    {\n                        _6704 = abs(dy) > _6673;\n                    }\n                    else\n                    {\n                        _6704 = _6696;\n                    }\n                    if (_6704)\n                    {\n                        continue;\n                    }\n                    float4 _6725 = fa_screen_tex.read(uint2(int2(fast::clamp(_6653 + float2(float(dx), float(dy)), float2(0.0), _6645 - float2(1.0)))), 0);\n                    if (_6725.w > 0.5)\n                    {\n                        acc += _6725.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6529 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6540)\n    {\n        float4 _6773 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6535), 1.0);\n        float _6778 = dot(_676.fa_ct_vpw, _6773);\n        uv = float2(0.5);\n        if (_6778 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6795 = float2(dot(_676.fa_ct_vpx, _6773), dot(_676.fa_ct_vpy, _6773)) / float2(_6778);\n            float _6803;\n            if (_676.fa_ct_a.y > 0.5)\n            {\n                _6803 = (_6795.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6803 = 0.5 - (_6795.y * 0.5);\n            }\n            uv = float2((_6795.x * 0.5) + 0.5, _6803);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_676.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _676, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2338)\n{\n    if (_2338.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3297 = int(_2338.fa_shadow_cfg.x + 0.5);\n    float _3307 = dot(world - _2338.fa_shadow_eye.xyz, _2338.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3312 = _3297 > 0;\n    bool _3321;\n    if (_3312)\n    {\n        int param = _3297 - 1;\n        _3321 = _3307 <= fa_shadow_split_at(param, _2338);\n    }\n    else\n    {\n        _3321 = _3312;\n    }\n    if (_3321)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3327 = _3297 > 1;\n        bool _3334;\n        if (_3327)\n        {\n            _3334 = _3307 > _2338.fa_shadow_split.x;\n        }\n        else\n        {\n            _3334 = _3327;\n        }\n        if (_3334)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3340 = _3297 > 2;\n        bool _3347;\n        if (_3340)\n        {\n            _3347 = _3307 > _2338.fa_shadow_split.y;\n        }\n        else\n        {\n            _3347 = _3340;\n        }\n        if (_3347)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3353 = _3297 > 3;\n        bool _3360;\n        if (_3353)\n        {\n            _3360 = _3307 > _2338.fa_shadow_split.z;\n        }\n        else\n        {\n            _3360 = _3353;\n        }\n        if (_3360)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8108 = int2(frag) & int2(3);\n    int _8111 = _8108.x;\n    int _8114 = _8108.y;\n    int _8115 = _8114 & 1;\n    int _8128 = _8114 >> 1;\n    return (float((4 * ((2 * ((_8111 & 1) ^ _8115)) + _8115)) + ((2 * ((_8111 >> 1) ^ _8128)) + _8128)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _676, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8151 = _676.fa_retro.z > 0.5;\n    if (_8151)\n    {\n        float3 param = c;\n        float3 _8156 = fa_linear_to_srgb(param);\n        c = _8156;\n    }\n    float _8161 = exp2(_676.fa_retro.x) - 1.0;\n    float _8166;\n    if (_676.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8166 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8166 = 0.5;\n    }\n    c = floor((c * _8161) + float3(_8166)) / float3(_8161);\n    if (_8151)\n    {\n        float3 param_2 = c;\n        float3 _8192 = fa_srgb_to_linear(param_2);\n        c = _8192;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _676 [[buffer(1)]], constant fa_shadows& _2338 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    fa_inst_load();\n    float3 _10131 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _10131 = -_10131;\n    }\n    float2 param = in.fa_uv;\n    float2 _9404 = fa_retro_uv(param, _676, gl_FragCoord);\n    float3 _9414 = fast::normalize(_676.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _676, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _10131, in.fa_world_tangent, _9404, in.fa_vertex_color, _9414, short(gl_FrontFacing) };\n    Surface _9422 = fa_standard_surface(param_2, _676, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10162 = _9422.albedo;\n    float _10163 = _9422.alpha;\n    float3 _10164 = _9422.normal;\n    float _10165 = _9422.metallic;\n    float _10166 = _9422.roughness;\n    float _10167 = _9422.occlusion;\n    float3 _10168 = _9422.emission;\n    float _10169 = _9422.clearcoat;\n    float _10170 = _9422.clearcoat_roughness;\n    float3 _10171 = _9422.sheen_color;\n    float _10172 = _9422.sheen_roughness;\n    float _10173 = _9422.anisotropy;\n    float _10174 = _9422.anisotropy_rotation;\n    float _10175 = _9422.specular;\n    float _10176 = _9422.ior;\n    float3 _10177 = _9422.specular_color;\n    float _10178 = _9422.transmission;\n    float _10179 = _9422.thickness;\n    float3 _10180 = _9422.attenuation_color;\n    float _10181 = _9422.attenuation_distance;\n    float _10182 = _9422.hair;\n    float _10183 = _9422.hair_shift;\n    float _10184 = _9422.hair_secondary_shift;\n    float3 _10185 = _9422.hair_secondary_color;\n    float _10186 = _9422.hair_wrap;\n    float2 _10187 = _9422.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _10131, in.fa_world_tangent, _9404, in.fa_vertex_color, _9414, short(gl_FrontFacing) };\n    Surface param_4 = _9422;\n    surface(param_3, param_4);\n    _10162 = param_4.albedo;\n    _10163 = param_4.alpha;\n    _10164 = param_4.normal;\n    _10165 = param_4.metallic;\n    _10166 = param_4.roughness;\n    _10167 = param_4.occlusion;\n    _10168 = param_4.emission;\n    _10169 = param_4.clearcoat;\n    _10170 = param_4.clearcoat_roughness;\n    _10171 = param_4.sheen_color;\n    _10172 = param_4.sheen_roughness;\n    _10173 = param_4.anisotropy;\n    _10174 = param_4.anisotropy_rotation;\n    _10175 = param_4.specular;\n    _10176 = param_4.ior;\n    _10177 = param_4.specular_color;\n    _10178 = param_4.transmission;\n    _10179 = param_4.thickness;\n    _10180 = param_4.attenuation_color;\n    _10181 = param_4.attenuation_distance;\n    _10182 = param_4.hair;\n    _10183 = param_4.hair_shift;\n    _10184 = param_4.hair_secondary_shift;\n    _10185 = param_4.hair_secondary_color;\n    _10186 = param_4.hair_wrap;\n    _10187 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _10131;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _676, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10162 = param_7;\n    _10164 = param_8;\n    if (_676.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _10162, _10163, _10164, _10165, _10166, _10167, _10168, _10169, _10170, _10171, _10172, _10173, _10174, _10175, _10176, _10177, _10178, _10179, _10180, _10181, _10182, _10183, _10184, _10185, _10186, _10187 };\n        fa_apply_weather(param_9, _676);\n        _10162 = param_9.albedo;\n        _10163 = param_9.alpha;\n        _10164 = param_9.normal;\n        _10165 = param_9.metallic;\n        _10166 = param_9.roughness;\n        _10167 = param_9.occlusion;\n        _10168 = param_9.emission;\n        _10169 = param_9.clearcoat;\n        _10170 = param_9.clearcoat_roughness;\n        _10171 = param_9.sheen_color;\n        _10172 = param_9.sheen_roughness;\n        _10173 = param_9.anisotropy;\n        _10174 = param_9.anisotropy_rotation;\n        _10175 = param_9.specular;\n        _10176 = param_9.ior;\n        _10177 = param_9.specular_color;\n        _10178 = param_9.transmission;\n        _10179 = param_9.thickness;\n        _10180 = param_9.attenuation_color;\n        _10181 = param_9.attenuation_distance;\n        _10182 = param_9.hair;\n        _10183 = param_9.hair_shift;\n        _10184 = param_9.hair_secondary_shift;\n        _10185 = param_9.hair_secondary_color;\n        _10186 = param_9.hair_wrap;\n        _10187 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_676.fa_emissive.w > 0.5)\n    {\n        result = _10162;\n    }\n    else\n    {\n        float3 _9471 = fast::normalize(_10164);\n        float _9478 = fast::clamp(_10165, 0.0, 1.0);\n        float _9482 = fast::clamp(_10166, 0.0500000007450580596923828125, 1.0);\n        float _9486 = _9482 * _9482;\n        float _9490 = _9486 * _9486;\n        float _9495 = fast::max(dot(_9471, _9414), 9.9999997473787516355514526367188e-05);\n        float _9501 = 1.0 - _9478;\n        float _9502 = fast::clamp(_10178, 0.0, 1.0) * _9501;\n        float3 _9511 = (_10162 * _9501) * (1.0 - _9502);\n        float3 _9518 = mix(float3(0.039999999105930328369140625), _10162, float3(_9478));\n        float3 f0 = _9518;\n        SurfaceInput param_10 = SurfaceInput{ in.fa_world_pos, _10131, in.fa_world_tangent, _9404, in.fa_vertex_color, _9414, short(gl_FrontFacing) };\n        Surface param_11 = Surface{ _10162, _10163, _10164, _10165, _10166, _10167, _10168, _10169, _10170, _10171, _10172, _10173, _10174, _10175, _10176, _10177, _10178, _10179, _10180, _10181, _10182, _10183, _10184, _10185, _10186, _10187 };\n        float3 param_12 = _9471;\n        float3 param_13 = _9414;\n        float param_14 = _9478;\n        float param_15 = _9482;\n        float3 param_16 = _9518;\n        FaLayers _9534 = fa_layers_setup(param_10, param_11, param_12, param_13, param_14, param_15, param_16);\n        f0 = param_16;\n        float3 param_17 = _9471;\n        float3 lit = (fa_indirect_diffuse(param_17, _676, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _9511) * _10167;\n        if (_9534.on)\n        {\n            lit *= _9534.base_scale;\n        }\n        int _9556 = fa_cl_ndir + fa_cl_local;\n        float _9621;\n        for (int ln = 0; ln < _9556; ln++)\n        {\n            int param_18 = ln;\n            int _9569 = fa_cl_light(param_18, _676, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_19 = _9569;\n            if (fa_baked_keep(param_19, _676, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_20 = _9569;\n            float3 param_21 = in.fa_world_pos;\n            float3 param_22 = _10131;\n            LightSample _9585 = fa_light_shadowed(param_20, param_21, param_22, fa_rt_slope, _676, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2338, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _9593 = fast::max(dot(_9471, _9585.direction), 0.0);\n            float _9599 = _9585.attenuation * _9585.shadow;\n            float3 _9604 = fast::normalize(_9585.direction + _9414);\n            float _9609 = fast::max(dot(_9471, _9604), 0.0);\n            float _9614 = fast::max(dot(_9414, _9604), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9534.on)\n                {\n                    _9621 = _9534.f90;\n                }\n                else\n                {\n                    _9621 = 1.0;\n                }\n                int param_23 = _9569;\n                float3 param_24 = in.fa_world_pos;\n                float3 param_25 = _9471;\n                float3 param_26 = _9414;\n                float3 param_27 = _9511;\n                float3 param_28 = f0;\n                float param_29 = _9621;\n                float param_30 = _9482;\n                float param_31 = _9495;\n                float param_32 = _9599;\n                float3 area = fa_area_shade(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, _676, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_9534.on)\n                {\n                    FaLayers param_33 = _9534;\n                    float3 param_34 = area;\n                    int param_35 = _9569;\n                    float3 param_36 = _9471;\n                    float3 param_37 = _9414;\n                    float3 param_38 = _9585.direction;\n                    float param_39 = _9495;\n                    float param_40 = _9599;\n                    area = fa_area_layers(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, _676, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9534.on)\n                {\n                    FaLayers param_41 = _9534;\n                    float3 param_42 = _9511;\n                    float3 param_43 = f0;\n                    float3 param_44 = _9471;\n                    float3 param_45 = _9414;\n                    float3 param_46 = _9585.direction;\n                    float3 param_47 = _9604;\n                    float param_48 = _9593;\n                    float param_49 = _9495;\n                    float param_50 = _9609;\n                    float param_51 = _9614;\n                    float param_52 = _9486;\n                    float param_53 = _9490;\n                    int param_54 = _9569;\n                    lit += (fa_layers_light(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53) * ((fa_light_rgb(param_54, _676, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _9599));\n                }\n                else\n                {\n                    float _9723 = ((_9609 * _9609) * (_9490 - 1.0)) + 1.0;\n                    int param_55 = _9569;\n                    lit += (((_9511 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _9614, 5.0))) * (((_9490 / ((3.1415927410125732421875 * _9723) * _9723)) * (0.5 / fast::max(mix((2.0 * _9593) * _9495, _9593 + _9495, _9486), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9593))) * (fa_light_rgb(param_55, _676, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_9593 * _9599));\n                }\n            }\n        }\n        FaLayers param_56 = _9534;\n        float3 param_57 = _9471;\n        float3 param_58 = _9414;\n        float3 param_59 = f0;\n        float param_60 = _9482;\n        float param_61 = _10167;\n        lit += fa_layers_ibl(param_56, param_57, param_58, param_59, param_60, param_61, _676, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_9502 > 0.0)\n        {\n            float _9802;\n            if (_9534.on)\n            {\n                _9802 = _9534.f90;\n            }\n            else\n            {\n                _9802 = 1.0;\n            }\n            float _9810;\n            if (_9534.on)\n            {\n                _9810 = _9534.base_scale;\n            }\n            else\n            {\n                _9810 = 1.0;\n            }\n            Surface param_62 = Surface{ _10162, _10163, _10164, _10165, _10166, _10167, _10168, _10169, _10170, _10171, _10172, _10173, _10174, _10175, _10176, _10177, _10178, _10179, _10180, _10181, _10182, _10183, _10184, _10185, _10186, _10187 };\n            float3 param_63 = _9471;\n            float3 param_64 = _9414;\n            float param_65 = _9482;\n            float3 param_66 = f0;\n            float param_67 = _9802;\n            float param_68 = _9810;\n            float param_69 = _9502;\n            float param_70 = fa_tr_blend;\n            float3 _9834 = fa_transmitted(param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, _676, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_70;\n            lit += _9834;\n        }\n        result = lit;\n    }\n    float3 _9841 = result;\n    float3 _9842 = _9841 + _10168;\n    result = _9842;\n    float3 param_71 = _9842;\n    float3 param_72 = in.fa_world_pos;\n    result = fa_shadow_debug(param_71, param_72, _2338);\n    bool _9851 = _676.fa_fog.w > 0.0;\n    bool _9858;\n    if (!_9851)\n    {\n        _9858 = _676.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _9858 = _9851;\n    }\n    if (_9858)\n    {\n        float3 _9867 = in.fa_world_pos - _676.fa_camera_pos.xyz;\n        float _9873 = dot(_9867, _676.fa_fog_c.xyz);\n        bool _9877 = _676.fa_fog_c.w > 0.5;\n        float _9878;\n        if (_9877)\n        {\n            _9878 = _9873;\n        }\n        else\n        {\n            _9878 = length(_9867);\n        }\n        float _9890 = _9878 - _676.fa_fog_b.x;\n        if (_9890 > 0.0)\n        {\n            float _9899 = _676.fa_fog.w * _9890;\n            float tau = _9899 * _9899;\n            if (_676.fa_fog_b.y > 0.0)\n            {\n                float _9915;\n                if (_9877)\n                {\n                    _9915 = in.fa_world_pos.y - (_676.fa_fog_c.y * _9873);\n                }\n                else\n                {\n                    _9915 = _676.fa_camera_pos.y;\n                }\n                float _9936 = mix(_9915, in.fa_world_pos.y, fast::clamp(_676.fa_fog_b.x / _9878, 0.0, 1.0));\n                float _9940 = in.fa_world_pos.y - _9936;\n                float _9945 = _9936 - _676.fa_fog_b.z;\n                float _9950 = in.fa_world_pos.y - _676.fa_fog_b.z;\n                bool _9953 = _9945 <= 0.0;\n                bool _9954 = !_9953;\n                bool _9960;\n                if (_9954)\n                {\n                    _9960 = _676.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9960 = _9953;\n                }\n                float _9961;\n                if (_9960)\n                {\n                    _9961 = _676.fa_fog_b.y;\n                }\n                else\n                {\n                    _9961 = _676.fa_fog_b.y * exp(-fast::min(_676.fa_fog_b.w * _9945, 80.0));\n                }\n                bool _9988;\n                if (_9954)\n                {\n                    _9988 = _676.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9988 = _9953;\n                }\n                float _9989;\n                if (_9988)\n                {\n                    _9989 = _676.fa_fog_b.y * _9945;\n                }\n                else\n                {\n                    _9989 = (_676.fa_fog_b.y * (1.0 - exp(-fast::min(_676.fa_fog_b.w * _9945, 80.0)))) / _676.fa_fog_b.w;\n                }\n                bool _10014 = _9950 <= 0.0;\n                bool _10021;\n                if (!_10014)\n                {\n                    _10021 = _676.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10021 = _10014;\n                }\n                float _10022;\n                if (_10021)\n                {\n                    _10022 = _676.fa_fog_b.y * _9950;\n                }\n                else\n                {\n                    _10022 = (_676.fa_fog_b.y * (1.0 - exp(-fast::min(_676.fa_fog_b.w * _9950, 80.0)))) / _676.fa_fog_b.w;\n                }\n                float _10049;\n                if (abs(_9940) < 0.001000000047497451305389404296875)\n                {\n                    _10049 = _9961;\n                }\n                else\n                {\n                    _10049 = (_10022 - _9989) / _9940;\n                }\n                tau += (_9890 * fast::max(_10049, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_676.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_9878 - _676.fa_retro_b.x) / fast::max(_676.fa_retro_b.y - _676.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _676.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10102 = 1.0 - fa_tr_blend;\n        result /= float3(_10102);\n        _10163 *= _10102;\n    }\n    if (_676.fa_retro.x > 0.0)\n    {\n        float3 param_73 = result;\n        float3 _10119 = fa_retro_depth(param_73, _676, gl_FragCoord);\n        result = _10119;\n    }\n    out.fa_frag_color = float4(result, _10163);\n    return out;\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_62",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2338",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _340, thread uint& gl_VertexIndex)\n{\n    int _343 = int(_340.fa_skin_info.y);\n    if (_343 < 0)\n    {\n        return;\n    }\n    int param = _343;\n    float4 _352 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _358 = min(int(_352.x), 64);\n    int _362 = int(_352.y);\n    int _367 = max(int(_352.z), 1);\n    int _371 = int(_352.w);\n    int _374 = _371 & 1;\n    int _375 = 1 + _374;\n    int _379 = _375 + ((_371 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _362)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _419;\n    for (int i = 0; i < _358; i++)\n    {\n        int param_1 = (_343 + 1) + (i >> 1);\n        float4 _414 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _419 = _414.xy;\n        }\n        else\n        {\n            _419 = _414.zw;\n        }\n        int _437 = ((int(_419.x) * _362) + int(gl_VertexIndex)) * _379;\n        int param_2 = _437;\n        int param_3 = _367;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _419.y);\n        if (shading)\n        {\n            if (_374 != 0)\n            {\n                int param_4 = _437 + 1;\n                int param_5 = _367;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _419.y);\n            }\n            if ((_371 & 2) != 0)\n            {\n                int param_6 = _437 + _375;\n                int param_7 = _367;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _419.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _496 = tangent;\n    float3 _498 = _496.xyz + dt;\n    tangent.x = _498.x;\n    tangent.y = _498.y;\n    tangent.z = _498.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _340, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _340, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _87)\n{\n    float3 _226 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _226) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_226 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * _87.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _87)\n{\n    bool _95 = _87.fa_retro.x > 0.0;\n    bool _102;\n    if (_95)\n    {\n        _102 = p.w > 0.0;\n    }\n    else\n    {\n        _102 = _95;\n    }\n    if (_102)\n    {\n        float2 _116 = float2(_87.fa_retro.x * _87.fa_retro.y, _87.fa_retro.x) * 0.5;\n        float4 _117 = p;\n        float _120 = p.w;\n        float _131 = p.w;\n        float2 _132 = (floor(((_117.xy / float2(_120)) * _116) + float2(0.5)) / _116) * _131;\n        p.x = _132.x;\n        p.y = _132.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _87)\n{\n    float2 _144;\n    if (_87.fa_retro.z > 0.5)\n    {\n        _144 = uv * p.w;\n    }\n    else\n    {\n        _144 = uv;\n    }\n    return _144;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _87, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _530 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _87);\n    float2 _706 = _530.uv;\n    VertexData param_6 = _530;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _706 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _87.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _563 = fa_retro_snap(param_7, _87);\n    float2 param_8 = _706;\n    float4 param_9 = _563;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _87);\n    gl_Position = _563;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _87 [[buffer(0)]], constant fa_skin& _340 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _340, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _87, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3((in.fa_attr_uv1 * _87.fa_lm_so.xy) + _87.fa_lm_so.zw, float(_87.fa_lm_so.x > 0.0));\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2338",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _154 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_154 >> 16) & 255), float((_154 >> 8) & 255), float(_154 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _321)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_321.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _350 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _350;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _350 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _350 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _74)\n{\n    float3 _213 = cross(model[1].xyz, model[2].xyz);\n    float _217 = (dot(model[0].xyz, _213) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_213 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _217, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _217), texcoord0 * _74.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _74)\n{\n    bool _82 = _74.fa_retro.x > 0.0;\n    bool _89;\n    if (_82)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _82;\n    }\n    if (_89)\n    {\n        float2 _103 = float2(_74.fa_retro.x * _74.fa_retro.y, _74.fa_retro.x) * 0.5;\n        float4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        float2 _119 = (floor(((_104.xy / float2(_107)) * _103) + float2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _74)\n{\n    float2 _131;\n    if (_74.fa_retro.z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _74, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _444 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _74);\n    float2 _601 = _444.uv;\n    VertexData param_6 = _444;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _601 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _74.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _477 = fa_retro_snap(param_7, _74);\n    float2 param_8 = _601;\n    float4 param_9 = _477;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _74);\n    gl_Position = _477;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _74 [[buffer(0)]], constant fa_skin& _321 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _563 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _321);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _563;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _74, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2338",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _340, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _468 = int(_340.fa_skin_info.y);\n    if (_468 < 0)\n    {\n        return;\n    }\n    int param = _468;\n    float4 _477 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _483 = min(int(_477.x), 64);\n    int _487 = int(_477.y);\n    int _492 = max(int(_477.z), 1);\n    int _496 = int(_477.w);\n    int _499 = _496 & 1;\n    int _500 = 1 + _499;\n    int _504 = _500 + ((_496 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _487)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _544;\n    for (int i = 0; i < _483; i++)\n    {\n        int param_1 = (_468 + 1) + (i >> 1);\n        float4 _539 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _544 = _539.xy;\n        }\n        else\n        {\n            _544 = _539.zw;\n        }\n        int _562 = ((int(_544.x) * _487) + int(gl_VertexIndex)) * _504;\n        int param_2 = _562;\n        int param_3 = _492;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _544.y);\n        if (shading)\n        {\n            if (_499 != 0)\n            {\n                int param_4 = _562 + 1;\n                int param_5 = _492;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _544.y);\n            }\n            if ((_496 & 2) != 0)\n            {\n                int param_6 = _562 + _500;\n                int param_7 = _492;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _544.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _621 = tangent;\n    float3 _623 = _621.xyz + dt;\n    tangent.x = _623.x;\n    tangent.y = _623.y;\n    tangent.z = _623.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _340, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _340, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _340)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_340.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _369 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _369;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _369 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _369 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _232 = cross(model[1].xyz, model[2].xyz);\n    float _236 = (dot(model[0].xyz, _232) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_232 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _236, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _236), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _101 = _93.fa_retro.x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / float2(_126)) * _122) + float2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _150;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread float4& vertex_color1, thread float2& vertex_uv1, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _655 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float2 _827 = _655.uv;\n    VertexData param_6 = _655;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _827 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _93.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _688 = fa_retro_snap(param_7, _93);\n    float2 param_8 = _827;\n    float4 param_9 = _688;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _93);\n    gl_Position = _688;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _340 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _340, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _794 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _340);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _794;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _93, vertex_color1, vertex_uv1, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "inst_name": "_340",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 944,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_676",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2338",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _80)\n{\n    return _80.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _80)\n{\n    float3 _224 = cross(model[1].xyz, model[2].xyz);\n    float _228 = (dot(model[0].xyz, _224) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_224 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _228, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _228), texcoord0 * _80.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _80)\n{\n    bool _88 = _80.fa_retro.x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        float2 _109 = float2(_80.fa_retro.x * _80.fa_retro.y, _80.fa_retro.x) * 0.5;\n        float4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        float2 _125 = (floor(((_110.xy / float2(_113)) * _109) + float2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _80)\n{\n    float2 _137;\n    if (_80.fa_retro.z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _80, thread float4& vertex_color1, thread float2& vertex_uv1, constant fa_vel_params& _354, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _358;\n    if (has_prev)\n    {\n        _358 = _354.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _358 = has_prev;\n    }\n    fa_vtime = fa_time_now(_80);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _80);\n    float2 _626 = _373.uv;\n    VertexData param_6 = _373;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _626 = param_6.uv;\n    float4 _388 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _80.fa_view_proj * _388;\n    float4 _409 = fa_retro_snap(param_7, _80);\n    float2 param_8 = _626;\n    float4 param_9 = _409;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _80);\n    fa_pre_depth = -(_80.fa_light_vp * _388).z;\n    fa_pre_r0 = float3(_80.fa_light_vp[0].x, _80.fa_light_vp[1].x, _80.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_80.fa_light_vp[0].y, _80.fa_light_vp[1].y, _80.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_80.fa_light_vp[0].z, _80.fa_light_vp[1].z, _80.fa_light_vp[2].z);\n    gl_Position = _409;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_358)\n    {\n        fa_vtime.x = _354.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _80);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_354.fa_vel_vp * _388).xyw);\n        fa_vel_prev = float3((_354.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _80 [[buffer(0)]], constant fa_vel_params& _354 [[buffer(2)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _80, vertex_color1, vertex_uv1, _354, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _208, thread float4& gl_FragCoord)\n{\n    float2 _214;\n    if (_208.fa_retro_b.z > 0.5)\n    {\n        _214 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _214 = uv;\n    }\n    return _214;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _61;\n    if (bool(i.front_facing))\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = fast::normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = fast::normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (bool(i.front_facing))\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _208, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_208.fa_env_horizon.w));\n    float param = _208.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _266 = fa_tex_fix(param_2, param_3);\n    float4 _946 = base_t;\n    _946.x = _266.x;\n    _946.y = _266.y;\n    _946.z = _266.z;\n    base_t = _946;\n    float4 _281 = (_946 * _208.fa_base_color) * i.vertex_color;\n    float3 _889 = i.world_normal;\n    float2 _912 = float2(0.0);\n    if (_208.fa_maps.z > 0.5)\n    {\n        float param_4 = _208.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_208.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _320 = fa_tex_fix(param_6, param_7);\n        float3 m = (_320 * 2.0) - float3(1.0);\n        bool _327 = _208.fa_layers_f.w > 0.5;\n        bool _334;\n        if (_327)\n        {\n            _334 = _208.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _334 = _327;\n        }\n        if (_334)\n        {\n            _912 = m.xy;\n        }\n        else\n        {\n            float3 _343 = m;\n            float2 _345 = _343.xy * _208.fa_maps.x;\n            float3 _954 = _343;\n            _954.x = _345.x;\n            _954.y = _345.y;\n            m = _954;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _954;\n            _889 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_208.fa_env_horizon.w));\n    float param_10 = _208.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _376 = fa_tex_fix(param_12, param_13);\n    float4 _957 = mrt;\n    _957.x = _376.x;\n    _957.y = _376.y;\n    _957.z = _376.z;\n    mrt = _957;\n    float4 _408 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_208.fa_env_horizon.w));\n    float param_14 = _208.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _408.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _420 = fa_tex_fix(param_16, param_17);\n    float param_18 = _208.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_208.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _452 = fa_tex_fix(param_20, param_21);\n    float _894 = _208.fa_layers_a.x;\n    float _895 = _208.fa_layers_a.y;\n    float _898 = _208.fa_layers_a.z;\n    float _897 = _208.fa_layers_b.w;\n    float _900 = _208.fa_layers_c.x;\n    if (_208.fa_layers_c.z > 0.5)\n    {\n        if (mod(_208.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _894 *= _420.y;\n            _895 *= _420.z;\n            _897 *= _408.w;\n        }\n        if (_208.fa_layers_c.z > 1.5)\n        {\n            _898 *= mrt.x;\n            _900 *= mrt.w;\n        }\n    }\n    return Surface{ _281.xyz, _281.w, _889, fast::clamp(_208.fa_pbr.x * _376.z, 0.0, 1.0), fast::clamp(_208.fa_pbr.y * _376.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_208.fa_maps.y * (_420.x - 1.0)), _208.fa_emissive.xyz + (_208.fa_model_emissive.xyz * _452), _894, _895, _208.fa_layers_b.xyz, _897, _898, _208.fa_layers_a.w, _900, _208.fa_layers_c.y, _208.fa_layers_d.xyz, _208.fa_tr_a.x, _208.fa_tr_a.y, _208.fa_tr_b.xyz, _208.fa_tr_a.z, _208.fa_layers_e.x, _208.fa_layers_e.y, _208.fa_layers_e.z, _208.fa_layers_f.xyz, _208.fa_layers_e.w, _912 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _208 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    fa_inst_load();\n    float3 _760 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _760 = -_760;\n    }\n    float2 param = in.fa_uv;\n    float2 _612 = fa_retro_uv(param, _208, gl_FragCoord);\n    float3 _622 = fast::normalize(_208.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _760, in.fa_world_tangent, _612, in.fa_vertex_color, _622, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _760, in.fa_world_tangent, _612, in.fa_vertex_color, _622, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _208, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _637 = fast::normalize(param_3.normal);\n    float3 _652 = fast::normalize(float3(dot(in.fa_pre_r0, _637), dot(in.fa_pre_r1, _637), dot(in.fa_pre_r2, _637)));\n    float _664 = _652.z;\n    float2 e = _652.xy / float2((abs(_652.x) + abs(_652.y)) + abs(_664));\n    if (_664 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _707 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _714;\n    if (_707)\n    {\n        _714 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _714 = _707;\n    }\n    if (_714)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _365, thread uint& gl_VertexIndex)\n{\n    int _368 = int(_365.fa_skin_info.y);\n    if (_368 < 0)\n    {\n        return;\n    }\n    int param = _368;\n    float4 _377 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _383 = min(int(_377.x), 64);\n    int _387 = int(_377.y);\n    int _392 = max(int(_377.z), 1);\n    int _396 = int(_377.w);\n    int _399 = _396 & 1;\n    int _400 = 1 + _399;\n    int _404 = _400 + ((_396 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _387)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _444;\n    for (int i = 0; i < _383; i++)\n    {\n        int param_1 = (_368 + 1) + (i >> 1);\n        float4 _439 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _444 = _439.xy;\n        }\n        else\n        {\n            _444 = _439.zw;\n        }\n        int _462 = ((int(_444.x) * _387) + int(gl_VertexIndex)) * _404;\n        int param_2 = _462;\n        int param_3 = _392;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _444.y);\n        if (shading)\n        {\n            if (_399 != 0)\n            {\n                int param_4 = _462 + 1;\n                int param_5 = _392;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _444.y);\n            }\n            if ((_396 & 2) != 0)\n            {\n                int param_6 = _462 + _400;\n                int param_7 = _392;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _444.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _521 = tangent;\n    float3 _523 = _521.xyz + dt;\n    tangent.x = _523.x;\n    tangent.y = _523.y;\n    tangent.z = _523.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _365, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _365, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _110)\n{\n    return _110.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _110)\n{\n    float3 _252 = cross(model[1].xyz, model[2].xyz);\n    float _256 = (dot(model[0].xyz, _252) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_252 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _256, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _256), texcoord0 * _110.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _110)\n{\n    bool _117 = _110.fa_retro.x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        float2 _138 = float2(_110.fa_retro.x * _110.fa_retro.y, _110.fa_retro.x) * 0.5;\n        float4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        float2 _154 = (floor(((_139.xy / float2(_142)) * _138) + float2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _110)\n{\n    float2 _166;\n    if (_110.fa_retro.z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _550 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _555 = min(int(_550.x), 64);\n    int _559 = int(_550.y);\n    int _564 = max(int(_550.z), 1);\n    int _568 = int(_550.w);\n    int _576 = (1 + (_568 & 1)) + ((_568 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _559)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _607;\n    for (int i = 0; i < _555; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _602 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _607 = _602.xy;\n        }\n        else\n        {\n            _607 = _602.zw;\n        }\n        int param_2 = ((int(_607.x) * _559) + int(gl_VertexIndex)) * _576;\n        int param_3 = _564;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _607.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _365, thread uint& gl_VertexIndex)\n{\n    int _643 = int(_365.fa_skin_info.z);\n    if (_643 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _643;\n    int param_1 = int(_365.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _365, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, fa_morph_tex, _365, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _110, thread float4& vertex_color1, thread float2& vertex_uv1, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _365, thread uint& gl_VertexIndex, constant fa_vel_params& _749, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _753;\n    if (has_prev)\n    {\n        _753 = _749.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _753 = has_prev;\n    }\n    fa_vtime = fa_time_now(_110);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _768 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _110);\n    float2 _1037 = _768.uv;\n    VertexData param_6 = _768;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _1037 = param_6.uv;\n    float4 _783 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _110.fa_view_proj * _783;\n    float4 _804 = fa_retro_snap(param_7, _110);\n    float2 param_8 = _1037;\n    float4 param_9 = _804;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _110);\n    fa_pre_depth = -(_110.fa_light_vp * _783).z;\n    fa_pre_r0 = float3(_110.fa_light_vp[0].x, _110.fa_light_vp[1].x, _110.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_110.fa_light_vp[0].y, _110.fa_light_vp[1].y, _110.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_110.fa_light_vp[0].z, _110.fa_light_vp[1].z, _110.fa_light_vp[2].z);\n    gl_Position = _804;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_753)\n    {\n        fa_vtime.x = _749.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, fa_morph_tex, _365, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _110);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_749.fa_vel_vp * _783).xyw);\n        fa_vel_prev = float3((_749.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _110 [[buffer(0)]], constant fa_vel_params& _749 [[buffer(2)]], constant fa_skin& _365 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _365, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _110, vertex_color1, vertex_uv1, fa_pal_tex, fa_pal_smp, fa_morph_tex, _365, gl_VertexIndex, _749, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _349)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_349.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _377 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _377;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _377 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _377 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _100)\n{\n    return _100.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _100)\n{\n    float3 _242 = cross(model[1].xyz, model[2].xyz);\n    float _246 = (dot(model[0].xyz, _242) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_242 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _246, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _246), texcoord0 * _100.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _100)\n{\n    bool _107 = _100.fa_retro.x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_100.fa_retro.x * _100.fa_retro.y, _100.fa_retro.x) * 0.5;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / float2(_132)) * _128) + float2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _100)\n{\n    float2 _156;\n    if (_100.fa_retro.z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _349, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_349.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _497 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _497;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _497 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _497 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _349, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _831 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _349, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _831;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _100, thread float4& vertex_color1, thread float2& vertex_uv1, sampler fa_pal_smp, constant fa_skin& _349, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _635, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _639;\n    if (has_prev)\n    {\n        _639 = _635.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _639 = has_prev;\n    }\n    fa_vtime = fa_time_now(_100);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _654 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _100);\n    float2 _932 = _654.uv;\n    VertexData param_6 = _654;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _932 = param_6.uv;\n    float4 _669 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _100.fa_view_proj * _669;\n    float4 _690 = fa_retro_snap(param_7, _100);\n    float2 param_8 = _932;\n    float4 param_9 = _690;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _100);\n    fa_pre_depth = -(_100.fa_light_vp * _669).z;\n    fa_pre_r0 = float3(_100.fa_light_vp[0].x, _100.fa_light_vp[1].x, _100.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_100.fa_light_vp[0].y, _100.fa_light_vp[1].y, _100.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_100.fa_light_vp[0].z, _100.fa_light_vp[1].z, _100.fa_light_vp[2].z);\n    gl_Position = _690;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_639)\n    {\n        fa_vtime.x = _635.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _349, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _100);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_635.fa_vel_vp * _669).xyw);\n        fa_vel_prev = float3((_635.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _100 [[buffer(0)]], constant fa_vel_params& _635 [[buffer(2)]], constant fa_skin& _349 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _891 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _349);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _891;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _100, vertex_color1, vertex_uv1, fa_pal_smp, _349, fa_prev_pal_tex, _635, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n    float4 fa_prev_r0 [[attribute(13)]];\n    float4 fa_prev_r1 [[attribute(14)]];\n    float4 fa_prev_r2 [[attribute(15)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _203 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_203 >> 16) & 255), float((_203 >> 8) & 255), float(_203 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _620 = int(_373.fa_skin_info.y);\n    if (_620 < 0)\n    {\n        return;\n    }\n    int param = _620;\n    float4 _629 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _635 = min(int(_629.x), 64);\n    int _639 = int(_629.y);\n    int _644 = max(int(_629.z), 1);\n    int _648 = int(_629.w);\n    int _651 = _648 & 1;\n    int _652 = 1 + _651;\n    int _656 = _652 + ((_648 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _639)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _696;\n    for (int i = 0; i < _635; i++)\n    {\n        int param_1 = (_620 + 1) + (i >> 1);\n        float4 _691 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _696 = _691.xy;\n        }\n        else\n        {\n            _696 = _691.zw;\n        }\n        int _714 = ((int(_696.x) * _639) + int(gl_VertexIndex)) * _656;\n        int param_2 = _714;\n        int param_3 = _644;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _696.y);\n        if (shading)\n        {\n            if (_651 != 0)\n            {\n                int param_4 = _714 + 1;\n                int param_5 = _644;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _696.y);\n            }\n            if ((_648 & 2) != 0)\n            {\n                int param_6 = _714 + _652;\n                int param_7 = _644;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _696.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _773 = tangent;\n    float3 _775 = _773.xyz + dt;\n    tangent.x = _775.x;\n    tangent.y = _775.y;\n    tangent.z = _775.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _373, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_373.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _401 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _401;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _401 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _401 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _124)\n{\n    return _124.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _124)\n{\n    float3 _266 = cross(model[1].xyz, model[2].xyz);\n    float _270 = (dot(model[0].xyz, _266) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_266 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _270, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _270), texcoord0 * _124.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _124)\n{\n    bool _131 = _124.fa_retro.x > 0.0;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        float2 _152 = float2(_124.fa_retro.x * _124.fa_retro.y, _124.fa_retro.x) * 0.5;\n        float4 _153 = p;\n        float _156 = p.w;\n        float _167 = p.w;\n        float2 _168 = (floor(((_153.xy / float2(_156)) * _152) + float2(0.5)) / _152) * _167;\n        p.x = _168.x;\n        p.y = _168.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _124)\n{\n    float2 _180;\n    if (_124.fa_retro.z > 0.5)\n    {\n        _180 = uv * p.w;\n    }\n    else\n    {\n        _180 = uv;\n    }\n    return _180;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_373.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _521 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _521;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _521 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _521 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _802 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _807 = min(int(_802.x), 64);\n    int _811 = int(_802.y);\n    int _816 = max(int(_802.z), 1);\n    int _820 = int(_802.w);\n    int _828 = (1 + (_820 & 1)) + ((_820 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _811)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _859;\n    for (int i = 0; i < _807; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _854 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _859 = _854.xy;\n        }\n        else\n        {\n            _859 = _854.zw;\n        }\n        int param_2 = ((int(_859.x) * _811) + int(gl_VertexIndex)) * _828;\n        int param_3 = _816;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _859.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _895 = int(_373.fa_skin_info.z);\n    if (_895 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _895;\n    int param_1 = int(_373.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1191 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _373, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1191) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, _373, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _124, thread float4& vertex_color1, thread float2& vertex_uv1, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _373, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _996, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1000;\n    if (has_prev)\n    {\n        _1000 = _996.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1000 = has_prev;\n    }\n    fa_vtime = fa_time_now(_124);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1015 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _124);\n    float2 _1310 = _1015.uv;\n    VertexData param_6 = _1015;\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    _1310 = param_6.uv;\n    float4 _1030 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _124.fa_view_proj * _1030;\n    float4 _1051 = fa_retro_snap(param_7, _124);\n    float2 param_8 = _1310;\n    float4 param_9 = _1051;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _124);\n    fa_pre_depth = -(_124.fa_light_vp * _1030).z;\n    fa_pre_r0 = float3(_124.fa_light_vp[0].x, _124.fa_light_vp[1].x, _124.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_124.fa_light_vp[0].y, _124.fa_light_vp[1].y, _124.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_124.fa_light_vp[0].z, _124.fa_light_vp[1].z, _124.fa_light_vp[2].z);\n    gl_Position = _1051;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1000)\n    {\n        fa_vtime.x = _996.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, _373, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _124);\n        vertex0(param_16, vertex_color1, vertex_uv1);\n        fa_vel_cur = float3((_996.fa_vel_vp * _1030).xyw);\n        fa_vel_prev = float3((_996.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _124 [[buffer(0)]], constant fa_vel_params& _996 [[buffer(2)]], constant fa_skin& _373 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _373, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1273 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _373);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1273;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _124, vertex_color1, vertex_uv1, fa_pal_tex, fa_pal_smp, _373, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _996, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 208,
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
            "size": 944,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _175)\n{\n    float3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * _175.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _175 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _175);\n    vertex0(param_6, vertex_color1, vertex_uv1);\n    out.gl_Position = _175.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 208,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_175",
            "msl_buffer_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n    float2 fa_attr_uv1 [[attribute(9)]];\n    float4 fa_attr_color1 [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _79 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_79 >> 16) & 255), float((_79 >> 8) & 255), float(_79 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _262, thread uint& gl_VertexIndex)\n{\n    int _266 = int(_262.fa_skin_info.y);\n    if (_266 < 0)\n    {\n        return;\n    }\n    int param = _266;\n    float4 _275 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _281 = min(int(_275.x), 64);\n    int _285 = int(_275.y);\n    int _290 = max(int(_275.z), 1);\n    int _294 = int(_275.w);\n    int _297 = _294 & 1;\n    int _298 = 1 + _297;\n    int _302 = _298 + ((_294 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _285)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _342;\n    for (int i = 0; i < _281; i++)\n    {\n        int param_1 = (_266 + 1) + (i >> 1);\n        float4 _337 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _342 = _337.xy;\n        }\n        else\n        {\n            _342 = _337.zw;\n        }\n        int _360 = ((int(_342.x) * _285) + int(gl_VertexIndex)) * _302;\n        int param_2 = _360;\n        int param_3 = _290;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _342.y);\n        if (shading)\n        {\n            if (_297 != 0)\n            {\n                int param_4 = _360 + 1;\n                int param_5 = _290;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _342.y);\n            }\n            if ((_294 & 2) != 0)\n            {\n                int param_6 = _360 + _298;\n                int param_7 = _290;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _342.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _419 = tangent;\n    float3 _421 = _419.xyz + dt;\n    tangent.x = _421.x;\n    tangent.y = _421.y;\n    tangent.z = _421.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _262, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _262, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _198)\n{\n    float3 _138 = cross(model[1].xyz, model[2].xyz);\n    float _143 = (dot(model[0].xyz, _138) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_138 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _143, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _143), texcoord0 * _198.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _198 [[buffer(0)]], constant fa_skin& _262 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 p = in.fa_position;\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _262, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _198);\n    vertex0(param_9, vertex_color1, vertex_uv1);\n    out.gl_Position = _198.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 208,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _243)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_243.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _273 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _273;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _273 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _273 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _66 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_66 >> 16) & 255), float((_66 >> 8) & 255), float(_66 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _185)\n{\n    float3 _125 = cross(model[1].xyz, model[2].xyz);\n    float _130 = (dot(model[0].xyz, _125) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_125 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _130, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _130), texcoord0 * _185.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _185 [[buffer(0)]], constant fa_skin& _243 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _425 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _243);\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _425;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _185);\n    vertex0(param_9, vertex_color1, vertex_uv1);\n    out.gl_Position = _185.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 208,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n    float2 fa_attr_uv1 [[attribute(11)]];\n    float4 fa_attr_color1 [[attribute(12)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _262)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_262.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _292 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _292;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _292 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _292 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& vertex_color1, thread float2& vertex_uv1, thread float4& fa_inst_m2, thread float2& fa_attr_uv1, thread float4& fa_attr_color1)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _262, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _391 = int(_262.fa_skin_info.y);\n    if (_391 < 0)\n    {\n        return;\n    }\n    int param = _391;\n    float4 _400 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _406 = min(int(_400.x), 64);\n    int _410 = int(_400.y);\n    int _415 = max(int(_400.z), 1);\n    int _419 = int(_400.w);\n    int _422 = _419 & 1;\n    int _423 = 1 + _422;\n    int _427 = _423 + ((_419 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _410)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _467;\n    for (int i = 0; i < _406; i++)\n    {\n        int param_1 = (_391 + 1) + (i >> 1);\n        float4 _462 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _410) + int(gl_VertexIndex)) * _427;\n        int param_2 = _485;\n        int param_3 = _415;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _467.y);\n        if (shading)\n        {\n            if (_422 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _415;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _467.y);\n            }\n            if ((_419 & 2) != 0)\n            {\n                int param_6 = _485 + _423;\n                int param_7 = _415;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _544 = tangent;\n    float3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _262, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _262, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _204)\n{\n    float3 _144 = cross(model[1].xyz, model[2].xyz);\n    float _149 = (dot(model[0].xyz, _144) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_144 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _149, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _149), texcoord0 * _204.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& vertex_color1, thread float2& vertex_uv1)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _204 [[buffer(0)]], constant fa_skin& _262 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _636 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _262);\n    float3 p = in.fa_position;\n    float4 vertex_color1;\n    float2 vertex_uv1;\n    fa_inst_begin(fa_inst_tint, vertex_color1, vertex_uv1, in.fa_inst_m2, in.fa_attr_uv1, in.fa_attr_color1);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _262, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _636;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _204);\n    vertex0(param_12, vertex_color1, vertex_uv1);\n    out.gl_Position = _204.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 208,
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
