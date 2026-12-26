{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "17255c20d05f4c6c86153eb367504a5db811b03f6b1f83d61602e4592ec0f44a",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_479, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5 * _484.x) + ((0.5 * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _5515 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _569, thread float4& gl_FragCoord)\n{\n    float2 _6752;\n    if (_569.fa_retro_b.z > 0.5)\n    {\n        _6752 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6752 = uv;\n    }\n    return _6752;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1520 = _569.fa_cl_info.x < 0.0;\n    bool _1527;\n    if (!_1520)\n    {\n        _1527 = _569.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1527 = _1520;\n    }\n    bool _1535;\n    if (!_1527)\n    {\n        _1535 = _569.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1535 = _1527;\n    }\n    bool _1542;\n    if (!_1535)\n    {\n        _1542 = _569.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1542 = _1535;\n    }\n    bool _1549;\n    if (!_1542)\n    {\n        _1549 = _569.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1549 = _1542;\n    }\n    if (_1549)\n    {\n        return float4(0.0);\n    }\n    float4 _1559 = float4(world_pos, 1.0);\n    float _1565 = dot(_569.fa_cl_vpw, _1559);\n    if (!(_1565 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1587 = float2(dot(_569.fa_cl_vpx, _1559), dot(_569.fa_cl_vpy, _1559)) / float2(_1565);\n    int _1591 = int(_569.fa_cl_grid.x);\n    int _1595 = int(_569.fa_cl_grid.y);\n    int param = (int(_569.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_569.fa_cl_fwd.xyz, world_pos) + _569.fa_cl_fwd.w, _569.fa_cl_grid.w) / _569.fa_cl_grid.w) * _569.fa_cl_grid.z)), 0, int(_569.fa_cl_info.y) - 1) * _1595) + clamp(int(floor(((_1587.y * 0.5) + 0.5) * _569.fa_cl_grid.y)), 0, _1595 - 1)) * _1591)) + clamp(int(floor(((_1587.x * 0.5) + 0.5) * _569.fa_cl_grid.x)), 0, _1591 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1671 = fa_cluster_texel(param, _569, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1671.x), int(_1671.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6496 = dot(_569.fa_ct_fwd.xyz, world_pos) + _569.fa_ct_fwd.w;\n    float _6499 = fwidth(_6496);\n    bool _6502 = _569.fa_ct_b.y > 0.5;\n    bool _6509;\n    if (!_6502)\n    {\n        _6509 = _569.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6509 = _6502;\n    }\n    if (_6509)\n    {\n        fa_rt_slope = fast::min(1.5 * _6499, 0.100000001490116119384765625 * _6496);\n    }\n    fa_cl_ndir = int(_569.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6524 = fa_cluster_lookup(param, _569, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6524.x;\n    fa_cl_local = _6524.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _6736 = fa_linear_to_srgb(param);\n        c = _6736;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _6744 = fa_srgb_to_linear(param_1);\n            c = _6744;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _452;\n    if (bool(i.front_facing))\n    {\n        _452 = i.world_normal;\n    }\n    else\n    {\n        _452 = -i.world_normal;\n    }\n    float3 _476 = fast::normalize(i.world_tangent.xyz - (_452 * dot(_452, i.world_tangent.xyz)));\n    float3 _503 = fast::normalize(((_476 * m.x) + ((cross(_452, _476) * i.world_tangent.w) * m.y)) + (_452 * m.z));\n    float3 _506;\n    if (bool(i.front_facing))\n    {\n        _506 = _503;\n    }\n    else\n    {\n        _506 = -_503;\n    }\n    return _506;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _569, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_569.fa_env_horizon.w));\n    float param = _569.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6898 = fa_tex_fix(param_2, param_3);\n    float4 _9883 = base_t;\n    _9883.x = _6898.x;\n    _9883.y = _6898.y;\n    _9883.z = _6898.z;\n    base_t = _9883;\n    float4 _6912 = (_9883 * _569.fa_base_color) * i.vertex_color;\n    float3 _9625 = i.world_normal;\n    float2 _9648 = float2(0.0);\n    if (_569.fa_maps.z > 0.5)\n    {\n        float param_4 = _569.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_569.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6948 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6948 * 2.0) - float3(1.0);\n        bool _6955 = _569.fa_layers_f.w > 0.5;\n        bool _6962;\n        if (_6955)\n        {\n            _6962 = _569.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _6962 = _6955;\n        }\n        if (_6962)\n        {\n            _9648 = m.xy;\n        }\n        else\n        {\n            float3 _6971 = m;\n            float2 _6973 = _6971.xy * _569.fa_maps.x;\n            float3 _9891 = _6971;\n            _9891.x = _6973.x;\n            _9891.y = _6973.y;\n            m = _9891;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _9891;\n            _9625 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_569.fa_env_horizon.w));\n    float param_10 = _569.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7003 = fa_tex_fix(param_12, param_13);\n    float4 _9894 = mrt;\n    _9894.x = _7003.x;\n    _9894.y = _7003.y;\n    _9894.z = _7003.z;\n    mrt = _9894;\n    float4 _7033 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_569.fa_env_horizon.w));\n    float param_14 = _569.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _7033.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7044 = fa_tex_fix(param_16, param_17);\n    float param_18 = _569.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_569.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7076 = fa_tex_fix(param_20, param_21);\n    float _9630 = _569.fa_layers_a.x;\n    float _9631 = _569.fa_layers_a.y;\n    float _9634 = _569.fa_layers_a.z;\n    float _9633 = _569.fa_layers_b.w;\n    float _9636 = _569.fa_layers_c.x;\n    if (_569.fa_layers_c.z > 0.5)\n    {\n        if (mod(_569.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _9630 *= _7044.y;\n            _9631 *= _7044.z;\n            _9633 *= _7033.w;\n        }\n        if (_569.fa_layers_c.z > 1.5)\n        {\n            _9634 *= mrt.x;\n            _9636 *= mrt.w;\n        }\n    }\n    return Surface{ _6912.xyz, _6912.w, _9625, fast::clamp(_569.fa_pbr.x * _7003.z, 0.0, 1.0), fast::clamp(_569.fa_pbr.y * _7003.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_569.fa_maps.y * (_7044.x - 1.0)), _569.fa_emissive.xyz + (_569.fa_model_emissive.xyz * _7076), _9630, _9631, _569.fa_layers_b.xyz, _9633, _9634, _569.fa_layers_a.w, _9636, _569.fa_layers_c.y, _569.fa_layers_d.xyz, _569.fa_tr_a.x, _569.fa_tr_a.y, _569.fa_tr_b.xyz, _569.fa_tr_a.z, _569.fa_layers_e.x, _569.fa_layers_e.y, _569.fa_layers_e.z, _569.fa_layers_f.xyz, _569.fa_layers_e.w, _9648 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1751 = rect.zw - rect.xy;\n    float2 _1755 = _1751 * atlas;\n    float2 _1759 = ddx * _1755;\n    float2 _1763 = ddy * _1755;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1751)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1759, _1759), dot(_1763, _1763)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1796 = _569.fa_counts.y < 0.5;\n    bool _1803;\n    if (!_1796)\n    {\n        _1803 = _569.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1803 = _1796;\n    }\n    if (_1803)\n    {\n        return;\n    }\n    float3 _1809 = dfdx(world_pos);\n    float3 _1812 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1816 = fa_cluster_texel(param, _569, fa_light_tex, fa_shadow_smp);\n    int _1820 = int(_1816.w);\n    if (_1820 < 1)\n    {\n        return;\n    }\n    int _1830 = int(_569.fa_counts.y + 0.5);\n    int param_1 = _1830;\n    float4 _1834 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1837 = _1834.yz;\n    int _1841 = int(_1834.w);\n    int param_2 = _1830 + 1;\n    float4 _1846 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1847 = _1846.x;\n    int _1853 = int(_569.fa_counts.w + 0.5) - 1;\n    int _1857 = int(_1816.z);\n    float3 _2122;\n    for (int k = 0; k < _1820; k++)\n    {\n        int _1870 = _1857 + k;\n        int param_3 = _1841 + (_1870 >> 2);\n        int _1887 = (_1830 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1870 & 3]) * 7);\n        int param_4 = _1887 + 6;\n        float4 _1892 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1892.w + 0.5) >> _1853) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1887;\n        float4 _1907 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1887 + 1;\n        float4 _1912 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1887 + 2;\n        float4 _1917 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _1920 = _1907.xyz;\n        float _1925 = dot(_1920, world_pos) + _1907.w;\n        float3 _1927 = _1912.xyz;\n        float _1932 = dot(_1927, world_pos) + _1912.w;\n        float3 _1934 = _1917.xyz;\n        float _1939 = dot(_1934, world_pos) + _1917.w;\n        bool _1944 = abs(_1925) > 0.5;\n        bool _1952;\n        if (!_1944)\n        {\n            _1952 = abs(_1932) > 0.5;\n        }\n        else\n        {\n            _1952 = _1944;\n        }\n        bool _1960;\n        if (!_1952)\n        {\n            _1960 = abs(_1939) > 0.5;\n        }\n        else\n        {\n            _1960 = _1952;\n        }\n        if (_1960)\n        {\n            continue;\n        }\n        float _1975 = fast::clamp(dot(geo_normal, fast::normalize(_1934)) * _1892.z, 0.0, 1.0);\n        if (_1975 <= 0.0)\n        {\n            continue;\n        }\n        float _1995 = (fast::clamp((0.5 - abs(_1939)) * 10.0, 0.0, 1.0) * _1975) * _1892.x;\n        float2 _2003 = float2(_1925 + 0.5, 0.5 - _1932);\n        float2 _2013 = float2(dot(_1920, _1809), dot(_1927, _1809));\n        float2 _2023 = float2(dot(_1920, _1812), dot(_1927, _1812));\n        int param_8 = _1887 + 5;\n        float4 _2028 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1887 + 3;\n        float4 _2033 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1887 + 4;\n        float4 _2038 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2028.xyz;\n        bool _2048 = _2033.z > _2033.x;\n        if (_2048)\n        {\n            float4 param_11 = _2033;\n            float2 param_12 = _2003;\n            float2 param_13 = _1837;\n            float2 param_14 = _2013;\n            float2 param_15 = _2023;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1847 > 0.5) && (_1847 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2074 = fa_dc_to_linear(param_16);\n                float4 _9726 = tx;\n                _9726.x = _2074.x;\n                _9726.y = _2074.y;\n                _9726.z = _2074.z;\n                tx = _9726;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_1995 * tex_a) * _2028.w, 0.0, 1.0)));\n        if (_2038.z > _2038.x)\n        {\n            float4 param_17 = _2038;\n            float2 param_18 = _2003;\n            float2 param_19 = _1837;\n            float2 param_20 = _2013;\n            float2 param_21 = _2023;\n            float4 _2118 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1847 > 1.5)\n            {\n                float3 param_22 = _2118.xyz;\n                float3 _2128 = fa_dc_to_srgb(param_22);\n                _2122 = _2128;\n            }\n            else\n            {\n                _2122 = _2118.xyz;\n            }\n            float3 _2137 = (_2122 * 2.0) - float3(1.0);\n            float2 _2142 = _2137.xy * _1892.y;\n            float3 _2164 = (fast::normalize(_1920) * _2142.x) + (fast::normalize(_1927) * _2142.y);\n            float3 _2167 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2167, fast::normalize((_2167 * fast::max(_2137.z, 0.0500000007450580596923828125)) + (_2164 - (_2167 * dot(_2167, _2164)))), float3(fast::clamp(_1995 * (_2048 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _7407 = ix < org.x;\n    bool _7416;\n    if (!_7407)\n    {\n        _7416 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7416 = _7407;\n    }\n    bool _7424;\n    if (!_7416)\n    {\n        _7424 = iz < org.y;\n    }\n    else\n    {\n        _7424 = _7416;\n    }\n    bool _7433;\n    if (!_7424)\n    {\n        _7433 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7433 = _7424;\n    }\n    if (_7433)\n    {\n        return 0.0;\n    }\n    int _7443 = ((ix & 31) * 32) + (iz & 31);\n    int _7448 = base + (_7443 >> 2);\n    float4 _7459 = fa_light_tex.read(uint2(int2(_7448 & 1023, _7448 >> 10)), 0);\n    int _7462 = _7443 & 3;\n    float _7466;\n    if (_7462 == 0)\n    {\n        _7466 = _7459.x;\n    }\n    else\n    {\n        float _7474;\n        if (_7462 == 1)\n        {\n            _7474 = _7459.y;\n        }\n        else\n        {\n            float _7482;\n            if (_7462 == 2)\n            {\n                _7482 = _7459.z;\n            }\n            else\n            {\n                _7482 = _7459.w;\n            }\n            _7474 = _7482;\n        }\n        _7466 = _7474;\n    }\n    return float(y < (_7466 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_569.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _7512 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _7517 = _7512.xz - float2(0.5);\n    float2 _7520 = floor(_7517);\n    float2 _7524 = _7517 - _7520;\n    int _7528 = int(_7520.x);\n    int _7532 = int(_7520.y);\n    int _7536 = int(_569.fa_weather3.x);\n    int2 _7544 = int2(int(_569.fa_weather3.y), int(_569.fa_weather3.z));\n    int param = _7528;\n    int param_1 = _7532;\n    float _7552 = _7512.y;\n    float param_2 = _7552;\n    int param_3 = _7536;\n    int2 param_4 = _7544;\n    int _7560 = _7528 + 1;\n    int param_5 = _7560;\n    int param_6 = _7532;\n    float param_7 = _7552;\n    int param_8 = _7536;\n    int2 param_9 = _7544;\n    int _7574 = _7532 + 1;\n    int param_10 = _7528;\n    int param_11 = _7574;\n    float param_12 = _7552;\n    int param_13 = _7536;\n    int2 param_14 = _7544;\n    int param_15 = _7560;\n    int param_16 = _7574;\n    float param_17 = _7552;\n    int param_18 = _7536;\n    int2 param_19 = _7544;\n    float _7604 = _7524.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _7604), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _7604), _7524.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _569)\n{\n    return _569.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _7194 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _7204 = _7194 + float3(dot(_7194, _7194.yzx + float3(33.3300018310546875)));\n    return fract((_7204.x + _7204.y) * _7204.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _7218 = floor(p);\n    float2 _7221 = fract(p);\n    float2 _7229 = (_7221 * _7221) * (float2(3.0) - (_7221 * 2.0));\n    float2 _7234 = mod(_7218, float2(period));\n    float2 _7241 = mod(_7218 + float2(1.0), float2(period));\n    float2 param = _7234;\n    float2 param_1 = float2(_7241.x, _7234.y);\n    float _7253 = _7229.x;\n    float2 param_2 = float2(_7234.x, _7241.y);\n    float2 param_3 = _7241;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _7253), mix(fa_hash21(param_2), fa_hash21(param_3), _7253), _7229.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _569)\n{\n    float _7296 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7296 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _7304 = xz * 3.0;\n    float2 _7310 = mod(floor(_7304), float2(3840.0));\n    float2 param = _7310 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _7328 = fract(_7304) - float2(0.5);\n    float2 param_1 = _7310 + float2(3.0);\n    float2 param_2 = _7310 + float2(29.0);\n    float2 _7346 = _7328 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _7310 + float2(17.0);\n    float _7358 = fract((_569.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _7361 = length(_7346);\n    float _7366 = _7361 - (_7358 * 0.3499999940395355224609375);\n    return (_7346 / float2(fast::max(_7361, 9.9999997473787516355514526367188e-05))) * ((sin(_7366 * 70.0) * (((1.0 - _7358) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7366)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_7328.x), abs(_7328.y))))) * _7296);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _7620 = fast::clamp(_569.fa_weather.x, 0.0, 1.0);\n    float wet = _7620;\n    float _7624 = fast::clamp(_569.fa_weather.y, 0.0, 1.0);\n    float snow = _7624;\n    float _7628 = fast::clamp(_569.fa_weather.w, 0.0, 1.0);\n    float pud = _7628;\n    if (((_7620 <= 0.0) && (_7624 <= 0.0)) && (_7628 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7646 = 1.0 - fa_shelter(param, _569, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _7648 = wet;\n    float _7649 = _7648 * _7646;\n    wet = _7649;\n    float _7651 = snow;\n    float _7652 = _7651 * _7646;\n    snow = _7652;\n    float _7654 = pud;\n    float _7655 = _7654 * _7646;\n    pud = _7655;\n    if (((_7649 <= 0.0) && (_7652 <= 0.0)) && (_7655 <= 0.0))\n    {\n        return;\n    }\n    float3 _7670 = s.normal;\n    float _7674 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_7670).y);\n    float _7677 = s.metallic;\n    float _7679 = 1.0 - fast::clamp(_7677, 0.0, 1.0);\n    float _7683 = 1.0 - _7674;\n    float _7684 = wet * _7683;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7684) * _7679));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _7684);\n    float _7707 = (0.300000011920928955078125 * _7684) * _7679;\n    if (_7707 > s.clearcoat)\n    {\n        s.clearcoat = _7707;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7720;\n    if (pud > 0.0)\n    {\n        _7720 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7720 = 0.0;\n    }\n    if (_7720 > 0.0)\n    {\n        float2 _7738 = fa_world_pos.xz + fa_weather_origin(_569);\n        float2 param_1 = _7738 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_7738 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7772 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7720) * _7683;\n        if (_7772 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_7772));\n            float _7787 = fast::clamp(_569.fa_weather2.x, 0.0, 1.0);\n            if (_7787 > 0.0)\n            {\n                float2 param_5 = _7738;\n                float param_6 = _7787;\n                float param_7 = fa_footprint;\n                float2 _7799 = fa_ripples(param_5, param_6, param_7, _569);\n                n += (float3(_7799.x, 0.0, _7799.y) * _7772);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7772));\n            s.metallic *= (1.0 - _7772);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7772);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7772);\n            s.clearcoat = fast::max(s.clearcoat, _7772);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_569.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_7674 * 0.949999988079071044921875));\n    s.metallic *= _7683;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7674);\n    s.clearcoat *= _7683;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _569, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_569.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4598 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4598;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _569)\n{\n    return 1.0 + (3.0 * fast::clamp(_569.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _569, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5251 = (1.0 - _569.fa_rpa_tile.w) - _569.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _5256 = _569.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_5251 > 0.0005000000237487256526947021484375)\n    {\n        if (_5256)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _569.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _569, fa_env_smp, fa_probe_atlas) * _5251;\n            }\n        }\n        else\n        {\n            amb = _569.fa_ambient.xyz * _5251;\n        }\n    }\n    bool _5307 = _569.fa_rpa_tile.w > 0.0;\n    if (_5307)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _569.fa_rpa_tile.xy;\n            float param_4 = _569.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _569, fa_env_smp, fa_probe_atlas) * _569.fa_rpa_tile.w);\n        }\n    }\n    bool _5338 = _569.fa_rpb_tile.w > 0.0;\n    if (_5338)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _569.fa_rpb_tile.xy;\n            float param_7 = _569.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _569, fa_env_smp, fa_probe_atlas) * _569.fa_rpb_tile.w);\n        }\n    }\n    if ((_5256 || _5307) || _5338)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_569);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4618 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4621 = _4618.x;\n    float _4623 = _4618.z;\n    float2 e = float2(_4621, _4623);\n    if (_4618.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4623)) * ((_4621 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4621)) * ((_4623 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _7888 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _7893 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _7898 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _7903 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _7906 = _7903.z < 0.5;\n    bool _7914;\n    if (!_7906)\n    {\n        _7914 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _7914 = _7906;\n    }\n    if (_7914)\n    {\n        return float3(0.0);\n    }\n    float _7921 = fast::max(_7888.w, 9.9999997473787516355514526367188e-05);\n    float3 _7924 = _7893.xyz;\n    float3 _7928 = _7888.xyz;\n    float3 _7932 = (fa_world_pos - _7928) / float3(_7921);\n    float3 _7941 = fast::min(_7932 + float3(0.5), (_7924 - float3(0.5)) - _7932);\n    float _7950 = fast::min(_7941.x, fast::min(_7941.y, _7941.z));\n    if (!(_7950 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _7965 = _7924 - float3(1.0);\n    float3 _7966 = fast::clamp(_7932, float3(0.0), _7965);\n    float3 _7974 = fast::min(floor(_7966), fast::max(_7924 - float3(2.0), float3(0.0)));\n    float3 _7978 = _7966 - _7974;\n    float3 _7989 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7921));\n    int _7994 = int(_7898.y + 0.5);\n    float _7999 = 0.3257350027561187744140625 * n.y;\n    float _8003 = 0.3257350027561187744140625 * n.z;\n    float _8007 = 0.3257350027561187744140625 * n.x;\n    float _8014 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8021 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8030 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8037 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8050 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _8057 = 8 + int(_7903.w);\n    float _8084;\n    float _8097;\n    float _8111;\n    for (int k = 0; k < _8057; k++)\n    {\n        float _8070 = float(k & 1);\n        float _8074 = float((k >> 1) & 1);\n        float _8078 = float((k >> 2) & 1);\n        if (_8070 > 0.5)\n        {\n            _8084 = _7978.x;\n        }\n        else\n        {\n            _8084 = 1.0 - _7978.x;\n        }\n        if (_8074 > 0.5)\n        {\n            _8097 = _7978.y;\n        }\n        else\n        {\n            _8097 = 1.0 - _7978.y;\n        }\n        if (_8078 > 0.5)\n        {\n            _8111 = _7978.z;\n        }\n        else\n        {\n            _8111 = 1.0 - _7978.z;\n        }\n        float _8121 = (_8084 * _8097) * _8111;\n        if (!(_8121 > 0.0))\n        {\n            continue;\n        }\n        float3 _8134 = fast::min(_7974 + float3(_8070, _8074, _8078), _7965);\n        int _8154 = int(((_7898.x + _8134.x) + (_7893.x * (_8134.y + (_7893.y * _8134.z)))) + 0.5);\n        float2 _8168 = float2(float(_8154 % _7994) * 10.0, 1024.0 + (float(_8154 / _7994) * 11.0));\n        float2 param_4 = _8168 + float2(9.5, 10.5);\n        float4 _8176 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _8179 = _8176.y < 0.5;\n        bool _8188;\n        if (!_8179)\n        {\n            _8188 = _8176.x > _7903.y;\n        }\n        else\n        {\n            _8188 = _8179;\n        }\n        if (_8188)\n        {\n            continue;\n        }\n        float3 _8200 = _7989 - (_7928 + (_8134 * _7921));\n        float _8203 = length(_8200);\n        float3 _8209 = _8200 / float3(fast::max(_8203, 9.9999997473787516355514526367188e-05));\n        float _8219 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_8209, n) + 1.0) * 0.5);\n        float w = _8121 * (_8219 * _8219);\n        float3 param_5 = _8209;\n        float2 param_6 = (_8168 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _8238 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _8245 = _8203 / fast::max(_7898.z, 9.9999997473787516355514526367188e-05);\n        float _8248 = _8238.x;\n        if (_8245 > _8248)\n        {\n            float _8261 = fast::max(_8238.y - (_8248 * _8248), 0.0);\n            float _8266 = _8245 - _8248;\n            float _8275 = _8261 / fast::max(_8261 + (_8266 * _8266), 9.9999999600419720025001879548654e-13);\n            w *= ((_8275 * _8275) * _8275);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _8168 + float2(0.5, 10.5);\n        float2 param_8 = _8168 + float2(1.5, 10.5);\n        float2 param_9 = _8168 + float2(2.5, 10.5);\n        float2 param_10 = _8168 + float2(3.5, 10.5);\n        float2 param_11 = _8168 + float2(4.5, 10.5);\n        float2 param_12 = _8168 + float2(5.5, 10.5);\n        float2 param_13 = _8168 + float2(6.5, 10.5);\n        float2 param_14 = _8168 + float2(7.5, 10.5);\n        float2 param_15 = _8168 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _7999)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _8003)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _8007)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _8014)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _8021)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _8030)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _8037)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _8050)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_7950 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _8400;\n    if (_569.fa_gi.z > 0.5)\n    {\n        _8400 = _7903.x;\n    }\n    else\n    {\n        _8400 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_7898.w * _8400);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _8421 = _569.fa_stereo_px.x > 0.0;\n    bool _8429;\n    if (_8421)\n    {\n        _8429 = gl_FragCoord.x >= _569.fa_stereo_px.x;\n    }\n    else\n    {\n        _8429 = _8421;\n    }\n    float4 _8430;\n    if (_8429)\n    {\n        _8430 = _569.fa_camera_pos_r;\n    }\n    else\n    {\n        _8430 = _569.fa_camera_pos;\n    }\n    float3 _8442 = fast::normalize(_8430.xyz - fa_world_pos);\n    int _8447 = int(_569.fa_gi.x + 0.5);\n    int _8452 = int(_569.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _8452) && (k < 8); k++)\n    {\n        int param = _8447 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _8442;\n        float3 _8477 = fa_gi_grid(param, param_1, param_2, param_3, _569, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _8482 = param_3 * left;\n        acc += (_8477 * _8482);\n        left -= _8482;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_569.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _8511 = fa_gi_light(param, param_1, _569, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _8511;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _569, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_569.fa_gi_px.x > 0.5)\n    {\n        float4 _8553 = float4(fa_world_pos, 1.0);\n        float2 _8572 = float2(dot(_569.fa_ct_vpx, _8553), dot(_569.fa_ct_vpy, _8553)) / float2(fast::max(dot(_569.fa_ct_vpw, _8553), 9.9999997473787516355514526367188e-05));\n        float _8581;\n        if (_569.fa_ct_a.y > 0.5)\n        {\n            _8581 = (_8572.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8581 = 0.5 - (_8572.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_8572.x * 0.5) + 0.5, _8581) * _569.fa_ct_a.zw), int2(0), int2(_569.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_569.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _569.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _569, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_569.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _569, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _5440 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5448 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5451 = int(_5440);\n    int _5454 = int(_5448);\n    float _5464 = _5448 - float(_5454);\n    int _5519 = (_5451 * 9) + _5454;\n    int _5539 = ((_5451 + 1) * 9) + _5454;\n    return mix(mix(_5515[_5519], _5515[_5519 + 1], _5464), mix(_5515[_5539], _5515[_5539 + 1], _5464), _5440 - float(_5451));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _9449 = false;\n    float _9450 = 1.0;\n    float _9451 = 1.0;\n    float _9452 = 1.0;\n    float _9453 = 0.0;\n    float _9454 = 0.0;\n    float _9455 = 0.0;\n    float _9456 = 0.0;\n    float _9458 = 1.0;\n    bool _9459 = false;\n    float3 _9460 = float3(0.0);\n    float _9461 = 1.0;\n    float _9462 = 1.0;\n    float _9463 = 1.0;\n    float _9464 = 0.0;\n    float _9465 = 0.0;\n    float3 _9466 = float3(1.0, 0.0, 0.0);\n    float3 _9467 = float3(0.0, 0.0, 1.0);\n    float _9468 = 1.0;\n    float _9469 = 1.0;\n    bool _9470 = false;\n    float _9471 = 0.0;\n    float3 _9472 = float3(1.0, 0.0, 0.0);\n    float _9473 = 0.0;\n    float _9474 = 0.0;\n    float3 _9475 = float3(1.0);\n    float _9476 = 0.0;\n    float _5598 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5602 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5607 = (_5598 != 1.0) || (_5602 != 1.5);\n    bool _5615;\n    if (!_5607)\n    {\n        _5615 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5615 = _5607;\n    }\n    if (_5615)\n    {\n        float _5623 = (_5602 - 1.0) / (_5602 + 1.0);\n        f0 = mix(fast::min(float3(_5623 * _5623) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5598, s.albedo, float3(metallic));\n        _9450 = mix(_5598, 1.0, metallic);\n        _9449 = true;\n    }\n    float _5650 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5650 > 0.0)\n    {\n        float _5658 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _9453 = _5650;\n        _9454 = _5658;\n        float _5665 = _5658 * _5658;\n        _9455 = _5665;\n        _9456 = _5665 * _5665;\n        float _5677 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _9458 = _5677;\n        _9451 = 1.0 - (_5650 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5677, 0.0, 1.0), 5.0))));\n        _9449 = true;\n    }\n    float3 _5696 = fast::max(s.sheen_color, float3(0.0));\n    float _5705 = fast::max(_5696.x, fast::max(_5696.y, _5696.z));\n    if (_5705 > 0.0)\n    {\n        float _5713 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _9459 = true;\n        _9460 = _5696;\n        _9461 = _5713;\n        _9462 = _5713 * _5713;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5713;\n        float _5730 = fa_sheen_albedo(param, param_1);\n        _9464 = _5730;\n        _9463 = 1.0 - fast::min(_5705 * _5730, 1.0);\n        _9449 = true;\n    }\n    _9452 = _9451 * _9463;\n    float _5749 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5749 != 0.0)\n    {\n        float3 _5764 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5764;\n        if (dot(_5764, _5764) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5780 = t;\n        float3 _5781 = fast::normalize(_5780);\n        t = _5781;\n        float3 _5806 = fast::normalize((_5781 * cos(s.anisotropy_rotation)) + ((cross(n, _5781) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _9466 = _5806;\n        _9467 = cross(n, _5806);\n        float _5816 = roughness * roughness;\n        float _5822 = mix(_5816, 1.0, _5749 * _5749);\n        bool _5824 = _5749 > 0.0;\n        _9468 = _5824 ? _5822 : _5816;\n        _9469 = _5824 ? _5816 : _5822;\n        _9465 = _5749;\n        _9449 = true;\n    }\n    float _5841 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5841 > 0.0)\n    {\n        float3 _5856 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5856;\n        if (dot(_5856, _5856) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5871 = t_1;\n        float3 _5872 = fast::normalize(_5871);\n        t_1 = _5872;\n        float3 _5881 = cross(n, _5872) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _9472 = fast::normalize((t_1 * s.hair_flow.x) + (_5881 * s.hair_flow.y));\n        }\n        else\n        {\n            _9472 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5881 * sin(s.anisotropy_rotation)));\n        }\n        _9470 = true;\n        _9471 = _5841;\n        _9473 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _9474 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _9475 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _9476 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5841;\n        _9449 = true;\n    }\n    return FaLayers{ short(_9449), _9450, _9451, _9452, _9453, _9454, _9455, _9456, i.world_normal, _9458, short(_9459), _9460, _9461, _9462, _9463, _9464, _9465, _9466, _9467, _9468, _9469, short(_9470), _9471, _9472, _9473, _9474, _9475, _9476 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _5404 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5407 = _5404.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_5407 * _5407, exp2((-9.27999973297119140625) * ndv)) * _5407) + _5404.y)) + _5404.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4837 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4844 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4851 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4857 = dot(bx.xyz, d);\n    float _4861 = dot(by.xyz, d);\n    float _4865 = dot(bz.xyz, d);\n    float _4871;\n    if (_4857 > 9.9999999747524270787835121154785e-07)\n    {\n        _4871 = (1.0 - _4837) / _4857;\n    }\n    else\n    {\n        float _4885;\n        if (_4857 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4885 = ((-1.0) - _4837) / _4857;\n        }\n        else\n        {\n            _4885 = 1000000015047466219876688855040.0;\n        }\n        _4871 = _4885;\n    }\n    float tx = _4871;\n    float _4902;\n    if (_4861 > 9.9999999747524270787835121154785e-07)\n    {\n        _4902 = (1.0 - _4844) / _4861;\n    }\n    else\n    {\n        float _4915;\n        if (_4861 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4915 = ((-1.0) - _4844) / _4861;\n        }\n        else\n        {\n            _4915 = 1000000015047466219876688855040.0;\n        }\n        _4902 = _4915;\n    }\n    float ty = _4902;\n    float _4931;\n    if (_4865 > 9.9999999747524270787835121154785e-07)\n    {\n        _4931 = (1.0 - _4851) / _4865;\n    }\n    else\n    {\n        float _4944;\n        if (_4865 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4944 = ((-1.0) - _4851) / _4865;\n        }\n        else\n        {\n            _4944 = 1000000015047466219876688855040.0;\n        }\n        _4931 = _4944;\n    }\n    float _4956 = tx;\n    float _4959 = (_4956 > 0.0) ? _4956 : 1000000015047466219876688855040.0;\n    tx = _4959;\n    float _4960 = ty;\n    float _4963 = (_4960 > 0.0) ? _4960 : 1000000015047466219876688855040.0;\n    ty = _4963;\n    float _4973 = fast::min(_4959, fast::min(_4963, (_4931 > 0.0) ? _4931 : 1000000015047466219876688855040.0));\n    if (_4973 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4989 = (fa_world_pos + (d * _4973)) - posw.xyz;\n    float3 _4994;\n    if (dot(_4989, _4989) > 1.0000000133514319600180897396058e-10)\n    {\n        _4994 = fast::normalize(_4989);\n    }\n    else\n    {\n        _4994 = d;\n    }\n    return _4994;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4670;\n    if (lv == 0)\n    {\n        _4670 = 0.0;\n    }\n    else\n    {\n        _4670 = res + 2.0;\n    }\n    float _4680;\n    if (lv == 0)\n    {\n        _4680 = 0.0;\n    }\n    else\n    {\n        _4680 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4670, _4680)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4726;\n    if (res > 64.5)\n    {\n        _4726 = 5.0;\n    }\n    else\n    {\n        _4726 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4741 = fast::clamp(rough, 0.0, 1.0) * (_4726 - 1.0);\n    int _4748 = int(fast::min(floor(_4741), _4726 - 2.0));\n    float _4753 = _4741 - float(_4748);\n    float3 param = d;\n    float2 _4757 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4748;\n    float2 param_4 = _4757;\n    float3 _4767 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4753 < 0.00200000009499490261077880859375)\n    {\n        return _4767;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4748 + 1;\n    float2 param_8 = _4757;\n    return mix(_4767, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4753));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _569, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _5020 = (1.0 - _569.fa_rpa_tile.w) - _569.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _5024 = _5020 > 0.0005000000237487256526947021484375;\n    bool _5031;\n    if (_5024)\n    {\n        _5031 = _569.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _5031 = _5024;\n    }\n    if (_5031)\n    {\n        float _5037 = rough * rough;\n        float _5066 = 0.60000002384185791015625 * _5037;\n        outc = mix(mix(_569.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_569.fa_env_horizon.xyz, _569.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _5037)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _5066, 0.0500000007450580596923828125 + _5066, d.y))), ((_569.fa_env_sky.xyz + _569.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_5037 * 0.60000002384185791015625)) * _5020;\n    }\n    float4 _5130;\n    float4 _5151;\n    float4 _5165;\n    float4 _5179;\n    float4 _5193;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _569.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _5020;\n        bool _5120;\n        if (_5024)\n        {\n            _5120 = _569.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _5120 = _5024;\n        }\n        bool run = _5120;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5130 = _569.fa_rpa_tile;\n            }\n            else\n            {\n                _5130 = _569.fa_rpb_tile;\n            }\n            origin = _5130.xy;\n            res = _5130.z;\n            wgt = _5130.w;\n            run = _5130.w > 0.0;\n            if (t == 1)\n            {\n                _5151 = _569.fa_rpa_pos;\n            }\n            else\n            {\n                _5151 = _569.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5165 = _569.fa_rpa_bx;\n            }\n            else\n            {\n                _5165 = _569.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5179 = _569.fa_rpa_by;\n            }\n            else\n            {\n                _5179 = _569.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5193 = _569.fa_rpa_bz;\n            }\n            else\n            {\n                _5193 = _569.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5151;\n                float4 param_2 = _5165;\n                float4 param_3 = _5179;\n                float4 param_4 = _5193;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_569);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _569, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5960 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5960, _5960) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5960), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5988;\n            if (L.aniso >= 0.0)\n            {\n                _5988 = L.b;\n            }\n            else\n            {\n                _5988 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5988, v), _5988), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6019 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6019.x) + (float3(L.f90) * _6019.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6089 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _6089.x) + _6089.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _569, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _569, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6140 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _6144 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _6155 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6155;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6140;\n    float param_5 = _6144;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_6140));\n    FaLayers _6172 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6172;\n    float3 param_8 = _6155;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6144;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _569, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 ambient(thread const SurfaceInput& i, thread const Surface& s, thread const float3& ambientColor, constant fa_mesh_fs_params& _569, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1, _569, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_569.fa_cl_info.x) + int(_569.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _569, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _569)\n{\n    return li * ((_569.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _569) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6466;\n    if (fa_lm.z > 0.5)\n    {\n        _6466 = 0.0;\n    }\n    else\n    {\n        _6466 = 1.0 - fast::clamp(_569.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6477 = _6466 < 1.0;\n    bool _6483;\n    if (_6477)\n    {\n        int param = li;\n        _6483 = fa_light_baked(param, _569, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6483 = _6477;\n    }\n    return _6483 ? _6466 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _569) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _747 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _760 = (c - (ru * hx)) - p;\n        float3 _766 = ru * (2.0 * hx);\n        float _772 = fast::max(dot(_766, _766), 9.9999999392252902907785028219223e-09);\n        float _776 = dot(_760, _766);\n        float t = fast::clamp((-_776) / _772, 0.0, 1.0);\n        if (_747)\n        {\n            float _791 = dot(r, _766);\n            float _797 = _772 - (_791 * _791);\n            if (abs(_797) > (9.9999997473787516355514526367188e-06 * _772))\n            {\n                t = fast::clamp(((dot(r, _760) * _791) - _776) / _797, 0.0, 1.0);\n            }\n        }\n        return (p + _760) + (_766 * t);\n    }\n    float3 q = p;\n    float _829 = dot(r, axis);\n    bool _837;\n    if (_747)\n    {\n        _837 = abs(_829) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _837 = _747;\n    }\n    if (_837)\n    {\n        float _847 = dot(c - p, axis) / _829;\n        if (_847 > 0.0)\n        {\n            q = p + (r * _847);\n        }\n    }\n    float3 _860 = q - c;\n    float2 xy = float2(dot(_860, ru), dot(_860, uu));\n    if (shape > 0.5)\n    {\n        float _875 = length(xy);\n        if (_875 > hx)\n        {\n            xy *= (hx / _875);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _667 = dot(d, right);\n    float _671 = dot(d, up);\n    float _682;\n    if (((_667 * _667) + (_671 * _671)) > 1.0000000133514319600180897396058e-10)\n    {\n        _682 = precise::atan2(_671, _667) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _682 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_682 - floor(_682)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _518 = abs(d);\n    float _520 = _518.x;\n    float _522 = _518.y;\n    bool _523 = _520 >= _522;\n    bool _531;\n    if (_523)\n    {\n        _531 = _520 >= _518.z;\n    }\n    else\n    {\n        _531 = _523;\n    }\n    int _532;\n    if (_531)\n    {\n        _532 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _546;\n        if (_522 >= _518.z)\n        {\n            _546 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _546 = (d.z > 0.0) ? 4 : 5;\n        }\n        _532 = _546;\n    }\n    return _532;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _913 = fa_light_base(param, _569);\n    bool _917 = _569.fa_ambient.w > 4.5;\n    int param_1 = _913;\n    float4 _921 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _913 + 1;\n    float4 _926 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _929 = _926.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _941 = _917 && (_929 > 2.5);\n    fa_light_is_area = _941;\n    bool _943 = _929 < 0.5;\n    float3 l;\n    if (_943)\n    {\n        l = fast::normalize(_921.xyz);\n        if (_917)\n        {\n            int param_3 = _913 + 6;\n            float4 _957 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_957.z > 0.5)\n            {\n                int param_4 = _913 + 4;\n                float4 _967 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _913 + 5;\n                float4 _972 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _957.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _967.xyz) * _967.w, (-dot(world_pos, _972.xyz)) * _972.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1002 = _921.xyz;\n        float3 _1004 = _1002 - world_pos;\n        float3 to_light = _1004;\n        float _1007 = length(_1004);\n        float reach = _1007;\n        bool front = true;\n        if (_941)\n        {\n            int param_8 = _913 + 7;\n            reach = fast::max(_1007 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _913 + 4;\n            float4 _1031 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _913 + 5;\n            float4 _1036 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _913 + 6;\n            float4 _1041 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1042 = _1041.w;\n            int param_12 = _913 + 2;\n            float3 _1049 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1051 = _1042 > 1.5;\n            bool _1059;\n            if (!_1051)\n            {\n                _1059 = dot(_1049, to_light) < 0.0;\n            }\n            else\n            {\n                _1059 = _1051;\n            }\n            front = _1059;\n            float3 r = float3(0.0);\n            bool _1066 = _569.fa_stereo_px.x > 0.0;\n            bool _1077;\n            if (_1066)\n            {\n                _1077 = gl_FragCoord.x >= _569.fa_stereo_px.x;\n            }\n            else\n            {\n                _1077 = _1066;\n            }\n            float4 _1078;\n            if (_1077)\n            {\n                _1078 = _569.fa_camera_pos_r;\n            }\n            else\n            {\n                _1078 = _569.fa_camera_pos;\n            }\n            float3 _1091 = _1078.xyz - world_pos;\n            bool _1095 = dot(n, n) > 0.5;\n            bool _1103;\n            if (_1095)\n            {\n                _1103 = dot(_1091, _1091) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1103 = _1095;\n            }\n            if (_1103)\n            {\n                r = reflect(-fast::normalize(_1091), fast::normalize(n));\n            }\n            float3 param_13 = _1002;\n            float3 param_14 = _1049;\n            float3 param_15 = _1031.xyz;\n            float3 param_16 = _1036.xyz;\n            float param_17 = _1031.w;\n            float param_18 = _1036.w;\n            float param_19 = _1042;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1139 = length(to_light);\n        dist = _1139;\n        l = to_light / float3(fast::max(_1139, 9.9999997473787516355514526367188e-05));\n        float _1153 = reach / fast::max(_921.w, 0.001000000047497451305389404296875);\n        float _1159 = fast::clamp(1.0 - (_1153 * _1153), 0.0, 1.0);\n        float _1161;\n        if (front)\n        {\n            _1161 = _1159 * _1159;\n        }\n        else\n        {\n            _1161 = 0.0;\n        }\n        atten = _1161;\n        bool _1172 = _929 < 2.5;\n        if ((_929 > 1.5) && _1172)\n        {\n            int param_22 = _913 + 2;\n            float4 _1180 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1190 = _1180.w;\n            int param_23 = _913 + 3;\n            float4 _1195 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1196 = _1195.x;\n            float cos_inner = _1196;\n            if (_1196 > 1.5)\n            {\n                cos_inner = mix(_1190, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1190, cos_inner, dot(-l, fast::normalize(_1180.xyz)));\n        }\n        if (_917 && (_929 < 1.5))\n        {\n            int param_24 = _913 + 6;\n            float4 _1220 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1220.z > 0.5)\n            {\n                float3 _1228 = -to_light;\n                int param_25 = _913 + 4;\n                int param_26 = _913 + 5;\n                float3 _1242 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1246 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1255 = float3(dot(_1228, _1242), dot(_1228, _1246), dot(_1228, cross(_1242, _1246)));\n                float3 param_27 = _1255;\n                int _1259 = fa_cube_face(param_27);\n                int param_28 = _1259;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1286 = float2(dot(_1255, cross(param_29, param_30)), dot(_1255, param_30)) / float2(fast::max(dot(_1255, param_29), 9.9999997473787516355514526367188e-05));\n                int _1290 = _1259 / 3;\n                float2 param_31 = _1220.xy + (float2(float(_1259 - (_1290 * 3)), float(_1290)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1286.x), 0.5 - (0.5 * _1286.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _913 + 7;\n            float4 _1320 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1320.z > 0.5)\n            {\n                int param_34 = _913 + 2;\n                int param_35 = _913 + 4;\n                int param_36 = _913 + 5;\n                float2 param_37 = _1320.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_917 && _1172)\n            {\n                int param_42 = _913 + 6;\n                float4 _1367 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _913 + 7;\n                float4 _1372 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1375 = _1367.z > 0.5;\n                bool _1382;\n                if (!_1375)\n                {\n                    _1382 = _1372.z > 0.5;\n                }\n                else\n                {\n                    _1382 = _1375;\n                }\n                if (_1382)\n                {\n                    int param_44 = _913 + 2;\n                    float4 _1389 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1393 = fast::normalize(_1389.xyz);\n                    int param_45 = _913 + 4;\n                    float4 _1398 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _913 + 5;\n                    float4 _1403 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1375)\n                    {\n                        float3 _1411 = -to_light;\n                        float _1418 = _1389.w;\n                        float _1434 = 0.5 / fast::max(dot(_1411, _1393) * (sqrt(fast::max(1.0 - (_1418 * _1418), 0.0)) / fast::max(_1418, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1367.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1411, _1398.xyz) * _1434), 0.5 - (dot(_1411, _1403.xyz) * _1434));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1372.z > 0.5)\n                    {\n                        float2 param_49 = _1372.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1393;\n                        float3 param_52 = _1398.xyz;\n                        float3 param_53 = _1403.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _9437 = _926.xyz * atten;\n    if (_917)\n    {\n        _9437 *= fa_light_tint;\n    }\n    int _1502;\n    if (_943)\n    {\n        _1502 = 0;\n    }\n    else\n    {\n        _1502 = ((_929 > 1.5) && (_929 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _9437, atten, 1.0, dist, _1502 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _4141 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _4144 = _4141.w > 0.5;\n    bool _4154;\n    if (_4144)\n    {\n        _4154 = abs(d - _4141.x) <= tol;\n    }\n    else\n    {\n        _4154 = _4144;\n    }\n    if (_4154)\n    {\n        best = fast::min(best, mod(floor(_4141.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2303 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2307;\n    if (conv.x < 0.5)\n    {\n        _2307 = _2303;\n    }\n    else\n    {\n        _2307 = (conv.y * conv.z) / (conv.z - (_2303 * (conv.z - conv.y)));\n    }\n    return _2307;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _569, thread float4& gl_FragCoord)\n{\n    float _2207;\n    if (gl_FragCoord.x >= _569.fa_stereo_px.x)\n    {\n        _2207 = _569.fa_stereo_px.x;\n    }\n    else\n    {\n        _2207 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2207, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _569, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2256, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2353 = fa_shadow_noise(_569, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2359 = float2(cos(_2353), sin(_2353));\n    float2 dir = _2359;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2368;\n        if (k < 0.0)\n        {\n            _2368 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2368 = k;\n        }\n        float _2391 = fast::clamp((_2368 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2409 = sqrt((float(i) + 0.5) * 0.0625) * _2391;\n            float2 param_3 = uv + (dir * (_2256.fa_shadow_bias.zw * _2409));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2423 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2423 < (zr - (_2409 * plane)))\n            {\n                sum += _2423;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2451 = sum / cnt;\n        float _2461;\n        if (k < 0.0)\n        {\n            _2461 = (-k) / fast::max(_2451, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2461 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2451, 0.0) * unit) * _2461) / texel_m;\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2359;\n    }\n    float lit = 0.0;\n    int _2489 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2489; i_1++)\n    {\n        float _2508 = sqrt((float(i_1) + 0.5) / float(_2489)) * radius;\n        float2 param_7 = uv + (dir * (_2256.fa_shadow_bias.zw * _2508));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2508 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2489);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2256, texture2d<float> fa_shadow_tex)\n{\n    bool _3287 = _569.fa_pbr.z < 0.5;\n    bool _3294;\n    if (!_3287)\n    {\n        _3294 = _2256.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3294 = _3287;\n    }\n    if (_3294)\n    {\n        return 1.0;\n    }\n    int param = (int(_2256.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3307 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3308 = _3307.x;\n    if (_3308 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3317 = int(_3308 + 0.5);\n    int param_1 = _3317;\n    float4 _3321 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3317 + 1;\n    float4 _3326 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3329 = _3321.y;\n    if (_3329 > 0.0)\n    {\n        float _3346 = 1.0 - smoothstep(0.75 * _3329, _3329, length(world - _2256.fa_shadow_eye.xyz));\n        fade = _3346;\n        if (_3346 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3321.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3370 = (_3317 + 2) + (face * 6);\n    int param_4 = _3370;\n    int param_5 = _3370 + 1;\n    int param_6 = _3370 + 3;\n    float4 _3384 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _3370 + 4;\n    float4 _3389 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _3370 + 5;\n    float4 _3394 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _3406 = _3394.x * fast::max(dot(_3384, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3411 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3434 = fast::clamp(dot(n, _3384.xyz), -1.0, 1.0);\n    float _3453 = fast::min(sqrt(1.0 - (_3434 * _3434)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3384, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3456 = _3326.y;\n    float _3458;\n    if (_3456 > 0.0)\n    {\n        _3458 = _3456;\n    }\n    else\n    {\n        _3458 = 1.5 * _3406;\n    }\n    float4 _3478 = float4(world + (n * (_3458 * sqrt(1.0 - (_3411 * _3411)))), 1.0);\n    float _3482 = dot(_3384, _3478);\n    float _3485 = _3394.y;\n    if (_3482 < _3485)\n    {\n        return 1.0;\n    }\n    float2 _3500 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3478), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3478)) / float2(_3482);\n    float _3502 = _3500.x;\n    bool _3505 = _3502 < _3389.x;\n    bool _3514;\n    if (!_3505)\n    {\n        _3514 = _3502 > _3389.z;\n    }\n    else\n    {\n        _3514 = _3505;\n    }\n    bool _3523;\n    if (!_3514)\n    {\n        _3523 = _3500.y < _3389.y;\n    }\n    else\n    {\n        _3523 = _3514;\n    }\n    bool _3532;\n    if (!_3523)\n    {\n        _3532 = _3500.y > _3389.w;\n    }\n    else\n    {\n        _3532 = _3523;\n    }\n    if (_3532)\n    {\n        return 1.0;\n    }\n    float _3538 = _3326.x;\n    float _3540;\n    if (_3538 > 0.0)\n    {\n        _3540 = _3538;\n    }\n    else\n    {\n        _3540 = 1.5 * _3406;\n    }\n    float2 param_9 = _3500;\n    float4 param_10 = _3389;\n    float param_11 = _3482 - (_3540 * (1.0 + (0.5 * _3453)));\n    float param_12 = _3406;\n    float param_13 = 1.0;\n    float param_14 = _3394.z * 0.25;\n    float param_15 = (_3406 * fast::min(_3453, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3485, _3394.z);\n    int param_17 = int(_3321.z + 0.5);\n    float param_18 = _3321.w;\n    float _3591 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_rmax, fa_shadow_want, _569, fa_shadow_smp, gl_FragCoord, _2256, fa_shadow_tex);\n    return mix(1.0, _3591, fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread float& fa_rt_slope, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2256, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4174 = _569.fa_ct_b.w > 0.5;\n    bool _4180;\n    if (_4174)\n    {\n        _4180 = _569.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4180 = _4174;\n    }\n    bool _4186;\n    if (_4180)\n    {\n        _4186 = _2256.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _4186 = _4180;\n    }\n    if (_4186)\n    {\n        int param = (int(_2256.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _4198 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _4199 = _4198.z;\n        if (_4199 > 0.5)\n        {\n            traced = true;\n            float _4212 = dot(_569.fa_ct_fwd.xyz, world) + _569.fa_ct_fwd.w;\n            float _4218 = ((0.00200000009499490261077880859375 * _4212) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _4224 = float4(world, 1.0);\n            float _4229 = dot(_569.fa_ct_vpw, _4224);\n            if (_4229 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _4246 = float2(dot(_569.fa_ct_vpx, _4224), dot(_569.fa_ct_vpy, _4224)) / float2(_4229);\n                float _4251 = (_4246.x * 0.5) + 0.5;\n                float _4255;\n                if (_569.fa_ct_a.y > 0.5)\n                {\n                    _4255 = (_4246.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4255 = 0.5 - (_4246.y * 0.5);\n                }\n                bool _4271 = _4251 >= 0.0;\n                bool _4277;\n                if (_4271)\n                {\n                    _4277 = _4251 < 1.0;\n                }\n                else\n                {\n                    _4277 = _4271;\n                }\n                bool _4283;\n                if (_4277)\n                {\n                    _4283 = _4255 >= 0.0;\n                }\n                else\n                {\n                    _4283 = _4277;\n                }\n                bool _4289;\n                if (_4283)\n                {\n                    _4289 = _4255 < 1.0;\n                }\n                else\n                {\n                    _4289 = _4283;\n                }\n                if (_4289)\n                {\n                    int2 _4296 = int2(_569.fa_ct_a.zw);\n                    int2 _4307 = clamp(int2(float2(_4251, _4255) * _569.fa_ct_a.zw), int2(0), _4296 - int2(1));\n                    float _4311;\n                    if (_4199 < 1.5)\n                    {\n                        _4311 = 1.0;\n                    }\n                    else\n                    {\n                        _4311 = (_4199 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _4326 = fa_screen_tex.read(uint2(_4307), 0);\n                    bool _4329 = _4326.w > 0.5;\n                    bool _4339;\n                    if (_4329)\n                    {\n                        _4339 = abs(_4212 - _4326.x) <= _4218;\n                    }\n                    else\n                    {\n                        _4339 = _4329;\n                    }\n                    if (_4339)\n                    {\n                        best = mod(floor(_4326.z / _4311), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4307 + int2(-1);\n                        int2 param_2 = _4296;\n                        float param_3 = _4212;\n                        float param_4 = _4218;\n                        float param_5 = _4311;\n                        float param_6 = best;\n                        float _4364 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _4364;\n                        int2 param_7 = _4307 + int2(0, -1);\n                        int2 param_8 = _4296;\n                        float param_9 = _4212;\n                        float param_10 = _4218;\n                        float param_11 = _4311;\n                        float param_12 = _4364;\n                        float _4379 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _4379;\n                        int2 param_13 = _4307 + int2(1, -1);\n                        int2 param_14 = _4296;\n                        float param_15 = _4212;\n                        float param_16 = _4218;\n                        float param_17 = _4311;\n                        float param_18 = _4379;\n                        float _4394 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _4394;\n                        int2 param_19 = _4307 + int2(-1, 0);\n                        int2 param_20 = _4296;\n                        float param_21 = _4212;\n                        float param_22 = _4218;\n                        float param_23 = _4311;\n                        float param_24 = _4394;\n                        float _4409 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _4409;\n                        int2 param_25 = _4307 + int2(1, 0);\n                        int2 param_26 = _4296;\n                        float param_27 = _4212;\n                        float param_28 = _4218;\n                        float param_29 = _4311;\n                        float param_30 = _4409;\n                        float _4424 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _4424;\n                        int2 param_31 = _4307 + int2(-1, 1);\n                        int2 param_32 = _4296;\n                        float param_33 = _4212;\n                        float param_34 = _4218;\n                        float param_35 = _4311;\n                        float param_36 = _4424;\n                        float _4439 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _4439;\n                        int2 param_37 = _4307 + int2(0, 1);\n                        int2 param_38 = _4296;\n                        float param_39 = _4212;\n                        float param_40 = _4218;\n                        float param_41 = _4311;\n                        float param_42 = _4439;\n                        float _4454 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _4454;\n                        int2 param_43 = _4307 + int2(1);\n                        int2 param_44 = _4296;\n                        float param_45 = _4212;\n                        float param_46 = _4218;\n                        float param_47 = _4311;\n                        float param_48 = _4454;\n                        float _4469 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _4469;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4472 = !traced;\n    bool _4479;\n    if (!_4472)\n    {\n        _4479 = _569.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4479 = _4472;\n    }\n    if (_4479)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _4492 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, _569, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2256, fa_shadow_tex);\n        m = _4492;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2256)\n{\n    int param = (int(_2256.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_sample(thread const int& level0, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2256, texture2d<float> fa_shadow_tex)\n{\n    int param = level0;\n    float4 _2725 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2256);\n    int param_1 = 12;\n    float4 _2729 = fa_vsm_texel(param_1, fa_light_tex, fa_shadow_smp, _2256);\n    int param_2 = 13;\n    float4 _2733 = fa_vsm_texel(param_2, fa_light_tex, fa_shadow_smp, _2256);\n    int param_3 = 14;\n    float4 _2736 = fa_vsm_texel(param_3, fa_light_tex, fa_shadow_smp, _2256);\n    float _2741 = exp2(float(level0));\n    float3 _2746 = _2729.xyz;\n    float3 _2750 = _2733.xyz;\n    float2 _2754 = _2725.xy;\n    float2 _2757 = float2(0.125 * _2741);\n    float2 _2759 = floor((float2(dot(world, _2746), dot(world, _2750)) - _2754) / _2757);\n    float _2761 = _2759.x;\n    bool _2762 = _2761 < 0.0;\n    bool _2769;\n    if (!_2762)\n    {\n        _2769 = _2759.y < 0.0;\n    }\n    else\n    {\n        _2769 = _2762;\n    }\n    bool _2776;\n    if (!_2769)\n    {\n        _2776 = _2761 >= 64.0;\n    }\n    else\n    {\n        _2776 = _2769;\n    }\n    bool _2783;\n    if (!_2776)\n    {\n        _2783 = _2759.y >= 64.0;\n    }\n    else\n    {\n        _2783 = _2776;\n    }\n    if (_2783)\n    {\n        return -1.0;\n    }\n    int2 _2797 = (int2(_2725.zw + float2(0.5)) + int2(_2759)) & int2(63);\n    int _2805 = (_2797.y * 64) + _2797.x;\n    int param_4 = (1024 * (1 + level0)) + (_2805 >> 2);\n    float4 _2815 = fa_vsm_texel(param_4, fa_light_tex, fa_shadow_smp, _2256);\n    int _2818 = _2805 & 3;\n    float _2822;\n    if (_2818 == 0)\n    {\n        _2822 = _2815.x;\n    }\n    else\n    {\n        float _2830;\n        if (_2818 == 1)\n        {\n            _2830 = _2815.y;\n        }\n        else\n        {\n            float _2838;\n            if (_2818 == 2)\n            {\n                _2838 = _2815.z;\n            }\n            else\n            {\n                _2838 = _2815.w;\n            }\n            _2830 = _2838;\n        }\n        _2822 = _2830;\n    }\n    if (_2822 < 0.5)\n    {\n        return -1.0;\n    }\n    float _2858 = float(_2822 > 8191.5);\n    int _2867 = int((_2822 - (_2858 * 8192.0)) + 0.5) - 1;\n    int _2872 = int(_2736.w + 0.5);\n    int param_5 = 16;\n    float4 _2875 = fa_vsm_texel(param_5, fa_light_tex, fa_shadow_smp, _2256);\n    float _2879 = _2741 * 0.0009765625;\n    float _2884 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2890 = sqrt(1.0 - (_2884 * _2884));\n    float _2896 = fast::min(_2890 / fast::max(_2884, 0.20000000298023223876953125), 4.0);\n    float _2901;\n    if (_2256.fa_shadow_bias.y > 0.0)\n    {\n        _2901 = _2256.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2901 = _2741 * 0.00146484375;\n    }\n    float3 _2917 = world + (n * (_2901 * _2890));\n    int _2947 = _2867 / _2872;\n    float2 _2963 = (float2(float(_2867 - (_2947 * _2872)), float(_2947)) * 136.0) + float2(4.0, 4.0 + _2875.w);\n    float2 _2969 = _2875.xy;\n    float _2994 = fast::max(_2875.z, 0.001000000047497451305389404296875);\n    float _2999;\n    if (_2256.fa_shadow_bias.x > 0.0)\n    {\n        _2999 = _2256.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2999 = _2741 * 0.00146484375;\n    }\n    fa_vsm_fresh = _2858;\n    float2 param_6 = (_2963 + fast::clamp((((float2(dot(_2917, _2746), dot(_2917, _2750)) - _2754) / _2757) - _2759) * 128.0, float2(-4.0), float2(132.0))) / _2969;\n    float4 param_7 = float4((_2963 - float2(3.5)) / _2969, (_2963 + float2(131.5)) / _2969);\n    float param_8 = fast::clamp((dot(_2917, _2736.xyz) - _2729.w) * _2733.w, 0.0, 1.0) - ((_2999 * (1.0 + (0.5 * _2896))) / _2994);\n    float param_9 = _2879;\n    float param_10 = _2994;\n    float param_11 = _2994 * 0.25;\n    float param_12 = ((_2879 * fast::min(_2896, 3.0)) * 0.5) / _2994;\n    float3 param_13 = float3(0.0);\n    int param_14 = int(_2256.fa_shadow_cfg.z + 0.5);\n    float param_15 = _2256.fa_shadow_cfg.w;\n    float _3061 = fa_shadow_filter(param_6, param_7, param_8, param_9, param_10, param_11, param_12, param_13, param_14, param_15, fa_shadow_rmax, fa_shadow_want, _569, fa_shadow_smp, gl_FragCoord, _2256, fa_shadow_tex);\n    return _3061;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2256, texture2d<float> fa_shadow_tex)\n{\n    float _3073 = dot(world - _2256.fa_shadow_eye.xyz, _2256.fa_shadow_fwd.xyz);\n    if (_3073 > _2256.fa_shadow_split.x)\n    {\n        return 1.0;\n    }\n    int param = 15;\n    float4 _3085 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2256);\n    int _3090 = int(_3085.w + 0.5);\n    float _3105 = log2(fast::max(((_3085.x * _3073) + _3085.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3085.z;\n    int _3111 = clamp(int(floor(_3105)), 0, _3090);\n    bool _3123 = _3111 < _3090;\n    float _3125;\n    if (((_2256.fa_shadow_cfg.y > 0.0) && (_3105 > 0.0)) && _3123)\n    {\n        _3125 = fast::clamp((fract(_3105) - (1.0 - _2256.fa_shadow_cfg.y)) / _2256.fa_shadow_cfg.y, 0.0, 1.0);\n    }\n    else\n    {\n        _3125 = 0.0;\n    }\n    bool _3147 = (int(_2256.fa_shadow_cfg.z + 0.5) == 2) && _3123;\n    bool wide = _3147;\n    int _3150;\n    if (_3147)\n    {\n        _3150 = min((_3111 + 2), _3090);\n    }\n    else\n    {\n        _3150 = _3111;\n    }\n    int level0 = _3150;\n    fa_shadow_rmax = 3.5;\n    float s = -1.0;\n    float s2 = -1.0;\n    int shown = -1;\n    float shown_fresh = 0.0;\n    int _3166 = _3090 + 3;\n    for (int i = 0; i < _3166; i++)\n    {\n        if (level0 > _3090)\n        {\n            break;\n        }\n        int param_1 = level0;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3191 = fa_vsm_sample(param_1, param_2, param_3, param_4, fa_shadow_rmax, fa_shadow_want, fa_vsm_fresh, _569, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2256, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            bool _3201 = (_3191 >= 0.0) && (_3191 < 1.0);\n            bool _3212;\n            if (_3201)\n            {\n                _3212 = (fa_shadow_want * exp2(float(level0 - _3111))) > 3.5;\n            }\n            else\n            {\n                _3212 = _3201;\n            }\n            if (!_3212)\n            {\n                level0 = _3111;\n                continue;\n            }\n            s = _3191;\n            shown = level0;\n            shown_fresh = fa_vsm_fresh;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = _3191;\n            break;\n        }\n        if (_3191 < 0.0)\n        {\n            level0++;\n            continue;\n        }\n        s = _3191;\n        shown = level0;\n        shown_fresh = fa_vsm_fresh;\n        if ((_3125 <= 0.0) || (level0 != _3111))\n        {\n            break;\n        }\n        level0++;\n    }\n    fa_shadow_rmax = 16.0;\n    fa_vsm_level = shown;\n    fa_vsm_fresh = shown_fresh;\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (s2 >= 0.0)\n    {\n        s = mix(s, s2, _3125);\n    }\n    float _3272 = fast::max(_2256.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2256.fa_shadow_split.x;\n    return mix(s, 1.0, fast::clamp((_3073 - (_2256.fa_shadow_split.x - _3272)) / _3272, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2256)\n{\n    float _2246;\n    if (i == 0)\n    {\n        _2246 = _2256.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2262;\n        if (i == 1)\n        {\n            _2262 = _2256.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2270;\n            if (i == 2)\n            {\n                _2270 = _2256.fa_shadow_split.z;\n            }\n            else\n            {\n                _2270 = _2256.fa_shadow_split.w;\n            }\n            _2262 = _2270;\n        }\n        _2246 = _2262;\n    }\n    return _2246;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _569, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2256, texture2d<float> fa_shadow_tex)\n{\n    float _2554 = fast::max(_2256.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2559 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2565 = sqrt(1.0 - (_2559 * _2559));\n    float _2573 = fast::min(_2565 / fast::max(_2559, 0.20000000298023223876953125), 4.0);\n    float _2578;\n    if (_2256.fa_shadow_bias.y > 0.0)\n    {\n        _2578 = _2256.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2578 = 1.5 * _2256.fa_shadow_info[ci].x;\n    }\n    float4 _2603 = _2256.fa_shadow_mat[ci] * float4(world + (n * (_2578 * _2565)), 1.0);\n    float _2610 = _2603.x;\n    bool _2613 = _2610 < _2256.fa_shadow_rect[ci].x;\n    bool _2622;\n    if (!_2613)\n    {\n        _2622 = _2610 > _2256.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2622 = _2613;\n    }\n    bool _2631;\n    if (!_2622)\n    {\n        _2631 = _2603.y < _2256.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2631 = _2622;\n    }\n    bool _2640;\n    if (!_2631)\n    {\n        _2640 = _2603.y > _2256.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2640 = _2631;\n    }\n    bool _2647;\n    if (!_2640)\n    {\n        _2647 = _2603.z > 1.0;\n    }\n    else\n    {\n        _2647 = _2640;\n    }\n    if (_2647)\n    {\n        return -1.0;\n    }\n    float _2655;\n    if (_2256.fa_shadow_bias.x > 0.0)\n    {\n        _2655 = _2256.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2655 = 1.5 * _2256.fa_shadow_info[ci].x;\n    }\n    float2 param = _2603.xy;\n    float4 param_1 = _2256.fa_shadow_rect[ci];\n    float param_2 = _2603.z - ((_2655 * (1.0 + (0.5 * _2573))) / _2554);\n    float param_3 = _2256.fa_shadow_info[ci].x;\n    float param_4 = _2554;\n    float param_5 = _2554 * 0.25;\n    float param_6 = ((_2256.fa_shadow_info[ci].x * fast::min(_2573, 3.0)) * 0.5) / _2554;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2256.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2256.fa_shadow_cfg.w;\n    float _2708 = fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_rmax, fa_shadow_want, _569, fa_shadow_smp, gl_FragCoord, _2256, fa_shadow_tex);\n    return _2708;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2256, texture2d<float> fa_shadow_tex)\n{\n    if (_569.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3607 = int(_2256.fa_shadow_cfg.x + 0.5);\n    if (_3607 < 1)\n    {\n        return 1.0;\n    }\n    if (_2256.fa_shadow_lcfg.y > 0.5)\n    {\n        float3 param = world;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _3624 = fa_vsm_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _569, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2256, fa_shadow_tex);\n        return _3624;\n    }\n    float _3635 = dot(world - _2256.fa_shadow_eye.xyz, _2256.fa_shadow_fwd.xyz);\n    int param_3 = _3607 - 1;\n    if (_3635 > fa_shadow_split_at(param_3, _2256))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3647 = _3607 > 1;\n    bool _3654;\n    if (_3647)\n    {\n        _3654 = _3635 > _2256.fa_shadow_split.x;\n    }\n    else\n    {\n        _3654 = _3647;\n    }\n    if (_3654)\n    {\n        ci = 1;\n    }\n    bool _3658 = _3607 > 2;\n    bool _3665;\n    if (_3658)\n    {\n        _3665 = _3635 > _2256.fa_shadow_split.y;\n    }\n    else\n    {\n        _3665 = _3658;\n    }\n    if (_3665)\n    {\n        ci = 2;\n    }\n    bool _3669 = _3607 > 3;\n    bool _3676;\n    if (_3669)\n    {\n        _3676 = _3635 > _2256.fa_shadow_split.z;\n    }\n    else\n    {\n        _3676 = _3669;\n    }\n    if (_3676)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3687 = min(_3607, 4);\n    float _3728;\n    for (int c = ci; c < _3687; c++)\n    {\n        int param_4 = c;\n        float3 param_5 = world;\n        float3 param_6 = n;\n        float3 param_7 = l;\n        float _3707 = fa_shadow_cascade(param_4, param_5, param_6, param_7, fa_shadow_rmax, fa_shadow_want, _569, fa_shadow_smp, gl_FragCoord, _2256, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3707;\n            break;\n        }\n        if (_3707 < 0.0)\n        {\n            continue;\n        }\n        s = _3707;\n        ci = c;\n        if (_2256.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_8 = ci - 1;\n                _3728 = fa_shadow_split_at(param_8, _2256);\n            }\n            else\n            {\n                _3728 = _2256.fa_shadow_fwd.w;\n            }\n            int param_9 = ci;\n            float _3747 = _2256.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_9, _2256) - _3728, 9.9999997473787516355514526367188e-05);\n            int param_10 = ci;\n            t = fast::clamp((_3635 - (fa_shadow_split_at(param_10, _2256) - _3747)) / _3747, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3779;\n        if ((ci + 1) < _3607)\n        {\n            _3779 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3779 = 1.0;\n        }\n        s = mix(s, _3779, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2256, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3948 = _569.fa_ct_b.y > 0.5;\n    bool _3954;\n    if (_3948)\n    {\n        _3954 = _569.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3954 = _3948;\n    }\n    if (_3954)\n    {\n        float _3968 = dot(_569.fa_ct_fwd.xyz, fa_world_pos) + _569.fa_ct_fwd.w;\n        float4 _3976 = float4(fa_world_pos, 1.0);\n        float _3982 = dot(_569.fa_ct_vpw, _3976);\n        if (_3982 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4001 = float2(dot(_569.fa_ct_vpx, _3976), dot(_569.fa_ct_vpy, _3976)) / float2(_3982);\n            float _4006 = (_4001.x * 0.5) + 0.5;\n            float _4010;\n            if (_569.fa_ct_a.y > 0.5)\n            {\n                _4010 = (_4001.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4010 = 0.5 - (_4001.y * 0.5);\n            }\n            bool _4026 = _4006 >= 0.0;\n            bool _4032;\n            if (_4026)\n            {\n                _4032 = _4006 < 1.0;\n            }\n            else\n            {\n                _4032 = _4026;\n            }\n            bool _4038;\n            if (_4032)\n            {\n                _4038 = _4010 >= 0.0;\n            }\n            else\n            {\n                _4038 = _4032;\n            }\n            bool _4044;\n            if (_4038)\n            {\n                _4044 = _4010 < 1.0;\n            }\n            else\n            {\n                _4044 = _4038;\n            }\n            if (_4044)\n            {\n                float4 _4069 = fa_screen_tex.read(uint2(clamp(int2(float2(_4006, _4010) * _569.fa_ct_a.zw), int2(0), int2(_569.fa_ct_a.zw) - int2(1))), 0);\n                bool _4072 = _4069.w > 0.5;\n                bool _4088;\n                if (_4072)\n                {\n                    _4088 = abs(_3968 - _4069.x) <= (((0.00200000009499490261077880859375 * _3968) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4088 = _4072;\n                }\n                if (_4088)\n                {\n                    rt_hit = true;\n                    rt_vis = _4069.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4095 = !rt_hit;\n    bool _4102;\n    if (!_4095)\n    {\n        _4102 = _569.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4102 = _4095;\n    }\n    if (_4102)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4111 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _569, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2256, fa_shadow_tex);\n        sun = _4111;\n    }\n    if (rt_hit)\n    {\n        float _4118;\n        if (_569.fa_ct_b.z > 0.5)\n        {\n            _4118 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _4118 = rt_vis;\n        }\n        return _4118;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2256, texture2d<float> fa_screen_tex)\n{\n    bool _6193 = _569.fa_ct_a.x < 0.5;\n    bool _6200;\n    if (!_6193)\n    {\n        _6200 = _2256.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6200 = _6193;\n    }\n    if (_6200)\n    {\n        return 1.0;\n    }\n    int param = (int(_2256.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6213 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6214 = _6213.y;\n    float len = _6214;\n    if (_6214 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6224 = _569.fa_stereo_px.x > 0.0;\n    bool _6232;\n    if (_6224)\n    {\n        _6232 = gl_FragCoord.x >= _569.fa_stereo_px.x;\n    }\n    else\n    {\n        _6232 = _6224;\n    }\n    float4 _6233;\n    if (_6232)\n    {\n        _6233 = _569.fa_camera_pos_r;\n    }\n    else\n    {\n        _6233 = _569.fa_camera_pos;\n    }\n    float _6244 = length(world - _6233.xyz);\n    float _6253 = 1.0 - smoothstep(0.5 * _569.fa_ct_b.x, _569.fa_ct_b.x, _6244);\n    if (_6253 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6259 = len;\n    float _6262 = fast::min(_6259, 0.89999997615814208984375 * dist);\n    len = _6262;\n    float _6267 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6244);\n    float _6272 = _6267 + (0.5 * _6262);\n    float3 _6278 = world + (gn * _6267);\n    float _6280 = fa_shadow_noise(_569, gl_FragCoord);\n    float occ = 0.0;\n    float _6341;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6295 = (float(k) + _6280) * 0.083333335816860198974609375;\n        float3 _6303 = _6278 + (l * (_6295 * len));\n        float4 _6309 = float4(_6303, 1.0);\n        float _6314 = dot(_569.fa_ct_vpw, _6309);\n        if (_6314 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6332 = float2(dot(_569.fa_ct_vpx, _6309), dot(_569.fa_ct_vpy, _6309)) / float2(_6314);\n        float _6336 = _6332.x * 0.5;\n        float _6337 = _6336 + 0.5;\n        if (_569.fa_ct_a.y > 0.5)\n        {\n            _6341 = (_6332.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6341 = 0.5 - (_6332.y * 0.5);\n        }\n        bool _6357 = _6337 < 0.0;\n        bool _6364;\n        if (!_6357)\n        {\n            _6364 = _6337 >= 1.0;\n        }\n        else\n        {\n            _6364 = _6357;\n        }\n        bool _6371;\n        if (!_6364)\n        {\n            _6371 = _6341 < 0.0;\n        }\n        else\n        {\n            _6371 = _6364;\n        }\n        bool _6378;\n        if (!_6371)\n        {\n            _6378 = _6341 >= 1.0;\n        }\n        else\n        {\n            _6378 = _6371;\n        }\n        if (_6378)\n        {\n            break;\n        }\n        float4 _6402 = fa_screen_tex.read(uint2(clamp(int2(float2(_6337, _6341) * _569.fa_ct_a.zw), int2(0), int2(_569.fa_ct_a.zw) - int2(1))), 0);\n        if (_6402.w < 0.5)\n        {\n            continue;\n        }\n        float _6420 = (dot(_569.fa_ct_fwd.xyz, _6303) + _569.fa_ct_fwd.w) - _6402.x;\n        if ((_6420 > _6267) && (_6420 < _6272))\n        {\n            occ = fast::max(occ, (1.0 - (_6295 * _6295)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6337, 0.5 - _6336), fast::min(_6341, 1.0 - _6341))));\n        }\n    }\n    return 1.0 - (occ * _6253);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _569, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2256, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6550 = fa_baked_keep(param, _569, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6550 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _569, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6576 = fa_light_sample_n(param_2, param_3, param_4, _569, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _9605 = _6576.color;\n    float _9606 = _6576.attenuation;\n    float _9607 = _6576.shadow;\n    bool _6579 = _6576.type == 0;\n    if (_6579 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6576.direction;\n        float _6590 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _569, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2256, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _9607 = _6590;\n        _9605 *= _6590;\n    }\n    else\n    {\n        bool _6601 = _6576.type != 0;\n        bool _6607;\n        if (_6601)\n        {\n            _6607 = _9606 > 0.0;\n        }\n        else\n        {\n            _6607 = _6601;\n        }\n        if (_6607)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _569);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6576.direction;\n            float _6626 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_rt_slope, _569, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2256, fa_shadow_tex, fa_screen_tex);\n            _9607 = _6626;\n            _9605 *= _6626;\n        }\n    }\n    bool _6636 = _569.fa_ct_a.x > 0.5;\n    bool _6642;\n    if (_6636)\n    {\n        _6642 = _9606 > 0.0;\n    }\n    else\n    {\n        _6642 = _6636;\n    }\n    if (_6642)\n    {\n        float _6649;\n        if (_6579)\n        {\n            _6649 = 1000000000.0;\n        }\n        else\n        {\n            _6649 = _6576._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6576.direction;\n        float param_18 = _6649;\n        float _6667 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _569, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2256, fa_screen_tex);\n        _9607 *= _6667;\n        _9605 *= _6667;\n    }\n    float _6680 = _9606;\n    float _6681 = _6680 * _6550;\n    _9606 = _6681;\n    float3 _6685 = _9605;\n    float3 _6686 = _6685 * _6550;\n    _9605 = _6686;\n    return LightSample{ _6576.direction, _6686, _6681, _9607, _6576._distance, _6576.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l)\n{\n    return float3(0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2256)\n{\n    if (_2256.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if (_2256.fa_shadow_lcfg.y > 0.5)\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _3820 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _3823;\n            if (_3820 == 0)\n            {\n                _3823 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _3831;\n                if (_3820 == 1)\n                {\n                    _3831 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _3839;\n                    if (_3820 == 2)\n                    {\n                        _3839 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _3847;\n                        if (_3820 == 3)\n                        {\n                            _3847 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _3847 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_3820 == 4));\n                        }\n                        _3839 = _3847;\n                    }\n                    _3831 = _3839;\n                }\n                _3823 = _3831;\n            }\n            paint = mix(_3823, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _3879 = int(_2256.fa_shadow_cfg.x + 0.5);\n    float _3889 = dot(world - _2256.fa_shadow_eye.xyz, _2256.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3892 = _3879 > 0;\n    bool _3901;\n    if (_3892)\n    {\n        int param = _3879 - 1;\n        _3901 = _3889 <= fa_shadow_split_at(param, _2256);\n    }\n    else\n    {\n        _3901 = _3892;\n    }\n    if (_3901)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3905 = _3879 > 1;\n        bool _3912;\n        if (_3905)\n        {\n            _3912 = _3889 > _2256.fa_shadow_split.x;\n        }\n        else\n        {\n            _3912 = _3905;\n        }\n        if (_3912)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3916 = _3879 > 2;\n        bool _3923;\n        if (_3916)\n        {\n            _3923 = _3889 > _2256.fa_shadow_split.y;\n        }\n        else\n        {\n            _3923 = _3916;\n        }\n        if (_3923)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3927 = _3879 > 3;\n        bool _3934;\n        if (_3927)\n        {\n            _3934 = _3889 > _2256.fa_shadow_split.z;\n        }\n        else\n        {\n            _3934 = _3927;\n        }\n        if (_3934)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _6768 = int2(frag) & int2(3);\n    int _6771 = _6768.x;\n    int _6774 = _6768.y;\n    int _6775 = _6774 & 1;\n    int _6788 = _6774 >> 1;\n    return (float((4 * ((2 * ((_6771 & 1) ^ _6775)) + _6775)) + ((2 * ((_6771 >> 1) ^ _6788)) + _6788)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _569, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _6811 = _569.fa_retro.z > 0.5;\n    if (_6811)\n    {\n        float3 param = c;\n        float3 _6816 = fa_linear_to_srgb(param);\n        c = _6816;\n    }\n    float _6821 = exp2(_569.fa_retro.x) - 1.0;\n    float _6826;\n    if (_569.fa_retro.y > 0.5)\n    {\n        float _6836;\n        if (gl_FragCoord.x >= _569.fa_stereo_px.x)\n        {\n            _6836 = _569.fa_stereo_px.x;\n        }\n        else\n        {\n            _6836 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6836, 0.0);\n        _6826 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6826 = 0.5;\n    }\n    c = floor((c * _6821) + float3(_6826)) / float3(_6821);\n    if (_6811)\n    {\n        float3 param_2 = c;\n        float3 _6866 = fa_srgb_to_linear(param_2);\n        c = _6866;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _569 [[buffer(1)]], constant fa_shadows& _2256 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _9166 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _9166 = -_9166;\n    }\n    float2 param = in.fa_uv;\n    float2 _8687 = fa_retro_uv(param, _569, gl_FragCoord);\n    bool _8694 = _569.fa_stereo_px.x > 0.0;\n    bool _8702;\n    if (_8694)\n    {\n        _8702 = gl_FragCoord.x >= _569.fa_stereo_px.x;\n    }\n    else\n    {\n        _8702 = _8694;\n    }\n    float4 _8703;\n    if (_8702)\n    {\n        _8703 = _569.fa_camera_pos_r;\n    }\n    else\n    {\n        _8703 = _569.fa_camera_pos;\n    }\n    float3 _8715 = fast::normalize(_8703.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _569, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _9166, in.fa_world_tangent, _8687, in.fa_vertex_color, _8715, short(gl_FrontFacing) };\n    Surface _8723 = fa_standard_surface(param_2, _569, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _9205 = _8723.albedo;\n    float _9206 = _8723.alpha;\n    float3 _9207 = _8723.normal;\n    float _9208 = _8723.metallic;\n    float _9209 = _8723.roughness;\n    float _9210 = _8723.occlusion;\n    float3 _9211 = _8723.emission;\n    float _9212 = _8723.clearcoat;\n    float _9213 = _8723.clearcoat_roughness;\n    float3 _9214 = _8723.sheen_color;\n    float _9215 = _8723.sheen_roughness;\n    float _9216 = _8723.anisotropy;\n    float _9217 = _8723.anisotropy_rotation;\n    float _9218 = _8723.specular;\n    float _9219 = _8723.ior;\n    float3 _9220 = _8723.specular_color;\n    float _9221 = _8723.transmission;\n    float _9222 = _8723.thickness;\n    float3 _9223 = _8723.attenuation_color;\n    float _9224 = _8723.attenuation_distance;\n    float _9225 = _8723.hair;\n    float _9226 = _8723.hair_shift;\n    float _9227 = _8723.hair_secondary_shift;\n    float3 _9228 = _8723.hair_secondary_color;\n    float _9229 = _8723.hair_wrap;\n    float2 _9230 = _8723.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _9166, in.fa_world_tangent, _8687, in.fa_vertex_color, _8715, short(gl_FrontFacing) };\n    Surface param_4 = _8723;\n    surface(param_3, param_4);\n    _9205 = param_4.albedo;\n    _9206 = param_4.alpha;\n    _9207 = param_4.normal;\n    _9208 = param_4.metallic;\n    _9209 = param_4.roughness;\n    _9210 = param_4.occlusion;\n    _9211 = param_4.emission;\n    _9212 = param_4.clearcoat;\n    _9213 = param_4.clearcoat_roughness;\n    _9214 = param_4.sheen_color;\n    _9215 = param_4.sheen_roughness;\n    _9216 = param_4.anisotropy;\n    _9217 = param_4.anisotropy_rotation;\n    _9218 = param_4.specular;\n    _9219 = param_4.ior;\n    _9220 = param_4.specular_color;\n    _9221 = param_4.transmission;\n    _9222 = param_4.thickness;\n    _9223 = param_4.attenuation_color;\n    _9224 = param_4.attenuation_distance;\n    _9225 = param_4.hair;\n    _9226 = param_4.hair_shift;\n    _9227 = param_4.hair_secondary_shift;\n    _9228 = param_4.hair_secondary_color;\n    _9229 = param_4.hair_wrap;\n    _9230 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _9166;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _569, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _9205 = param_7;\n    _9207 = param_8;\n    if (_569.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _9205, _9206, _9207, _9208, _9209, _9210, _9211, _9212, _9213, _9214, _9215, _9216, _9217, _9218, _9219, _9220, _9221, _9222, _9223, _9224, _9225, _9226, _9227, _9228, _9229, _9230 };\n        float3 param_10 = _9166;\n        fa_apply_weather(param_9, param_10, fa_footprint, _569, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _9205 = param_9.albedo;\n        _9206 = param_9.alpha;\n        _9207 = param_9.normal;\n        _9208 = param_9.metallic;\n        _9209 = param_9.roughness;\n        _9210 = param_9.occlusion;\n        _9211 = param_9.emission;\n        _9212 = param_9.clearcoat;\n        _9213 = param_9.clearcoat_roughness;\n        _9214 = param_9.sheen_color;\n        _9215 = param_9.sheen_roughness;\n        _9216 = param_9.anisotropy;\n        _9217 = param_9.anisotropy_rotation;\n        _9218 = param_9.specular;\n        _9219 = param_9.ior;\n        _9220 = param_9.specular_color;\n        _9221 = param_9.transmission;\n        _9222 = param_9.thickness;\n        _9223 = param_9.attenuation_color;\n        _9224 = param_9.attenuation_distance;\n        _9225 = param_9.hair;\n        _9226 = param_9.hair_shift;\n        _9227 = param_9.hair_secondary_shift;\n        _9228 = param_9.hair_secondary_color;\n        _9229 = param_9.hair_wrap;\n        _9230 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_569.fa_emissive.w > 0.5)\n    {\n        result = _9205;\n    }\n    else\n    {\n        float3 _8774 = _9207;\n        float3 _8775 = fast::normalize(_8774);\n        _9207 = _8775;\n        float3 param_11 = _8775;\n        SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _9166, in.fa_world_tangent, _8687, in.fa_vertex_color, _8715, short(gl_FrontFacing) };\n        Surface param_13 = Surface{ _9205, _9206, _9207, _9208, _9209, _9210, _9211, _9212, _9213, _9214, _9215, _9216, _9217, _9218, _9219, _9220, _9221, _9222, _9223, _9224, _9225, _9226, _9227, _9228, _9229, _9230 };\n        float3 param_14 = fa_indirect_diffuse(param_11, _569, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap);\n        float3 lit = ambient(param_12, param_13, param_14, _569, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        int _8794 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _8794; ln++)\n        {\n            int param_15 = ln;\n            int _8807 = fa_cl_light(param_15, _569, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_16 = _8807;\n            if (fa_baked_keep(param_16, _569, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_17 = _8807;\n            float3 param_18 = in.fa_world_pos;\n            float3 param_19 = _9166;\n            LightSample _8823 = fa_light_shadowed(param_17, param_18, param_19, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _569, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2256, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            SurfaceInput param_20 = SurfaceInput{ in.fa_world_pos, _9166, in.fa_world_tangent, _8687, in.fa_vertex_color, _8715, short(gl_FrontFacing) };\n            Surface param_21 = Surface{ _9205, _9206, _9207, _9208, _9209, _9210, _9211, _9212, _9213, _9214, _9215, _9216, _9217, _9218, _9219, _9220, _9221, _9222, _9223, _9224, _9225, _9226, _9227, _9228, _9229, _9230 };\n            LightSample param_22 = _8823;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    float3 _8838 = result;\n    float3 _8839 = _8838 + _9211;\n    result = _8839;\n    float3 param_23 = _8839;\n    float3 param_24 = in.fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24, fa_vsm_level, fa_vsm_fresh, _2256);\n    bool _8848 = _569.fa_fog.w > 0.0;\n    bool _8855;\n    if (!_8848)\n    {\n        _8855 = _569.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _8855 = _8848;\n    }\n    if (_8855)\n    {\n        bool _8871;\n        if (_8694)\n        {\n            _8871 = gl_FragCoord.x >= _569.fa_stereo_px.x;\n        }\n        else\n        {\n            _8871 = _8694;\n        }\n        float4 _8872;\n        if (_8871)\n        {\n            _8872 = _569.fa_camera_pos_r;\n        }\n        else\n        {\n            _8872 = _569.fa_camera_pos;\n        }\n        float3 _8882 = in.fa_world_pos - _8872.xyz;\n        float _8888 = dot(_8882, _569.fa_fog_c.xyz);\n        bool _8892 = _569.fa_fog_c.w > 0.5;\n        float _8893;\n        if (_8892)\n        {\n            _8893 = _8888;\n        }\n        else\n        {\n            _8893 = length(_8882);\n        }\n        float _8905 = _8893 - _569.fa_fog_b.x;\n        if (_8905 > 0.0)\n        {\n            float _8914 = _569.fa_fog.w * _8905;\n            float tau = _8914 * _8914;\n            if (_569.fa_fog_b.y > 0.0)\n            {\n                float _8930;\n                if (_8892)\n                {\n                    _8930 = in.fa_world_pos.y - (_569.fa_fog_c.y * _8888);\n                }\n                else\n                {\n                    bool _8950;\n                    if (_8694)\n                    {\n                        _8950 = gl_FragCoord.x >= _569.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _8950 = _8694;\n                    }\n                    float4 _8951;\n                    if (_8950)\n                    {\n                        _8951 = _569.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _8951 = _569.fa_camera_pos;\n                    }\n                    _8930 = _8951.y;\n                }\n                float _8970 = mix(_8930, in.fa_world_pos.y, fast::clamp(_569.fa_fog_b.x / _8893, 0.0, 1.0));\n                float _8974 = in.fa_world_pos.y - _8970;\n                float _8979 = _8970 - _569.fa_fog_b.z;\n                float _8984 = in.fa_world_pos.y - _569.fa_fog_b.z;\n                bool _8987 = _8979 <= 0.0;\n                bool _8988 = !_8987;\n                bool _8994;\n                if (_8988)\n                {\n                    _8994 = _569.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8994 = _8987;\n                }\n                float _8995;\n                if (_8994)\n                {\n                    _8995 = _569.fa_fog_b.y;\n                }\n                else\n                {\n                    _8995 = _569.fa_fog_b.y * exp(-fast::min(_569.fa_fog_b.w * _8979, 80.0));\n                }\n                bool _9022;\n                if (_8988)\n                {\n                    _9022 = _569.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9022 = _8987;\n                }\n                float _9023;\n                if (_9022)\n                {\n                    _9023 = _569.fa_fog_b.y * _8979;\n                }\n                else\n                {\n                    _9023 = (_569.fa_fog_b.y * (1.0 - exp(-fast::min(_569.fa_fog_b.w * _8979, 80.0)))) / _569.fa_fog_b.w;\n                }\n                bool _9048 = _8984 <= 0.0;\n                bool _9055;\n                if (!_9048)\n                {\n                    _9055 = _569.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9055 = _9048;\n                }\n                float _9056;\n                if (_9055)\n                {\n                    _9056 = _569.fa_fog_b.y * _8984;\n                }\n                else\n                {\n                    _9056 = (_569.fa_fog_b.y * (1.0 - exp(-fast::min(_569.fa_fog_b.w * _8984, 80.0)))) / _569.fa_fog_b.w;\n                }\n                float _9083;\n                if (abs(_8974) < 0.001000000047497451305389404296875)\n                {\n                    _9083 = _8995;\n                }\n                else\n                {\n                    _9083 = (_9056 - _9023) / _8974;\n                }\n                tau += (_8905 * fast::max(_9083, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_569.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_8893 - _569.fa_retro_b.x) / fast::max(_569.fa_retro_b.y - _569.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _569.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_569.fa_retro.x > 0.0)\n    {\n        float3 param_25 = result;\n        float3 _9153 = fa_retro_depth(param_25, _569, gl_FragCoord);\n        result = _9153;\n    }\n    out.fa_frag_color = float4(result, _9206);\n    return out;\n}\n\n",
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
            "inst_name": "_57",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_569",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2256",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _364)\n{\n    int _367 = int(_364.fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    int _377 = fa_morph_header(fa_anim_header, _364);\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _396)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + int(gl_VertexIndex)) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(fast::max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _93.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _130 = _93.fa_retro.x > 0.0;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / float2(_154)) * _150) + float2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _178;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float3 _790 = _602.world_pos;\n    fa_world_pos = _790;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = fa_view_proj_eye(_93, gl_InstanceIndex) * float4(_790, 1.0);\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6, _93);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _93);\n    float inside = 1.0;\n    if (_93.fa_stereo.x > 0.5)\n    {\n        float _649 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _803 = clip;\n        inside = _803.w + (_649 * _803.x);\n        _803.x = (0.5 * _803.x) + ((0.5 * _649) * _803.w);\n        clip = _803;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _364 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _93, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_89",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_335",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_569",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2256",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _376)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_376.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _389 = int(_376.fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = as_type<float>(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            float4 _522 = float4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex)\n{\n    bool _91 = _84.fa_stereo.x > 0.5;\n    bool _101;\n    if (_91)\n    {\n        _101 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84.fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84.fa_view_proj;\n    }\n    return _103;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _84)\n{\n    bool _120 = _84.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84.fa_retro.x * _84.fa_retro.y, _84.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _84)\n{\n    float2 _168;\n    if (_84.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _84, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _84);\n    float3 _779 = _596.world_pos;\n    fa_world_pos = _779;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = fa_view_proj_eye(_84, gl_InstanceIndex) * float4(_779, 1.0);\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6, _84);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _84);\n    float inside = 1.0;\n    if (_84.fa_stereo.x > 0.5)\n    {\n        float _643 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _796 = clip;\n        inside = _796.w + (_643 * _796.x);\n        _796.x = (0.5 * _796.x) + ((0.5 * _643) * _796.w);\n        clip = _796;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _84 [[buffer(0)]], constant fa_skin& _376 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _376);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _737;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _84, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_79",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_346",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_569",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2256",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _401)\n{\n    int _626 = int(_401.fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _636 = fa_morph_header(fa_anim_header, _401);\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _655)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + int(gl_VertexIndex)) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(fast::max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_401.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _414 = int(_401.fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = as_type<float>(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0))\n        {\n            float4 _547 = float4(total);\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex)\n{\n    bool _116 = _109.fa_stereo.x > 0.5;\n    bool _126;\n    if (_116)\n    {\n        _126 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109.fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109.fa_view_proj;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _109)\n{\n    bool _145 = _109.fa_retro.x > 0.0;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109.fa_retro.x * _109.fa_retro.y, _109.fa_retro.x) * 0.5;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / float2(_169)) * _165) + float2(0.5)) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _109)\n{\n    float2 _193;\n    if (_109.fa_retro.z > 0.5)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _109);\n    float3 _1059 = _861.world_pos;\n    fa_world_pos = _1059;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = fa_view_proj_eye(_109, gl_InstanceIndex) * float4(_1059, 1.0);\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6, _109);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _109);\n    float inside = 1.0;\n    if (_109.fa_stereo.x > 0.5)\n    {\n        float _908 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1084 = clip;\n        inside = _1084.w + (_908 * _1084.x);\n        _1084.x = (0.5 * _1084.x) + ((0.5 * _908) * _1084.w);\n        clip = _1084;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _109 [[buffer(0)]], constant fa_skin& _401 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _401);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1022;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _109, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_105",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_372",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_569",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2256",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _639 = _391.world_pos;\n    float4 _401 = float4(_639, 1.0);\n    fa_world_pos = _639;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_639 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _199, thread float4& gl_FragCoord)\n{\n    float2 _205;\n    if (_199.fa_retro_b.z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _199, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param = _199.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _1020 = base_t;\n    _1020.x = _258.x;\n    _1020.y = _258.y;\n    _1020.z = _258.z;\n    base_t = _1020;\n    float4 _274 = (_1020 * _199.fa_base_color) * i.vertex_color;\n    float3 _963 = i.world_normal;\n    float2 _986 = float2(0.0);\n    if (_199.fa_maps.z > 0.5)\n    {\n        float param_4 = _199.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0) - float3(1.0);\n        bool _321 = _199.fa_layers_f.w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _986 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199.fa_maps.x;\n            float3 _1028 = _337;\n            _1028.x = _339.x;\n            _1028.y = _339.y;\n            m = _1028;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1028;\n            _963 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_10 = _199.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _1031 = mrt;\n    _1031.x = _370.x;\n    _1031.y = _370.y;\n    _1031.z = _370.z;\n    mrt = _1031;\n    float4 _402 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_14 = _199.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _968 = _199.fa_layers_a.x;\n    float _969 = _199.fa_layers_a.y;\n    float _972 = _199.fa_layers_a.z;\n    float _971 = _199.fa_layers_b.w;\n    float _974 = _199.fa_layers_c.x;\n    if (_199.fa_layers_c.z > 0.5)\n    {\n        if (mod(_199.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _968 *= _414.y;\n            _969 *= _414.z;\n            _971 *= _402.w;\n        }\n        if (_199.fa_layers_c.z > 1.5)\n        {\n            _972 *= mrt.x;\n            _974 *= mrt.w;\n        }\n    }\n    return Surface{ _274.xyz, _274.w, _963, fast::clamp(_199.fa_pbr.x * _370.z, 0.0, 1.0), fast::clamp(_199.fa_pbr.y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_199.fa_maps.y * (_414.x - 1.0)), _199.fa_emissive.xyz + (_199.fa_model_emissive.xyz * _446), _968, _969, _199.fa_layers_b.xyz, _971, _972, _199.fa_layers_a.w, _974, _199.fa_layers_c.y, _199.fa_layers_d.xyz, _199.fa_tr_a.x, _199.fa_tr_a.y, _199.fa_tr_b.xyz, _199.fa_tr_a.z, _199.fa_layers_e.x, _199.fa_layers_e.y, _199.fa_layers_e.z, _199.fa_layers_f.xyz, _199.fa_layers_e.w, _986 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _199 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _834 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _834 = -_834;\n    }\n    float2 param = in.fa_uv;\n    float2 _616 = fa_retro_uv(param, _199, gl_FragCoord);\n    bool _624 = _199.fa_stereo_px.x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199.fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199.fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199.fa_camera_pos;\n    }\n    float3 _646 = fast::normalize(_633.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _834, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _834, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _199, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _661 = fast::normalize(param_3.normal);\n    float3 _676 = fast::normalize(float3(dot(in.fa_pre_r0, _661), dot(in.fa_pre_r1, _661), dot(in.fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / float2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _731 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_75",
            "msl_buffer_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_343",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int _392 = int(_389.fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _402 = fa_morph_header(fa_anim_header, _389);\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _421)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + int(gl_VertexIndex)) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(fast::max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _115)\n{\n    return _115.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _115)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex)\n{\n    bool _123 = _115.fa_stereo.x > 0.5;\n    bool _133;\n    if (_123)\n    {\n        _133 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115.fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115.fa_view_proj;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _115)\n{\n    bool _151 = _115.fa_retro.x > 0.0;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115.fa_retro.x * _115.fa_retro.y, _115.fa_retro.x) * 0.5;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / float2(_175)) * _171) + float2(0.5)) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _115)\n{\n    float2 _199;\n    if (_115.fa_retro.z > 0.5)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _631)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + int(gl_VertexIndex)) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _679.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _715 = int(_389.fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _389);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, constant fa_vel_params& _824, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now(_115);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _115);\n    float3 _1113 = _843.world_pos;\n    float4 _853 = float4(_1113, 1.0);\n    fa_world_pos = _1113;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = fa_view_proj_eye(_115, gl_InstanceIndex) * _853;\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6, _115);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _115);\n    fa_pre_depth = -(_115.fa_light_vp * _853).z;\n    fa_pre_r0 = float3(_115.fa_light_vp[0].x, _115.fa_light_vp[1].x, _115.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115.fa_light_vp[0].y, _115.fa_light_vp[1].y, _115.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115.fa_light_vp[0].z, _115.fa_light_vp[1].z, _115.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0);\n        fa_vel_cur = float3((_824.fa_vel_vp * _853).xyw);\n        fa_vel_prev = float3((_824.fa_vel_prev_vp * float4((_1113 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _940).xyz) - (model * _940).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _115 [[buffer(0)]], constant fa_vel_params& _824 [[buffer(2)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _115, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, _824, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_112",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_361",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_797",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _403)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _415 = int(_403.fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = as_type<float>(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0))\n        {\n            float4 _548 = float4(total);\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _108)\n{\n    return _108.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _108)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex)\n{\n    bool _115 = _108.fa_stereo.x > 0.5;\n    bool _125;\n    if (_115)\n    {\n        _125 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108.fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108.fa_view_proj;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _108)\n{\n    bool _143 = _108.fa_retro.x > 0.0;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108.fa_retro.x * _108.fa_retro.y, _108.fa_retro.x) * 0.5;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / float2(_167)) * _163) + float2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _108)\n{\n    float2 _191;\n    if (_108.fa_retro.z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_403.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _633 = int(_403.fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = as_type<float>(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0))\n        {\n            float4 _765 = float4(total);\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _403, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _108, thread uint& gl_InstanceIndex, sampler fa_pal_smp, constant fa_skin& _403, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _883, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now(_108);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _108);\n    float3 _1176 = _902.world_pos;\n    float4 _912 = float4(_1176, 1.0);\n    fa_world_pos = _1176;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = fa_view_proj_eye(_108, gl_InstanceIndex) * _912;\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6, _108);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _108);\n    fa_pre_depth = -(_108.fa_light_vp * _912).z;\n    fa_pre_r0 = float3(_108.fa_light_vp[0].x, _108.fa_light_vp[1].x, _108.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108.fa_light_vp[0].y, _108.fa_light_vp[1].y, _108.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108.fa_light_vp[0].z, _108.fa_light_vp[1].z, _108.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0);\n        fa_vel_cur = float3((_883.fa_vel_vp * _912).xyw);\n        fa_vel_prev = float3((_883.fa_vel_prev_vp * float4((_1176 + (fa_prev_model(fa_pal_smp, _403, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1000).xyz) - (model * _1000).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _108 [[buffer(0)]], constant fa_vel_params& _883 [[buffer(2)]], constant fa_skin& _403 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _403);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1131;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _108, gl_InstanceIndex, fa_pal_smp, _403, fa_prev_pal_tex, _883, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_105",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_375",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_855",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _434)\n{\n    int _875 = int(_434.fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _885 = fa_morph_header(fa_anim_header, _434);\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _904)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + int(gl_VertexIndex)) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(fast::max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _446 = int(_434.fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = as_type<float>(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0))\n        {\n            float4 _579 = float4(total);\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _139)\n{\n    return _139.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _139)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex)\n{\n    bool _146 = _139.fa_stereo.x > 0.5;\n    bool _156;\n    if (_146)\n    {\n        _156 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139.fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139.fa_view_proj;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _139)\n{\n    bool _174 = _139.fa_retro.x > 0.0;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139.fa_retro.x * _139.fa_retro.y, _139.fa_retro.x) * 0.5;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / float2(_198)) * _194) + float2(0.5)) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _139)\n{\n    float2 _222;\n    if (_139.fa_retro.z > 0.5)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _664 = int(_434.fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = as_type<float>(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0))\n        {\n            float4 _796 = float4(total);\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1114)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + int(gl_VertexIndex)) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1162.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1198 = int(_434.fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _434);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _434, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1489) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1302, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now(_139);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _139);\n    float3 _1612 = _1321.world_pos;\n    float4 _1331 = float4(_1612, 1.0);\n    fa_world_pos = _1612;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = fa_view_proj_eye(_139, gl_InstanceIndex) * _1331;\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6, _139);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _139);\n    fa_pre_depth = -(_139.fa_light_vp * _1331).z;\n    fa_pre_r0 = float3(_139.fa_light_vp[0].x, _139.fa_light_vp[1].x, _139.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139.fa_light_vp[0].y, _139.fa_light_vp[1].y, _139.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139.fa_light_vp[0].z, _139.fa_light_vp[1].z, _139.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0);\n        fa_vel_cur = float3((_1302.fa_vel_vp * _1331).xyw);\n        fa_vel_prev = float3((_1302.fa_vel_prev_vp * float4((_1612 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1418).xyz) - (model * _1418).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _139 [[buffer(0)]], constant fa_vel_params& _1302 [[buffer(2)]], constant fa_skin& _434 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _434);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1571;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _139, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1302, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_136",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_406",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1275",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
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
    }
  }
}
