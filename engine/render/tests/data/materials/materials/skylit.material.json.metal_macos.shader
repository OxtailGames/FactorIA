{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "fb9743b6ea0b009fb4899e39d23f6f28553cea09c2e56a1b58f4f204a8209aee",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_479, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5 * _484.x) + ((0.5 * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _4944 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _564, thread float4& gl_FragCoord)\n{\n    float2 _6191;\n    if (_564.fa_retro_b.z > 0.5)\n    {\n        _6191 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6191 = uv;\n    }\n    return _6191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1512 = _564.fa_cl_info.x < 0.0;\n    bool _1519;\n    if (!_1512)\n    {\n        _1519 = _564.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1519 = _1512;\n    }\n    bool _1527;\n    if (!_1519)\n    {\n        _1527 = _564.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1527 = _1519;\n    }\n    bool _1534;\n    if (!_1527)\n    {\n        _1534 = _564.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1534 = _1527;\n    }\n    bool _1541;\n    if (!_1534)\n    {\n        _1541 = _564.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1541 = _1534;\n    }\n    if (_1541)\n    {\n        return float4(0.0);\n    }\n    float4 _1551 = float4(world_pos, 1.0);\n    float _1557 = dot(_564.fa_cl_vpw, _1551);\n    if (!(_1557 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1579 = float2(dot(_564.fa_cl_vpx, _1551), dot(_564.fa_cl_vpy, _1551)) / float2(_1557);\n    int _1583 = int(_564.fa_cl_grid.x);\n    int _1587 = int(_564.fa_cl_grid.y);\n    int param = (int(_564.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_564.fa_cl_fwd.xyz, world_pos) + _564.fa_cl_fwd.w, _564.fa_cl_grid.w) / _564.fa_cl_grid.w) * _564.fa_cl_grid.z)), 0, int(_564.fa_cl_info.y) - 1) * _1587) + clamp(int(floor(((_1579.y * 0.5) + 0.5) * _564.fa_cl_grid.y)), 0, _1587 - 1)) * _1583)) + clamp(int(floor(((_1579.x * 0.5) + 0.5) * _564.fa_cl_grid.x)), 0, _1583 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1663 = fa_cluster_texel(param, _564, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1663.x), int(_1663.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _5927 = dot(_564.fa_ct_fwd.xyz, world_pos) + _564.fa_ct_fwd.w;\n    float _5930 = fwidth(_5927);\n    bool _5933 = _564.fa_ct_b.y > 0.5;\n    bool _5940;\n    if (!_5933)\n    {\n        _5940 = _564.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _5940 = _5933;\n    }\n    if (_5940)\n    {\n        fa_rt_slope = fast::min(1.5 * _5930, 0.100000001490116119384765625 * _5927);\n    }\n    fa_cl_ndir = int(_564.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5956 = fa_cluster_lookup(param, _564, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _5956.x;\n    fa_cl_local = _5956.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _6175 = fa_linear_to_srgb(param);\n        c = _6175;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _6183 = fa_srgb_to_linear(param_1);\n            c = _6183;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _448;\n    if (bool(i.front_facing))\n    {\n        _448 = i.world_normal;\n    }\n    else\n    {\n        _448 = -i.world_normal;\n    }\n    float3 _472 = fast::normalize(i.world_tangent.xyz - (_448 * dot(_448, i.world_tangent.xyz)));\n    float3 _499 = fast::normalize(((_472 * m.x) + ((cross(_448, _472) * i.world_tangent.w) * m.y)) + (_448 * m.z));\n    float3 _502;\n    if (bool(i.front_facing))\n    {\n        _502 = _499;\n    }\n    else\n    {\n        _502 = -_499;\n    }\n    return _502;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _564, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_564.fa_env_horizon.w));\n    float param = _564.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6337 = fa_tex_fix(param_2, param_3);\n    float4 _9309 = base_t;\n    _9309.x = _6337.x;\n    _9309.y = _6337.y;\n    _9309.z = _6337.z;\n    base_t = _9309;\n    float4 _6351 = (_9309 * _564.fa_base_color) * i.vertex_color;\n    float3 _9066 = i.world_normal;\n    float2 _9089 = float2(0.0);\n    if (_564.fa_maps.z > 0.5)\n    {\n        float param_4 = _564.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_564.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6387 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6387 * 2.0) - float3(1.0);\n        bool _6394 = _564.fa_layers_f.w > 0.5;\n        bool _6401;\n        if (_6394)\n        {\n            _6401 = _564.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _6401 = _6394;\n        }\n        if (_6401)\n        {\n            _9089 = m.xy;\n        }\n        else\n        {\n            float3 _6410 = m;\n            float2 _6412 = _6410.xy * _564.fa_maps.x;\n            float3 _9317 = _6410;\n            _9317.x = _6412.x;\n            _9317.y = _6412.y;\n            m = _9317;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _9317;\n            _9066 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_564.fa_env_horizon.w));\n    float param_10 = _564.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6442 = fa_tex_fix(param_12, param_13);\n    float4 _9320 = mrt;\n    _9320.x = _6442.x;\n    _9320.y = _6442.y;\n    _9320.z = _6442.z;\n    mrt = _9320;\n    float4 _6472 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_564.fa_env_horizon.w));\n    float param_14 = _564.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _6472.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6483 = fa_tex_fix(param_16, param_17);\n    float param_18 = _564.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_564.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6515 = fa_tex_fix(param_20, param_21);\n    float _9071 = _564.fa_layers_a.x;\n    float _9072 = _564.fa_layers_a.y;\n    float _9075 = _564.fa_layers_a.z;\n    float _9074 = _564.fa_layers_b.w;\n    float _9077 = _564.fa_layers_c.x;\n    if (_564.fa_layers_c.z > 0.5)\n    {\n        if (mod(_564.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _9071 *= _6483.y;\n            _9072 *= _6483.z;\n            _9074 *= _6472.w;\n        }\n        if (_564.fa_layers_c.z > 1.5)\n        {\n            _9075 *= mrt.x;\n            _9077 *= mrt.w;\n        }\n    }\n    return Surface{ _6351.xyz, _6351.w, _9066, fast::clamp(_564.fa_pbr.x * _6442.z, 0.0, 1.0), fast::clamp(_564.fa_pbr.y * _6442.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_564.fa_maps.y * (_6483.x - 1.0)), _564.fa_emissive.xyz + (_564.fa_model_emissive.xyz * _6515), _9071, _9072, _564.fa_layers_b.xyz, _9074, _9075, _564.fa_layers_a.w, _9077, _564.fa_layers_c.y, _564.fa_layers_d.xyz, _564.fa_tr_a.x, _564.fa_tr_a.y, _564.fa_tr_b.xyz, _564.fa_tr_a.z, _564.fa_layers_e.x, _564.fa_layers_e.y, _564.fa_layers_e.z, _564.fa_layers_f.xyz, _564.fa_layers_e.w, _9089 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1743 = rect.zw - rect.xy;\n    float2 _1747 = _1743 * atlas;\n    float2 _1751 = ddx * _1747;\n    float2 _1755 = ddy * _1747;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1743)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1751, _1751), dot(_1755, _1755)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1788 = _564.fa_counts.y < 0.5;\n    bool _1795;\n    if (!_1788)\n    {\n        _1795 = _564.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1795 = _1788;\n    }\n    if (_1795)\n    {\n        return;\n    }\n    float3 _1801 = dfdx(world_pos);\n    float3 _1804 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1808 = fa_cluster_texel(param, _564, fa_light_tex, fa_shadow_smp);\n    int _1812 = int(_1808.w);\n    if (_1812 < 1)\n    {\n        return;\n    }\n    int _1822 = int(_564.fa_counts.y + 0.5);\n    int param_1 = _1822;\n    float4 _1826 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1829 = _1826.yz;\n    int _1833 = int(_1826.w);\n    int param_2 = _1822 + 1;\n    float4 _1838 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1839 = _1838.x;\n    int _1845 = int(_564.fa_counts.w + 0.5) - 1;\n    int _1849 = int(_1808.z);\n    float3 _2114;\n    for (int k = 0; k < _1812; k++)\n    {\n        int _1862 = _1849 + k;\n        int param_3 = _1833 + (_1862 >> 2);\n        int _1879 = (_1822 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1862 & 3]) * 7);\n        int param_4 = _1879 + 6;\n        float4 _1884 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1884.w + 0.5) >> _1845) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1879;\n        float4 _1899 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1879 + 1;\n        float4 _1904 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1879 + 2;\n        float4 _1909 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _1912 = _1899.xyz;\n        float _1917 = dot(_1912, world_pos) + _1899.w;\n        float3 _1919 = _1904.xyz;\n        float _1924 = dot(_1919, world_pos) + _1904.w;\n        float3 _1926 = _1909.xyz;\n        float _1931 = dot(_1926, world_pos) + _1909.w;\n        bool _1936 = abs(_1917) > 0.5;\n        bool _1944;\n        if (!_1936)\n        {\n            _1944 = abs(_1924) > 0.5;\n        }\n        else\n        {\n            _1944 = _1936;\n        }\n        bool _1952;\n        if (!_1944)\n        {\n            _1952 = abs(_1931) > 0.5;\n        }\n        else\n        {\n            _1952 = _1944;\n        }\n        if (_1952)\n        {\n            continue;\n        }\n        float _1967 = fast::clamp(dot(geo_normal, fast::normalize(_1926)) * _1884.z, 0.0, 1.0);\n        if (_1967 <= 0.0)\n        {\n            continue;\n        }\n        float _1987 = (fast::clamp((0.5 - abs(_1931)) * 10.0, 0.0, 1.0) * _1967) * _1884.x;\n        float2 _1995 = float2(_1917 + 0.5, 0.5 - _1924);\n        float2 _2005 = float2(dot(_1912, _1801), dot(_1919, _1801));\n        float2 _2015 = float2(dot(_1912, _1804), dot(_1919, _1804));\n        int param_8 = _1879 + 5;\n        float4 _2020 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1879 + 3;\n        float4 _2025 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1879 + 4;\n        float4 _2030 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2020.xyz;\n        bool _2040 = _2025.z > _2025.x;\n        if (_2040)\n        {\n            float4 param_11 = _2025;\n            float2 param_12 = _1995;\n            float2 param_13 = _1829;\n            float2 param_14 = _2005;\n            float2 param_15 = _2015;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1839 > 0.5) && (_1839 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2066 = fa_dc_to_linear(param_16);\n                float4 _9167 = tx;\n                _9167.x = _2066.x;\n                _9167.y = _2066.y;\n                _9167.z = _2066.z;\n                tx = _9167;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_1987 * tex_a) * _2020.w, 0.0, 1.0)));\n        if (_2030.z > _2030.x)\n        {\n            float4 param_17 = _2030;\n            float2 param_18 = _1995;\n            float2 param_19 = _1829;\n            float2 param_20 = _2005;\n            float2 param_21 = _2015;\n            float4 _2110 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1839 > 1.5)\n            {\n                float3 param_22 = _2110.xyz;\n                float3 _2120 = fa_dc_to_srgb(param_22);\n                _2114 = _2120;\n            }\n            else\n            {\n                _2114 = _2110.xyz;\n            }\n            float3 _2129 = (_2114 * 2.0) - float3(1.0);\n            float2 _2134 = _2129.xy * _1884.y;\n            float3 _2156 = (fast::normalize(_1912) * _2134.x) + (fast::normalize(_1919) * _2134.y);\n            float3 _2159 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2159, fast::normalize((_2159 * fast::max(_2129.z, 0.0500000007450580596923828125)) + (_2156 - (_2159 * dot(_2159, _2156)))), float3(fast::clamp(_1987 * (_2040 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _6846 = ix < org.x;\n    bool _6855;\n    if (!_6846)\n    {\n        _6855 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6855 = _6846;\n    }\n    bool _6863;\n    if (!_6855)\n    {\n        _6863 = iz < org.y;\n    }\n    else\n    {\n        _6863 = _6855;\n    }\n    bool _6872;\n    if (!_6863)\n    {\n        _6872 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6872 = _6863;\n    }\n    if (_6872)\n    {\n        return 0.0;\n    }\n    int _6882 = ((ix & 31) * 32) + (iz & 31);\n    int _6887 = base + (_6882 >> 2);\n    float4 _6898 = fa_light_tex.read(uint2(int2(_6887 & 1023, _6887 >> 10)), 0);\n    int _6901 = _6882 & 3;\n    float _6905;\n    if (_6901 == 0)\n    {\n        _6905 = _6898.x;\n    }\n    else\n    {\n        float _6913;\n        if (_6901 == 1)\n        {\n            _6913 = _6898.y;\n        }\n        else\n        {\n            float _6921;\n            if (_6901 == 2)\n            {\n                _6921 = _6898.z;\n            }\n            else\n            {\n                _6921 = _6898.w;\n            }\n            _6913 = _6921;\n        }\n        _6905 = _6913;\n    }\n    return float(y < (_6905 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_564.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _6951 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _6956 = _6951.xz - float2(0.5);\n    float2 _6959 = floor(_6956);\n    float2 _6963 = _6956 - _6959;\n    int _6967 = int(_6959.x);\n    int _6971 = int(_6959.y);\n    int _6975 = int(_564.fa_weather3.x);\n    int2 _6983 = int2(int(_564.fa_weather3.y), int(_564.fa_weather3.z));\n    int param = _6967;\n    int param_1 = _6971;\n    float _6991 = _6951.y;\n    float param_2 = _6991;\n    int param_3 = _6975;\n    int2 param_4 = _6983;\n    int _6999 = _6967 + 1;\n    int param_5 = _6999;\n    int param_6 = _6971;\n    float param_7 = _6991;\n    int param_8 = _6975;\n    int2 param_9 = _6983;\n    int _7013 = _6971 + 1;\n    int param_10 = _6967;\n    int param_11 = _7013;\n    float param_12 = _6991;\n    int param_13 = _6975;\n    int2 param_14 = _6983;\n    int param_15 = _6999;\n    int param_16 = _7013;\n    float param_17 = _6991;\n    int param_18 = _6975;\n    int2 param_19 = _6983;\n    float _7043 = _6963.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _7043), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _7043), _6963.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _564)\n{\n    return _564.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _6633 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _6643 = _6633 + float3(dot(_6633, _6633.yzx + float3(33.3300018310546875)));\n    return fract((_6643.x + _6643.y) * _6643.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _6657 = floor(p);\n    float2 _6660 = fract(p);\n    float2 _6668 = (_6660 * _6660) * (float2(3.0) - (_6660 * 2.0));\n    float2 _6673 = mod(_6657, float2(period));\n    float2 _6680 = mod(_6657 + float2(1.0), float2(period));\n    float2 param = _6673;\n    float2 param_1 = float2(_6680.x, _6673.y);\n    float _6692 = _6668.x;\n    float2 param_2 = float2(_6673.x, _6680.y);\n    float2 param_3 = _6680;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6692), mix(fa_hash21(param_2), fa_hash21(param_3), _6692), _6668.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _564)\n{\n    float _6735 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6735 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _6743 = xz * 3.0;\n    float2 _6749 = mod(floor(_6743), float2(3840.0));\n    float2 param = _6749 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _6767 = fract(_6743) - float2(0.5);\n    float2 param_1 = _6749 + float2(3.0);\n    float2 param_2 = _6749 + float2(29.0);\n    float2 _6785 = _6767 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _6749 + float2(17.0);\n    float _6797 = fract((_564.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _6800 = length(_6785);\n    float _6805 = _6800 - (_6797 * 0.3499999940395355224609375);\n    return (_6785 / float2(fast::max(_6800, 9.9999997473787516355514526367188e-05))) * ((sin(_6805 * 70.0) * (((1.0 - _6797) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6805)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_6767.x), abs(_6767.y))))) * _6735);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _7059 = fast::clamp(_564.fa_weather.x, 0.0, 1.0);\n    float wet = _7059;\n    float _7063 = fast::clamp(_564.fa_weather.y, 0.0, 1.0);\n    float snow = _7063;\n    float _7067 = fast::clamp(_564.fa_weather.w, 0.0, 1.0);\n    float pud = _7067;\n    if (((_7059 <= 0.0) && (_7063 <= 0.0)) && (_7067 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7085 = 1.0 - fa_shelter(param, _564, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _7087 = wet;\n    float _7088 = _7087 * _7085;\n    wet = _7088;\n    float _7090 = snow;\n    float _7091 = _7090 * _7085;\n    snow = _7091;\n    float _7093 = pud;\n    float _7094 = _7093 * _7085;\n    pud = _7094;\n    if (((_7088 <= 0.0) && (_7091 <= 0.0)) && (_7094 <= 0.0))\n    {\n        return;\n    }\n    float3 _7109 = s.normal;\n    float _7113 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_7109).y);\n    float _7116 = s.metallic;\n    float _7118 = 1.0 - fast::clamp(_7116, 0.0, 1.0);\n    float _7122 = 1.0 - _7113;\n    float _7123 = wet * _7122;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7123) * _7118));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _7123);\n    float _7146 = (0.300000011920928955078125 * _7123) * _7118;\n    if (_7146 > s.clearcoat)\n    {\n        s.clearcoat = _7146;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7159;\n    if (pud > 0.0)\n    {\n        _7159 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7159 = 0.0;\n    }\n    if (_7159 > 0.0)\n    {\n        float2 _7177 = fa_world_pos.xz + fa_weather_origin(_564);\n        float2 param_1 = _7177 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_7177 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7211 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7159) * _7122;\n        if (_7211 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_7211));\n            float _7226 = fast::clamp(_564.fa_weather2.x, 0.0, 1.0);\n            if (_7226 > 0.0)\n            {\n                float2 param_5 = _7177;\n                float param_6 = _7226;\n                float param_7 = fa_footprint;\n                float2 _7238 = fa_ripples(param_5, param_6, param_7, _564);\n                n += (float3(_7238.x, 0.0, _7238.y) * _7211);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7211));\n            s.metallic *= (1.0 - _7211);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7211);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7211);\n            s.clearcoat = fast::max(s.clearcoat, _7211);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_564.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_7113 * 0.949999988079071044921875));\n    s.metallic *= _7122;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7113);\n    s.clearcoat *= _7122;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _564, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_564.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4024 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4024;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _564)\n{\n    return 1.0 + (3.0 * fast::clamp(_564.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _564, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4680 = (1.0 - _564.fa_rpa_tile.w) - _564.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4685 = _564.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4680 > 0.0005000000237487256526947021484375)\n    {\n        if (_4685)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _564.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _564, fa_env_smp, fa_probe_atlas) * _4680;\n            }\n        }\n        else\n        {\n            amb = _564.fa_ambient.xyz * _4680;\n        }\n    }\n    bool _4736 = _564.fa_rpa_tile.w > 0.0;\n    if (_4736)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _564.fa_rpa_tile.xy;\n            float param_4 = _564.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _564, fa_env_smp, fa_probe_atlas) * _564.fa_rpa_tile.w);\n        }\n    }\n    bool _4767 = _564.fa_rpb_tile.w > 0.0;\n    if (_4767)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _564.fa_rpb_tile.xy;\n            float param_7 = _564.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _564, fa_env_smp, fa_probe_atlas) * _564.fa_rpb_tile.w);\n        }\n    }\n    if ((_4685 || _4736) || _4767)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_564);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4044 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4047 = _4044.x;\n    float _4049 = _4044.z;\n    float2 e = float2(_4047, _4049);\n    if (_4044.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4049)) * ((_4047 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4047)) * ((_4049 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _7328 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _7333 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _7338 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _7343 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _7346 = _7343.z < 0.5;\n    bool _7354;\n    if (!_7346)\n    {\n        _7354 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _7354 = _7346;\n    }\n    if (_7354)\n    {\n        return float3(0.0);\n    }\n    float _7361 = fast::max(_7328.w, 9.9999997473787516355514526367188e-05);\n    float3 _7364 = _7333.xyz;\n    float3 _7368 = _7328.xyz;\n    float3 _7372 = (fa_world_pos - _7368) / float3(_7361);\n    float3 _7381 = fast::min(_7372 + float3(0.5), (_7364 - float3(0.5)) - _7372);\n    float _7390 = fast::min(_7381.x, fast::min(_7381.y, _7381.z));\n    if (!(_7390 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _7405 = _7364 - float3(1.0);\n    float3 _7406 = fast::clamp(_7372, float3(0.0), _7405);\n    float3 _7414 = fast::min(floor(_7406), fast::max(_7364 - float3(2.0), float3(0.0)));\n    float3 _7418 = _7406 - _7414;\n    float3 _7429 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7361));\n    int _7434 = int(_7338.y + 0.5);\n    float _7439 = 0.3257350027561187744140625 * n.y;\n    float _7443 = 0.3257350027561187744140625 * n.z;\n    float _7447 = 0.3257350027561187744140625 * n.x;\n    float _7454 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7461 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7470 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7477 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7490 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _7497 = 8 + int(_7343.w);\n    float _7524;\n    float _7537;\n    float _7551;\n    for (int k = 0; k < _7497; k++)\n    {\n        float _7510 = float(k & 1);\n        float _7514 = float((k >> 1) & 1);\n        float _7518 = float((k >> 2) & 1);\n        if (_7510 > 0.5)\n        {\n            _7524 = _7418.x;\n        }\n        else\n        {\n            _7524 = 1.0 - _7418.x;\n        }\n        if (_7514 > 0.5)\n        {\n            _7537 = _7418.y;\n        }\n        else\n        {\n            _7537 = 1.0 - _7418.y;\n        }\n        if (_7518 > 0.5)\n        {\n            _7551 = _7418.z;\n        }\n        else\n        {\n            _7551 = 1.0 - _7418.z;\n        }\n        float _7561 = (_7524 * _7537) * _7551;\n        if (!(_7561 > 0.0))\n        {\n            continue;\n        }\n        float3 _7574 = fast::min(_7414 + float3(_7510, _7514, _7518), _7405);\n        int _7594 = int(((_7338.x + _7574.x) + (_7333.x * (_7574.y + (_7333.y * _7574.z)))) + 0.5);\n        float2 _7609 = float2(float(_7594 % _7434) * 10.0, 1024.0 + (float(_7594 / _7434) * 11.0));\n        float2 param_4 = _7609 + float2(9.5, 10.5);\n        float4 _7617 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _7620 = _7617.y < 0.5;\n        bool _7629;\n        if (!_7620)\n        {\n            _7629 = _7617.x > _7343.y;\n        }\n        else\n        {\n            _7629 = _7620;\n        }\n        if (_7629)\n        {\n            continue;\n        }\n        float3 _7641 = _7429 - (_7368 + (_7574 * _7361));\n        float _7644 = length(_7641);\n        float3 _7650 = _7641 / float3(fast::max(_7644, 9.9999997473787516355514526367188e-05));\n        float _7660 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_7650, n) + 1.0) * 0.5);\n        float w = _7561 * (_7660 * _7660);\n        float3 param_5 = _7650;\n        float2 param_6 = (_7609 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _7679 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _7686 = _7644 / fast::max(_7338.z, 9.9999997473787516355514526367188e-05);\n        float _7689 = _7679.x;\n        if (_7686 > _7689)\n        {\n            float _7702 = fast::max(_7679.y - (_7689 * _7689), 0.0);\n            float _7707 = _7686 - _7689;\n            float _7716 = _7702 / fast::max(_7702 + (_7707 * _7707), 9.9999999600419720025001879548654e-13);\n            w *= ((_7716 * _7716) * _7716);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _7609 + float2(0.5, 10.5);\n        float2 param_8 = _7609 + float2(1.5, 10.5);\n        float2 param_9 = _7609 + float2(2.5, 10.5);\n        float2 param_10 = _7609 + float2(3.5, 10.5);\n        float2 param_11 = _7609 + float2(4.5, 10.5);\n        float2 param_12 = _7609 + float2(5.5, 10.5);\n        float2 param_13 = _7609 + float2(6.5, 10.5);\n        float2 param_14 = _7609 + float2(7.5, 10.5);\n        float2 param_15 = _7609 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _7439)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _7443)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _7447)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _7454)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _7461)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _7470)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _7477)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _7490)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_7390 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _7841;\n    if (_564.fa_gi.z > 0.5)\n    {\n        _7841 = _7343.x;\n    }\n    else\n    {\n        _7841 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_7338.w * _7841);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _7862 = _564.fa_stereo_px.x > 0.0;\n    bool _7870;\n    if (_7862)\n    {\n        _7870 = gl_FragCoord.x >= _564.fa_stereo_px.x;\n    }\n    else\n    {\n        _7870 = _7862;\n    }\n    float4 _7871;\n    if (_7870)\n    {\n        _7871 = _564.fa_camera_pos_r;\n    }\n    else\n    {\n        _7871 = _564.fa_camera_pos;\n    }\n    float3 _7883 = fast::normalize(_7871.xyz - fa_world_pos);\n    int _7888 = int(_564.fa_gi.x + 0.5);\n    int _7893 = int(_564.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _7893) && (k < 8); k++)\n    {\n        int param = _7888 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _7883;\n        float3 _7918 = fa_gi_grid(param, param_1, param_2, param_3, _564, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _7923 = param_3 * left;\n        acc += (_7918 * _7923);\n        left -= _7923;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_564.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _7952 = fa_gi_light(param, param_1, _564, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _7952;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _564, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_564.fa_gi_px.x > 0.5)\n    {\n        float4 _7994 = float4(fa_world_pos, 1.0);\n        float2 _8013 = float2(dot(_564.fa_ct_vpx, _7994), dot(_564.fa_ct_vpy, _7994)) / float2(fast::max(dot(_564.fa_ct_vpw, _7994), 9.9999997473787516355514526367188e-05));\n        float _8022;\n        if (_564.fa_ct_a.y > 0.5)\n        {\n            _8022 = (_8013.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8022 = 0.5 - (_8013.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_8013.x * 0.5) + 0.5, _8022) * _564.fa_ct_a.zw), int2(0), int2(_564.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_564.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _564.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _564, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_564.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _564, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4869 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4877 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4880 = int(_4869);\n    int _4883 = int(_4877);\n    float _4893 = _4877 - float(_4883);\n    int _4948 = (_4880 * 9) + _4883;\n    int _4968 = ((_4880 + 1) * 9) + _4883;\n    return mix(mix(_4944[_4948], _4944[_4948 + 1], _4893), mix(_4944[_4968], _4944[_4968 + 1], _4893), _4869 - float(_4880));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _8890 = false;\n    float _8891 = 1.0;\n    float _8892 = 1.0;\n    float _8893 = 1.0;\n    float _8894 = 0.0;\n    float _8895 = 0.0;\n    float _8896 = 0.0;\n    float _8897 = 0.0;\n    float _8899 = 1.0;\n    bool _8900 = false;\n    float3 _8901 = float3(0.0);\n    float _8902 = 1.0;\n    float _8903 = 1.0;\n    float _8904 = 1.0;\n    float _8905 = 0.0;\n    float _8906 = 0.0;\n    float3 _8907 = float3(1.0, 0.0, 0.0);\n    float3 _8908 = float3(0.0, 0.0, 1.0);\n    float _8909 = 1.0;\n    float _8910 = 1.0;\n    bool _8911 = false;\n    float _8912 = 0.0;\n    float3 _8913 = float3(1.0, 0.0, 0.0);\n    float _8914 = 0.0;\n    float _8915 = 0.0;\n    float3 _8916 = float3(1.0);\n    float _8917 = 0.0;\n    float _5028 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5032 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5037 = (_5028 != 1.0) || (_5032 != 1.5);\n    bool _5046;\n    if (!_5037)\n    {\n        _5046 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5046 = _5037;\n    }\n    if (_5046)\n    {\n        float _5054 = (_5032 - 1.0) / (_5032 + 1.0);\n        f0 = mix(fast::min(float3(_5054 * _5054) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5028, s.albedo, float3(metallic));\n        _8891 = mix(_5028, 1.0, metallic);\n        _8890 = true;\n    }\n    float _5081 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5081 > 0.0)\n    {\n        float _5089 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _8894 = _5081;\n        _8895 = _5089;\n        float _5096 = _5089 * _5089;\n        _8896 = _5096;\n        _8897 = _5096 * _5096;\n        float _5108 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _8899 = _5108;\n        _8892 = 1.0 - (_5081 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5108, 0.0, 1.0), 5.0))));\n        _8890 = true;\n    }\n    float3 _5127 = fast::max(s.sheen_color, float3(0.0));\n    float _5136 = fast::max(_5127.x, fast::max(_5127.y, _5127.z));\n    if (_5136 > 0.0)\n    {\n        float _5144 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _8900 = true;\n        _8901 = _5127;\n        _8902 = _5144;\n        _8903 = _5144 * _5144;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5144;\n        float _5161 = fa_sheen_albedo(param, param_1);\n        _8905 = _5161;\n        _8904 = 1.0 - fast::min(_5136 * _5161, 1.0);\n        _8890 = true;\n    }\n    _8893 = _8892 * _8904;\n    float _5180 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5180 != 0.0)\n    {\n        float3 _5195 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5195;\n        if (dot(_5195, _5195) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5211 = t;\n        float3 _5212 = fast::normalize(_5211);\n        t = _5212;\n        float3 _5237 = fast::normalize((_5212 * cos(s.anisotropy_rotation)) + ((cross(n, _5212) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _8907 = _5237;\n        _8908 = cross(n, _5237);\n        float _5247 = roughness * roughness;\n        float _5253 = mix(_5247, 1.0, _5180 * _5180);\n        bool _5255 = _5180 > 0.0;\n        _8909 = _5255 ? _5253 : _5247;\n        _8910 = _5255 ? _5247 : _5253;\n        _8906 = _5180;\n        _8890 = true;\n    }\n    float _5272 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5272 > 0.0)\n    {\n        float3 _5287 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5287;\n        if (dot(_5287, _5287) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5302 = t_1;\n        float3 _5303 = fast::normalize(_5302);\n        t_1 = _5303;\n        float3 _5312 = cross(n, _5303) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _8913 = fast::normalize((t_1 * s.hair_flow.x) + (_5312 * s.hair_flow.y));\n        }\n        else\n        {\n            _8913 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5312 * sin(s.anisotropy_rotation)));\n        }\n        _8911 = true;\n        _8912 = _5272;\n        _8914 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _8915 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _8916 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _8917 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5272;\n        _8890 = true;\n    }\n    return FaLayers{ short(_8890), _8891, _8892, _8893, _8894, _8895, _8896, _8897, i.world_normal, _8899, short(_8900), _8901, _8902, _8903, _8904, _8905, _8906, _8907, _8908, _8909, _8910, short(_8911), _8912, _8913, _8914, _8915, _8916, _8917 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4833 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4836 = _4833.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4836 * _4836, exp2((-9.27999973297119140625) * ndv)) * _4836) + _4833.y)) + _4833.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4264 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4271 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4278 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4284 = dot(bx.xyz, d);\n    float _4288 = dot(by.xyz, d);\n    float _4292 = dot(bz.xyz, d);\n    float _4298;\n    if (_4284 > 9.9999999747524270787835121154785e-07)\n    {\n        _4298 = (1.0 - _4264) / _4284;\n    }\n    else\n    {\n        float _4312;\n        if (_4284 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4312 = ((-1.0) - _4264) / _4284;\n        }\n        else\n        {\n            _4312 = 1000000015047466219876688855040.0;\n        }\n        _4298 = _4312;\n    }\n    float tx = _4298;\n    float _4329;\n    if (_4288 > 9.9999999747524270787835121154785e-07)\n    {\n        _4329 = (1.0 - _4271) / _4288;\n    }\n    else\n    {\n        float _4342;\n        if (_4288 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4342 = ((-1.0) - _4271) / _4288;\n        }\n        else\n        {\n            _4342 = 1000000015047466219876688855040.0;\n        }\n        _4329 = _4342;\n    }\n    float ty = _4329;\n    float _4358;\n    if (_4292 > 9.9999999747524270787835121154785e-07)\n    {\n        _4358 = (1.0 - _4278) / _4292;\n    }\n    else\n    {\n        float _4371;\n        if (_4292 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4371 = ((-1.0) - _4278) / _4292;\n        }\n        else\n        {\n            _4371 = 1000000015047466219876688855040.0;\n        }\n        _4358 = _4371;\n    }\n    float _4383 = tx;\n    float _4386 = (_4383 > 0.0) ? _4383 : 1000000015047466219876688855040.0;\n    tx = _4386;\n    float _4387 = ty;\n    float _4390 = (_4387 > 0.0) ? _4387 : 1000000015047466219876688855040.0;\n    ty = _4390;\n    float _4400 = fast::min(_4386, fast::min(_4390, (_4358 > 0.0) ? _4358 : 1000000015047466219876688855040.0));\n    if (_4400 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4416 = (fa_world_pos + (d * _4400)) - posw.xyz;\n    float3 _4421;\n    if (dot(_4416, _4416) > 1.0000000133514319600180897396058e-10)\n    {\n        _4421 = fast::normalize(_4416);\n    }\n    else\n    {\n        _4421 = d;\n    }\n    return _4421;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4096;\n    if (lv == 0)\n    {\n        _4096 = 0.0;\n    }\n    else\n    {\n        _4096 = res + 2.0;\n    }\n    float _4106;\n    if (lv == 0)\n    {\n        _4106 = 0.0;\n    }\n    else\n    {\n        _4106 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4096, _4106)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4152;\n    if (res > 64.5)\n    {\n        _4152 = 5.0;\n    }\n    else\n    {\n        _4152 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4167 = fast::clamp(rough, 0.0, 1.0) * (_4152 - 1.0);\n    int _4174 = int(fast::min(floor(_4167), _4152 - 2.0));\n    float _4179 = _4167 - float(_4174);\n    float3 param = d;\n    float2 _4183 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4174;\n    float2 param_4 = _4183;\n    float3 _4193 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4179 < 0.00200000009499490261077880859375)\n    {\n        return _4193;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4174 + 1;\n    float2 param_8 = _4183;\n    return mix(_4193, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4179));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _564, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4447 = (1.0 - _564.fa_rpa_tile.w) - _564.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4451 = _4447 > 0.0005000000237487256526947021484375;\n    bool _4458;\n    if (_4451)\n    {\n        _4458 = _564.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4458 = _4451;\n    }\n    if (_4458)\n    {\n        float _4464 = rough * rough;\n        float _4495 = 0.60000002384185791015625 * _4464;\n        outc = mix(mix(_564.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_564.fa_env_horizon.xyz, _564.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4464)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4495, 0.0500000007450580596923828125 + _4495, d.y))), ((_564.fa_env_sky.xyz + _564.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4464 * 0.60000002384185791015625)) * _4447;\n    }\n    float4 _4559;\n    float4 _4580;\n    float4 _4594;\n    float4 _4608;\n    float4 _4622;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _564.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4447;\n        bool _4549;\n        if (_4451)\n        {\n            _4549 = _564.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4549 = _4451;\n        }\n        bool run = _4549;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4559 = _564.fa_rpa_tile;\n            }\n            else\n            {\n                _4559 = _564.fa_rpb_tile;\n            }\n            origin = _4559.xy;\n            res = _4559.z;\n            wgt = _4559.w;\n            run = _4559.w > 0.0;\n            if (t == 1)\n            {\n                _4580 = _564.fa_rpa_pos;\n            }\n            else\n            {\n                _4580 = _564.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4594 = _564.fa_rpa_bx;\n            }\n            else\n            {\n                _4594 = _564.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4608 = _564.fa_rpa_by;\n            }\n            else\n            {\n                _4608 = _564.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4622 = _564.fa_rpa_bz;\n            }\n            else\n            {\n                _4622 = _564.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4580;\n                float4 param_2 = _4594;\n                float4 param_3 = _4608;\n                float4 param_4 = _4622;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_564);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _564, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5391 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5391, _5391) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5391), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5419;\n            if (L.aniso >= 0.0)\n            {\n                _5419 = L.b;\n            }\n            else\n            {\n                _5419 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5419, v), _5419), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5450 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5450.x) + (float3(L.f90) * _5450.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5520 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5520.x) + _5520.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _564, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _564, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _5571 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _5575 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _5586 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _5586;\n    float3 param_3 = i.view_dir;\n    float param_4 = _5571;\n    float param_5 = _5575;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_5571));\n    FaLayers _5603 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5603;\n    float3 param_8 = _5586;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _5575;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _564, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 ambient(thread const SurfaceInput& i, thread const Surface& s, thread const float3& ambientColor, constant fa_mesh_fs_params& _564, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1, _564, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_564.fa_cl_info.x) + int(_564.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _564, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _564)\n{\n    return li * ((_564.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _564) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _5897;\n    if (fa_lm.z > 0.5)\n    {\n        _5897 = 0.0;\n    }\n    else\n    {\n        _5897 = 1.0 - fast::clamp(_564.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _5908 = _5897 < 1.0;\n    bool _5914;\n    if (_5908)\n    {\n        int param = li;\n        _5914 = fa_light_baked(param, _564, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _5914 = _5908;\n    }\n    return _5914 ? _5897 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _564) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _741 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _754 = (c - (ru * hx)) - p;\n        float3 _760 = ru * (2.0 * hx);\n        float _766 = fast::max(dot(_760, _760), 9.9999999392252902907785028219223e-09);\n        float _770 = dot(_754, _760);\n        float t = fast::clamp((-_770) / _766, 0.0, 1.0);\n        if (_741)\n        {\n            float _785 = dot(r, _760);\n            float _791 = _766 - (_785 * _785);\n            if (abs(_791) > (9.9999997473787516355514526367188e-06 * _766))\n            {\n                t = fast::clamp(((dot(r, _754) * _785) - _770) / _791, 0.0, 1.0);\n            }\n        }\n        return (p + _754) + (_760 * t);\n    }\n    float3 q = p;\n    float _823 = dot(r, axis);\n    bool _831;\n    if (_741)\n    {\n        _831 = abs(_823) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _831 = _741;\n    }\n    if (_831)\n    {\n        float _841 = dot(c - p, axis) / _823;\n        if (_841 > 0.0)\n        {\n            q = p + (r * _841);\n        }\n    }\n    float3 _854 = q - c;\n    float2 xy = float2(dot(_854, ru), dot(_854, uu));\n    if (shape > 0.5)\n    {\n        float _869 = length(xy);\n        if (_869 > hx)\n        {\n            xy *= (hx / _869);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _661 = dot(d, right);\n    float _665 = dot(d, up);\n    float _676;\n    if (((_661 * _661) + (_665 * _665)) > 1.0000000133514319600180897396058e-10)\n    {\n        _676 = precise::atan2(_665, _661) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _676 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_676 - floor(_676)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _514 = abs(d);\n    float _516 = _514.x;\n    float _518 = _514.y;\n    bool _519 = _516 >= _518;\n    bool _527;\n    if (_519)\n    {\n        _527 = _516 >= _514.z;\n    }\n    else\n    {\n        _527 = _519;\n    }\n    int _528;\n    if (_527)\n    {\n        _528 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _541;\n        if (_518 >= _514.z)\n        {\n            _541 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _541 = (d.z > 0.0) ? 4 : 5;\n        }\n        _528 = _541;\n    }\n    return _528;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _907 = fa_light_base(param, _564);\n    bool _911 = _564.fa_ambient.w > 4.5;\n    int param_1 = _907;\n    float4 _915 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _907 + 1;\n    float4 _920 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _923 = _920.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _933 = _911 && (_923 > 2.5);\n    fa_light_is_area = _933;\n    bool _935 = _923 < 0.5;\n    float3 l;\n    if (_935)\n    {\n        l = fast::normalize(_915.xyz);\n        if (_911)\n        {\n            int param_3 = _907 + 6;\n            float4 _949 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_949.z > 0.5)\n            {\n                int param_4 = _907 + 4;\n                float4 _959 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _907 + 5;\n                float4 _964 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _949.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _959.xyz) * _959.w, (-dot(world_pos, _964.xyz)) * _964.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _994 = _915.xyz;\n        float3 _996 = _994 - world_pos;\n        float3 to_light = _996;\n        float _999 = length(_996);\n        float reach = _999;\n        bool front = true;\n        if (_933)\n        {\n            int param_8 = _907 + 7;\n            reach = fast::max(_999 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _907 + 4;\n            float4 _1023 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _907 + 5;\n            float4 _1028 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _907 + 6;\n            float4 _1033 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1034 = _1033.w;\n            int param_12 = _907 + 2;\n            float3 _1041 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1043 = _1034 > 1.5;\n            bool _1051;\n            if (!_1043)\n            {\n                _1051 = dot(_1041, to_light) < 0.0;\n            }\n            else\n            {\n                _1051 = _1043;\n            }\n            front = _1051;\n            float3 r = float3(0.0);\n            bool _1058 = _564.fa_stereo_px.x > 0.0;\n            bool _1069;\n            if (_1058)\n            {\n                _1069 = gl_FragCoord.x >= _564.fa_stereo_px.x;\n            }\n            else\n            {\n                _1069 = _1058;\n            }\n            float4 _1070;\n            if (_1069)\n            {\n                _1070 = _564.fa_camera_pos_r;\n            }\n            else\n            {\n                _1070 = _564.fa_camera_pos;\n            }\n            float3 _1083 = _1070.xyz - world_pos;\n            bool _1087 = dot(n, n) > 0.5;\n            bool _1095;\n            if (_1087)\n            {\n                _1095 = dot(_1083, _1083) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1095 = _1087;\n            }\n            if (_1095)\n            {\n                r = reflect(-fast::normalize(_1083), fast::normalize(n));\n            }\n            float3 param_13 = _994;\n            float3 param_14 = _1041;\n            float3 param_15 = _1023.xyz;\n            float3 param_16 = _1028.xyz;\n            float param_17 = _1023.w;\n            float param_18 = _1028.w;\n            float param_19 = _1034;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1131 = length(to_light);\n        dist = _1131;\n        l = to_light / float3(fast::max(_1131, 9.9999997473787516355514526367188e-05));\n        float _1145 = reach / fast::max(_915.w, 0.001000000047497451305389404296875);\n        float _1151 = fast::clamp(1.0 - (_1145 * _1145), 0.0, 1.0);\n        float _1153;\n        if (front)\n        {\n            _1153 = _1151 * _1151;\n        }\n        else\n        {\n            _1153 = 0.0;\n        }\n        atten = _1153;\n        bool _1164 = _923 < 2.5;\n        if ((_923 > 1.5) && _1164)\n        {\n            int param_22 = _907 + 2;\n            float4 _1172 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1182 = _1172.w;\n            int param_23 = _907 + 3;\n            float4 _1187 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1188 = _1187.x;\n            float cos_inner = _1188;\n            if (_1188 > 1.5)\n            {\n                cos_inner = mix(_1182, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1182, cos_inner, dot(-l, fast::normalize(_1172.xyz)));\n        }\n        if (_911 && (_923 < 1.5))\n        {\n            int param_24 = _907 + 6;\n            float4 _1212 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1212.z > 0.5)\n            {\n                float3 _1220 = -to_light;\n                int param_25 = _907 + 4;\n                int param_26 = _907 + 5;\n                float3 _1234 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1238 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1247 = float3(dot(_1220, _1234), dot(_1220, _1238), dot(_1220, cross(_1234, _1238)));\n                float3 param_27 = _1247;\n                int _1251 = fa_cube_face(param_27);\n                int param_28 = _1251;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1278 = float2(dot(_1247, cross(param_29, param_30)), dot(_1247, param_30)) / float2(fast::max(dot(_1247, param_29), 9.9999997473787516355514526367188e-05));\n                int _1282 = _1251 / 3;\n                float2 param_31 = _1212.xy + (float2(float(_1251 - (_1282 * 3)), float(_1282)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1278.x), 0.5 - (0.5 * _1278.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _907 + 7;\n            float4 _1312 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1312.z > 0.5)\n            {\n                int param_34 = _907 + 2;\n                int param_35 = _907 + 4;\n                int param_36 = _907 + 5;\n                float2 param_37 = _1312.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_911 && _1164)\n            {\n                int param_42 = _907 + 6;\n                float4 _1359 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _907 + 7;\n                float4 _1364 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1367 = _1359.z > 0.5;\n                bool _1374;\n                if (!_1367)\n                {\n                    _1374 = _1364.z > 0.5;\n                }\n                else\n                {\n                    _1374 = _1367;\n                }\n                if (_1374)\n                {\n                    int param_44 = _907 + 2;\n                    float4 _1381 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1385 = fast::normalize(_1381.xyz);\n                    int param_45 = _907 + 4;\n                    float4 _1390 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _907 + 5;\n                    float4 _1395 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1367)\n                    {\n                        float3 _1403 = -to_light;\n                        float _1410 = _1381.w;\n                        float _1426 = 0.5 / fast::max(dot(_1403, _1385) * (sqrt(fast::max(1.0 - (_1410 * _1410), 0.0)) / fast::max(_1410, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1359.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1403, _1390.xyz) * _1426), 0.5 - (dot(_1403, _1395.xyz) * _1426));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1364.z > 0.5)\n                    {\n                        float2 param_49 = _1364.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1385;\n                        float3 param_52 = _1390.xyz;\n                        float3 param_53 = _1395.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _8878 = _920.xyz * atten;\n    if (_911)\n    {\n        _8878 *= fa_light_tint;\n    }\n    int _1494;\n    if (_935)\n    {\n        _1494 = 0;\n    }\n    else\n    {\n        _1494 = ((_923 > 1.5) && (_923 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _8878, atten, 1.0, dist, _1494 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _3514 = clamp(p, int2(0), size - int2(1));\n    float4 _3521 = fa_screen_tex.read(uint2(_3514), 0);\n    bool _3524 = _3521.w > 0.5;\n    bool _3534;\n    if (_3524)\n    {\n        _3534 = abs(d - _3521.x) <= tol;\n    }\n    else\n    {\n        _3534 = _3524;\n    }\n    if (_3534)\n    {\n        best = fast::min(best, mod(floor(_3521.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3514;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2295 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2299;\n    if (conv.x < 0.5)\n    {\n        _2299 = _2295;\n    }\n    else\n    {\n        _2299 = (conv.y * conv.z) / (conv.z - (_2295 * (conv.z - conv.y)));\n    }\n    return _2299;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _564, thread float4& gl_FragCoord)\n{\n    float _2199;\n    if (gl_FragCoord.x >= _564.fa_stereo_px.x)\n    {\n        _2199 = _564.fa_stereo_px.x;\n    }\n    else\n    {\n        _2199 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2199, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _564, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2248, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2345 = fa_shadow_noise(_564, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2351 = float2(cos(_2345), sin(_2345));\n    float2 dir = _2351;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2360;\n        if (k < 0.0)\n        {\n            _2360 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2360 = k;\n        }\n        float _2379 = fast::clamp((_2360 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2398 = sqrt((float(i) + 0.5) * 0.0625) * _2379;\n            float2 param_3 = uv + (dir * (_2248.fa_shadow_bias.zw * _2398));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2412 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2412 < (zr - (_2398 * plane)))\n            {\n                sum += _2412;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2440 = sum / cnt;\n        float _2450;\n        if (k < 0.0)\n        {\n            _2450 = (-k) / fast::max(_2440, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2450 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2440, 0.0) * unit) * _2450) / texel_m, 1.5, 16.0);\n        dir = _2351;\n    }\n    float lit = 0.0;\n    int _2476 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2476; i_1++)\n    {\n        float _2495 = sqrt((float(i_1) + 0.5) / float(_2476)) * radius;\n        float2 param_7 = uv + (dir * (_2248.fa_shadow_bias.zw * _2495));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2495 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2476);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2248, texture2d<float> fa_shadow_tex)\n{\n    bool _2700 = _564.fa_pbr.z < 0.5;\n    bool _2707;\n    if (!_2700)\n    {\n        _2707 = _2248.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2707 = _2700;\n    }\n    if (_2707)\n    {\n        return 1.0;\n    }\n    int param = (int(_2248.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2720 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2721 = _2720.x;\n    if (_2721 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2730 = int(_2721 + 0.5);\n    int param_1 = _2730;\n    float4 _2734 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2730 + 1;\n    float4 _2739 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2742 = _2734.y;\n    if (_2742 > 0.0)\n    {\n        float _2759 = 1.0 - smoothstep(0.75 * _2742, _2742, length(world - _2248.fa_shadow_eye.xyz));\n        fade = _2759;\n        if (_2759 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2734.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2783 = (_2730 + 2) + (face * 6);\n    int param_4 = _2783;\n    int param_5 = _2783 + 1;\n    int param_6 = _2783 + 3;\n    float4 _2797 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2783 + 4;\n    float4 _2802 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2783 + 5;\n    float4 _2807 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2819 = _2807.x * fast::max(dot(_2797, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2824 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2847 = fast::clamp(dot(n, _2797.xyz), -1.0, 1.0);\n    float _2866 = fast::min(sqrt(1.0 - (_2847 * _2847)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2797, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2869 = _2739.y;\n    float _2871;\n    if (_2869 > 0.0)\n    {\n        _2871 = _2869;\n    }\n    else\n    {\n        _2871 = 1.5 * _2819;\n    }\n    float4 _2891 = float4(world + (n * (_2871 * sqrt(1.0 - (_2824 * _2824)))), 1.0);\n    float _2895 = dot(_2797, _2891);\n    float _2898 = _2807.y;\n    if (_2895 < _2898)\n    {\n        return 1.0;\n    }\n    float2 _2913 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2891), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2891)) / float2(_2895);\n    float _2915 = _2913.x;\n    bool _2918 = _2915 < _2802.x;\n    bool _2927;\n    if (!_2918)\n    {\n        _2927 = _2915 > _2802.z;\n    }\n    else\n    {\n        _2927 = _2918;\n    }\n    bool _2936;\n    if (!_2927)\n    {\n        _2936 = _2913.y < _2802.y;\n    }\n    else\n    {\n        _2936 = _2927;\n    }\n    bool _2945;\n    if (!_2936)\n    {\n        _2945 = _2913.y > _2802.w;\n    }\n    else\n    {\n        _2945 = _2936;\n    }\n    if (_2945)\n    {\n        return 1.0;\n    }\n    float _2951 = _2739.x;\n    float _2953;\n    if (_2951 > 0.0)\n    {\n        _2953 = _2951;\n    }\n    else\n    {\n        _2953 = 1.5 * _2819;\n    }\n    float2 param_9 = _2913;\n    float4 param_10 = _2802;\n    float param_11 = _2895 - (_2953 * (1.0 + (0.5 * _2866)));\n    float param_12 = _2819;\n    float param_13 = 1.0;\n    float param_14 = _2807.z * 0.25;\n    float param_15 = (_2819 * fast::min(_2866, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2898, _2807.z);\n    int param_17 = int(_2734.z + 0.5);\n    float param_18 = _2734.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _564, fa_shadow_smp, gl_FragCoord, _2248, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2248, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _3554 = _564.fa_ct_b.w > 0.5;\n    bool _3560;\n    if (_3554)\n    {\n        _3560 = _564.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3560 = _3554;\n    }\n    bool _3566;\n    if (_3560)\n    {\n        _3566 = _2248.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3566 = _3560;\n    }\n    if (_3566)\n    {\n        int param = (int(_2248.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3578 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3579 = _3578.z;\n        if (_3579 > 0.5)\n        {\n            traced = true;\n            float _3592 = dot(_564.fa_ct_fwd.xyz, world) + _564.fa_ct_fwd.w;\n            float _3598 = ((0.00200000009499490261077880859375 * _3592) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3604 = float4(world, 1.0);\n            float _3609 = dot(_564.fa_ct_vpw, _3604);\n            if (_3609 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3626 = float2(dot(_564.fa_ct_vpx, _3604), dot(_564.fa_ct_vpy, _3604)) / float2(_3609);\n                float _3631 = (_3626.x * 0.5) + 0.5;\n                float _3635;\n                if (_564.fa_ct_a.y > 0.5)\n                {\n                    _3635 = (_3626.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3635 = 0.5 - (_3626.y * 0.5);\n                }\n                bool _3651 = _3631 >= 0.0;\n                bool _3657;\n                if (_3651)\n                {\n                    _3657 = _3631 < 1.0;\n                }\n                else\n                {\n                    _3657 = _3651;\n                }\n                bool _3663;\n                if (_3657)\n                {\n                    _3663 = _3635 >= 0.0;\n                }\n                else\n                {\n                    _3663 = _3657;\n                }\n                bool _3669;\n                if (_3663)\n                {\n                    _3669 = _3635 < 1.0;\n                }\n                else\n                {\n                    _3669 = _3663;\n                }\n                if (_3669)\n                {\n                    int2 _3676 = int2(_564.fa_ct_a.zw);\n                    int2 _3687 = clamp(int2(float2(_3631, _3635) * _564.fa_ct_a.zw), int2(0), _3676 - int2(1));\n                    bool _3690 = _3579 < 1.5;\n                    float _3691;\n                    if (_3690)\n                    {\n                        _3691 = 1.0;\n                    }\n                    else\n                    {\n                        _3691 = (_3579 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3705 = fa_screen_tex.read(uint2(_3687), 0);\n                    bool _3708 = _3705.w > 0.5;\n                    bool _3718;\n                    if (_3708)\n                    {\n                        _3718 = abs(_3592 - _3705.x) <= _3598;\n                    }\n                    else\n                    {\n                        _3718 = _3708;\n                    }\n                    if (_3718)\n                    {\n                        best = mod(floor(_3705.z / _3691), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _3687;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3687 + int2(-1);\n                        int2 param_2 = _3676;\n                        float param_3 = _3592;\n                        float param_4 = _3598;\n                        float param_5 = _3691;\n                        float param_6 = best;\n                        float _3743 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3743;\n                        int2 param_7 = _3687 + int2(0, -1);\n                        int2 param_8 = _3676;\n                        float param_9 = _3592;\n                        float param_10 = _3598;\n                        float param_11 = _3691;\n                        float param_12 = _3743;\n                        float _3758 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3758;\n                        int2 param_13 = _3687 + int2(1, -1);\n                        int2 param_14 = _3676;\n                        float param_15 = _3592;\n                        float param_16 = _3598;\n                        float param_17 = _3691;\n                        float param_18 = _3758;\n                        float _3773 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3773;\n                        int2 param_19 = _3687 + int2(-1, 0);\n                        int2 param_20 = _3676;\n                        float param_21 = _3592;\n                        float param_22 = _3598;\n                        float param_23 = _3691;\n                        float param_24 = _3773;\n                        float _3788 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3788;\n                        int2 param_25 = _3687 + int2(1, 0);\n                        int2 param_26 = _3676;\n                        float param_27 = _3592;\n                        float param_28 = _3598;\n                        float param_29 = _3691;\n                        float param_30 = _3788;\n                        float _3803 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3803;\n                        int2 param_31 = _3687 + int2(-1, 1);\n                        int2 param_32 = _3676;\n                        float param_33 = _3592;\n                        float param_34 = _3598;\n                        float param_35 = _3691;\n                        float param_36 = _3803;\n                        float _3818 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3818;\n                        int2 param_37 = _3687 + int2(0, 1);\n                        int2 param_38 = _3676;\n                        float param_39 = _3592;\n                        float param_40 = _3598;\n                        float param_41 = _3691;\n                        float param_42 = _3818;\n                        float _3833 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3833;\n                        int2 param_43 = _3687 + int2(1);\n                        int2 param_44 = _3676;\n                        float param_45 = _3592;\n                        float param_46 = _3598;\n                        float param_47 = _3691;\n                        float param_48 = _3833;\n                        float _3848 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _3848;\n                    }\n                    if ((_564.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _3867 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_3676.x, 0))), 0);\n                        float _3871;\n                        if (_3690)\n                        {\n                            _3871 = _3867.y;\n                        }\n                        else\n                        {\n                            float _3879;\n                            if (_3579 < 2.5)\n                            {\n                                _3879 = _3867.z;\n                            }\n                            else\n                            {\n                                _3879 = _3867.w;\n                            }\n                            _3871 = _3879;\n                        }\n                        if (_3871 < 16777214.0)\n                        {\n                            float param_49 = _3871;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3898 = !traced;\n    bool _3905;\n    if (!_3898)\n    {\n        _3905 = _564.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3905 = _3898;\n    }\n    if (_3905)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, _564, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2248, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2248)\n{\n    float _2238;\n    if (i == 0)\n    {\n        _2238 = _2248.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2254;\n        if (i == 1)\n        {\n            _2254 = _2248.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2262;\n            if (i == 2)\n            {\n                _2262 = _2248.fa_shadow_split.z;\n            }\n            else\n            {\n                _2262 = _2248.fa_shadow_split.w;\n            }\n            _2254 = _2262;\n        }\n        _2238 = _2254;\n    }\n    return _2238;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _564, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2248, texture2d<float> fa_shadow_tex)\n{\n    float _2541 = fast::max(_2248.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2546 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2552 = sqrt(1.0 - (_2546 * _2546));\n    float _2560 = fast::min(_2552 / fast::max(_2546, 0.20000000298023223876953125), 4.0);\n    float _2565;\n    if (_2248.fa_shadow_bias.y > 0.0)\n    {\n        _2565 = _2248.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2565 = 1.5 * _2248.fa_shadow_info[ci].x;\n    }\n    float4 _2590 = _2248.fa_shadow_mat[ci] * float4(world + (n * (_2565 * _2552)), 1.0);\n    float _2597 = _2590.x;\n    bool _2600 = _2597 < _2248.fa_shadow_rect[ci].x;\n    bool _2609;\n    if (!_2600)\n    {\n        _2609 = _2597 > _2248.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2609 = _2600;\n    }\n    bool _2618;\n    if (!_2609)\n    {\n        _2618 = _2590.y < _2248.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2618 = _2609;\n    }\n    bool _2627;\n    if (!_2618)\n    {\n        _2627 = _2590.y > _2248.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2627 = _2618;\n    }\n    bool _2634;\n    if (!_2627)\n    {\n        _2634 = _2590.z > 1.0;\n    }\n    else\n    {\n        _2634 = _2627;\n    }\n    if (_2634)\n    {\n        return -1.0;\n    }\n    float _2642;\n    if (_2248.fa_shadow_bias.x > 0.0)\n    {\n        _2642 = _2248.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2642 = 1.5 * _2248.fa_shadow_info[ci].x;\n    }\n    float2 param = _2590.xy;\n    float4 param_1 = _2248.fa_shadow_rect[ci];\n    float param_2 = _2590.z - ((_2642 * (1.0 + (0.5 * _2560))) / _2541);\n    float param_3 = _2248.fa_shadow_info[ci].x;\n    float param_4 = _2541;\n    float param_5 = _2541 * 0.25;\n    float param_6 = ((_2248.fa_shadow_info[ci].x * fast::min(_2560, 3.0)) * 0.5) / _2541;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2248.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2248.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _564, fa_shadow_smp, gl_FragCoord, _2248, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _564, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2248, texture2d<float> fa_shadow_tex)\n{\n    if (_564.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3020 = int(_2248.fa_shadow_cfg.x + 0.5);\n    if (_3020 < 1)\n    {\n        return 1.0;\n    }\n    float _3035 = dot(world - _2248.fa_shadow_eye.xyz, _2248.fa_shadow_fwd.xyz);\n    int param = _3020 - 1;\n    if (_3035 > fa_shadow_split_at(param, _2248))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3047 = _3020 > 1;\n    bool _3054;\n    if (_3047)\n    {\n        _3054 = _3035 > _2248.fa_shadow_split.x;\n    }\n    else\n    {\n        _3054 = _3047;\n    }\n    if (_3054)\n    {\n        ci = 1;\n    }\n    bool _3058 = _3020 > 2;\n    bool _3065;\n    if (_3058)\n    {\n        _3065 = _3035 > _2248.fa_shadow_split.y;\n    }\n    else\n    {\n        _3065 = _3058;\n    }\n    if (_3065)\n    {\n        ci = 2;\n    }\n    bool _3069 = _3020 > 3;\n    bool _3076;\n    if (_3069)\n    {\n        _3076 = _3035 > _2248.fa_shadow_split.z;\n    }\n    else\n    {\n        _3076 = _3069;\n    }\n    if (_3076)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3087 = min(_3020, 4);\n    float _3128;\n    for (int c = ci; c < _3087; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3107 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _564, fa_shadow_smp, gl_FragCoord, _2248, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3107;\n            break;\n        }\n        if (_3107 < 0.0)\n        {\n            continue;\n        }\n        s = _3107;\n        ci = c;\n        if (_2248.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3128 = fa_shadow_split_at(param_5, _2248);\n            }\n            else\n            {\n                _3128 = _2248.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3147 = _2248.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2248) - _3128, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3035 - (fa_shadow_split_at(param_7, _2248) - _3147)) / _3147, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3179;\n        if ((ci + 1) < _3020)\n        {\n            _3179 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3179 = 1.0;\n        }\n        s = mix(s, _3179, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _564, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2248, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _3305 = _564.fa_ct_b.y > 0.5;\n    bool _3311;\n    if (_3305)\n    {\n        _3311 = _564.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3311 = _3305;\n    }\n    if (_3311)\n    {\n        float _3325 = dot(_564.fa_ct_fwd.xyz, fa_world_pos) + _564.fa_ct_fwd.w;\n        float4 _3333 = float4(fa_world_pos, 1.0);\n        float _3339 = dot(_564.fa_ct_vpw, _3333);\n        if (_3339 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3358 = float2(dot(_564.fa_ct_vpx, _3333), dot(_564.fa_ct_vpy, _3333)) / float2(_3339);\n            float _3363 = (_3358.x * 0.5) + 0.5;\n            float _3367;\n            if (_564.fa_ct_a.y > 0.5)\n            {\n                _3367 = (_3358.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3367 = 0.5 - (_3358.y * 0.5);\n            }\n            bool _3383 = _3363 >= 0.0;\n            bool _3389;\n            if (_3383)\n            {\n                _3389 = _3363 < 1.0;\n            }\n            else\n            {\n                _3389 = _3383;\n            }\n            bool _3395;\n            if (_3389)\n            {\n                _3395 = _3367 >= 0.0;\n            }\n            else\n            {\n                _3395 = _3389;\n            }\n            bool _3401;\n            if (_3395)\n            {\n                _3401 = _3367 < 1.0;\n            }\n            else\n            {\n                _3401 = _3395;\n            }\n            if (_3401)\n            {\n                int2 _3417 = clamp(int2(float2(_3363, _3367) * _564.fa_ct_a.zw), int2(0), int2(_564.fa_ct_a.zw) - int2(1));\n                float4 _3425 = fa_screen_tex.read(uint2(_3417), 0);\n                bool _3428 = _3425.w > 0.5;\n                bool _3444;\n                if (_3428)\n                {\n                    _3444 = abs(_3325 - _3425.x) <= (((0.00200000009499490261077880859375 * _3325) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3444 = _3428;\n                }\n                if (_3444)\n                {\n                    rt_hit = true;\n                    rt_vis = _3425.y;\n                    if (_564.fa_ct_b.y > 1.5)\n                    {\n                        float4 _3464 = fa_screen_tex.read(uint2((_3417 + int2(int(_564.fa_ct_a.z), 0))), 0);\n                        float _3465 = _3464.x;\n                        if (_3465 < 16777214.0)\n                        {\n                            float param = _3465;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3478 = _564.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _3478)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3, _564, fa_shadow_smp, gl_FragCoord, _2248, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3496;\n        if (_3478)\n        {\n            _3496 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3496 = rt_vis;\n        }\n        return _3496;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2248, texture2d<float> fa_screen_tex)\n{\n    bool _5624 = _564.fa_ct_a.x < 0.5;\n    bool _5631;\n    if (!_5624)\n    {\n        _5631 = _2248.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5631 = _5624;\n    }\n    if (_5631)\n    {\n        return 1.0;\n    }\n    int param = (int(_2248.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5644 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5645 = _5644.y;\n    float len = _5645;\n    if (_5645 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5655 = _564.fa_stereo_px.x > 0.0;\n    bool _5663;\n    if (_5655)\n    {\n        _5663 = gl_FragCoord.x >= _564.fa_stereo_px.x;\n    }\n    else\n    {\n        _5663 = _5655;\n    }\n    float4 _5664;\n    if (_5663)\n    {\n        _5664 = _564.fa_camera_pos_r;\n    }\n    else\n    {\n        _5664 = _564.fa_camera_pos;\n    }\n    float _5675 = length(world - _5664.xyz);\n    float _5684 = 1.0 - smoothstep(0.5 * _564.fa_ct_b.x, _564.fa_ct_b.x, _5675);\n    if (_5684 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5690 = len;\n    float _5693 = fast::min(_5690, 0.89999997615814208984375 * dist);\n    len = _5693;\n    float _5698 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5675);\n    float _5703 = _5698 + (0.5 * _5693);\n    float3 _5709 = world + (gn * _5698);\n    float _5711 = fa_shadow_noise(_564, gl_FragCoord);\n    float occ = 0.0;\n    float _5772;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5726 = (float(k) + _5711) * 0.083333335816860198974609375;\n        float3 _5734 = _5709 + (l * (_5726 * len));\n        float4 _5740 = float4(_5734, 1.0);\n        float _5745 = dot(_564.fa_ct_vpw, _5740);\n        if (_5745 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5763 = float2(dot(_564.fa_ct_vpx, _5740), dot(_564.fa_ct_vpy, _5740)) / float2(_5745);\n        float _5767 = _5763.x * 0.5;\n        float _5768 = _5767 + 0.5;\n        if (_564.fa_ct_a.y > 0.5)\n        {\n            _5772 = (_5763.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5772 = 0.5 - (_5763.y * 0.5);\n        }\n        bool _5788 = _5768 < 0.0;\n        bool _5795;\n        if (!_5788)\n        {\n            _5795 = _5768 >= 1.0;\n        }\n        else\n        {\n            _5795 = _5788;\n        }\n        bool _5802;\n        if (!_5795)\n        {\n            _5802 = _5772 < 0.0;\n        }\n        else\n        {\n            _5802 = _5795;\n        }\n        bool _5809;\n        if (!_5802)\n        {\n            _5809 = _5772 >= 1.0;\n        }\n        else\n        {\n            _5809 = _5802;\n        }\n        if (_5809)\n        {\n            break;\n        }\n        float4 _5833 = fa_screen_tex.read(uint2(clamp(int2(float2(_5768, _5772) * _564.fa_ct_a.zw), int2(0), int2(_564.fa_ct_a.zw) - int2(1))), 0);\n        if (_5833.w < 0.5)\n        {\n            continue;\n        }\n        float _5851 = (dot(_564.fa_ct_fwd.xyz, _5734) + _564.fa_ct_fwd.w) - _5833.x;\n        if ((_5851 > _5698) && (_5851 < _5703))\n        {\n            occ = fast::max(occ, (1.0 - (_5726 * _5726)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5768, 0.5 - _5767), fast::min(_5772, 1.0 - _5772))));\n        }\n    }\n    return 1.0 - (occ * _5684);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _564, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2248, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _5982 = fa_baked_keep(param, _564, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_5982 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _564, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6008 = fa_light_sample_n(param_2, param_3, param_4, _564, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _9046 = _6008.color;\n    float _9047 = _6008.attenuation;\n    float _9048 = _6008.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _6011 = _6008.type == 0;\n    if (_6011 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6008.direction;\n        float _6022 = fa_shadow_factor(param_5, param_6, fa_rt_slope, fa_rt_tint, _564, fa_shadow_smp, gl_FragCoord, _2248, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _9048 = _6022;\n        _9046 = (_9046 * _6022) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6035 = _6008.type != 0;\n        bool _6041;\n        if (_6035)\n        {\n            _6041 = _9047 > 0.0;\n        }\n        else\n        {\n            _6041 = _6035;\n        }\n        if (_6041)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _564);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6008.direction;\n            float _6060 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _564, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2248, fa_shadow_tex, fa_screen_tex);\n            _9048 = _6060;\n            _9046 = (_9046 * _6060) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6075 = _564.fa_ct_a.x > 0.5;\n    bool _6081;\n    if (_6075)\n    {\n        _6081 = _9047 > 0.0;\n    }\n    else\n    {\n        _6081 = _6075;\n    }\n    if (_6081)\n    {\n        float _6088;\n        if (_6011)\n        {\n            _6088 = 1000000000.0;\n        }\n        else\n        {\n            _6088 = _6008._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6008.direction;\n        float param_18 = _6088;\n        float _6106 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _564, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2248, fa_screen_tex);\n        _9048 *= _6106;\n        _9046 *= _6106;\n    }\n    float _6119 = _9047;\n    float _6120 = _6119 * _5982;\n    _9047 = _6120;\n    float3 _6124 = _9046;\n    float3 _6125 = _6124 * _5982;\n    _9046 = _6125;\n    return LightSample{ _6008.direction, _6125, _6120, _9048, _6008._distance, _6008.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l)\n{\n    return float3(0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2248)\n{\n    if (_2248.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3207 = int(_2248.fa_shadow_cfg.x + 0.5);\n    float _3217 = dot(world - _2248.fa_shadow_eye.xyz, _2248.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3222 = _3207 > 0;\n    bool _3231;\n    if (_3222)\n    {\n        int param = _3207 - 1;\n        _3231 = _3217 <= fa_shadow_split_at(param, _2248);\n    }\n    else\n    {\n        _3231 = _3222;\n    }\n    if (_3231)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3237 = _3207 > 1;\n        bool _3244;\n        if (_3237)\n        {\n            _3244 = _3217 > _2248.fa_shadow_split.x;\n        }\n        else\n        {\n            _3244 = _3237;\n        }\n        if (_3244)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3250 = _3207 > 2;\n        bool _3257;\n        if (_3250)\n        {\n            _3257 = _3217 > _2248.fa_shadow_split.y;\n        }\n        else\n        {\n            _3257 = _3250;\n        }\n        if (_3257)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3263 = _3207 > 3;\n        bool _3270;\n        if (_3263)\n        {\n            _3270 = _3217 > _2248.fa_shadow_split.z;\n        }\n        else\n        {\n            _3270 = _3263;\n        }\n        if (_3270)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _6207 = int2(frag) & int2(3);\n    int _6210 = _6207.x;\n    int _6213 = _6207.y;\n    int _6214 = _6213 & 1;\n    int _6227 = _6213 >> 1;\n    return (float((4 * ((2 * ((_6210 & 1) ^ _6214)) + _6214)) + ((2 * ((_6210 >> 1) ^ _6227)) + _6227)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _564, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _6250 = _564.fa_retro.z > 0.5;\n    if (_6250)\n    {\n        float3 param = c;\n        float3 _6255 = fa_linear_to_srgb(param);\n        c = _6255;\n    }\n    float _6260 = exp2(_564.fa_retro.x) - 1.0;\n    float _6265;\n    if (_564.fa_retro.y > 0.5)\n    {\n        float _6275;\n        if (gl_FragCoord.x >= _564.fa_stereo_px.x)\n        {\n            _6275 = _564.fa_stereo_px.x;\n        }\n        else\n        {\n            _6275 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6275, 0.0);\n        _6265 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6265 = 0.5;\n    }\n    c = floor((c * _6260) + float3(_6265)) / float3(_6260);\n    if (_6250)\n    {\n        float3 param_2 = c;\n        float3 _6305 = fa_srgb_to_linear(param_2);\n        c = _6305;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _564 [[buffer(1)]], constant fa_shadows& _2248 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _8607 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _8607 = -_8607;\n    }\n    float2 param = in.fa_uv;\n    float2 _8128 = fa_retro_uv(param, _564, gl_FragCoord);\n    bool _8135 = _564.fa_stereo_px.x > 0.0;\n    bool _8143;\n    if (_8135)\n    {\n        _8143 = gl_FragCoord.x >= _564.fa_stereo_px.x;\n    }\n    else\n    {\n        _8143 = _8135;\n    }\n    float4 _8144;\n    if (_8143)\n    {\n        _8144 = _564.fa_camera_pos_r;\n    }\n    else\n    {\n        _8144 = _564.fa_camera_pos;\n    }\n    float3 _8156 = fast::normalize(_8144.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _564, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _8607, in.fa_world_tangent, _8128, in.fa_vertex_color, _8156, short(gl_FrontFacing) };\n    Surface _8164 = fa_standard_surface(param_2, _564, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _8646 = _8164.albedo;\n    float _8647 = _8164.alpha;\n    float3 _8648 = _8164.normal;\n    float _8649 = _8164.metallic;\n    float _8650 = _8164.roughness;\n    float _8651 = _8164.occlusion;\n    float3 _8652 = _8164.emission;\n    float _8653 = _8164.clearcoat;\n    float _8654 = _8164.clearcoat_roughness;\n    float3 _8655 = _8164.sheen_color;\n    float _8656 = _8164.sheen_roughness;\n    float _8657 = _8164.anisotropy;\n    float _8658 = _8164.anisotropy_rotation;\n    float _8659 = _8164.specular;\n    float _8660 = _8164.ior;\n    float3 _8661 = _8164.specular_color;\n    float _8662 = _8164.transmission;\n    float _8663 = _8164.thickness;\n    float3 _8664 = _8164.attenuation_color;\n    float _8665 = _8164.attenuation_distance;\n    float _8666 = _8164.hair;\n    float _8667 = _8164.hair_shift;\n    float _8668 = _8164.hair_secondary_shift;\n    float3 _8669 = _8164.hair_secondary_color;\n    float _8670 = _8164.hair_wrap;\n    float2 _8671 = _8164.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _8607, in.fa_world_tangent, _8128, in.fa_vertex_color, _8156, short(gl_FrontFacing) };\n    Surface param_4 = _8164;\n    surface(param_3, param_4);\n    _8646 = param_4.albedo;\n    _8647 = param_4.alpha;\n    _8648 = param_4.normal;\n    _8649 = param_4.metallic;\n    _8650 = param_4.roughness;\n    _8651 = param_4.occlusion;\n    _8652 = param_4.emission;\n    _8653 = param_4.clearcoat;\n    _8654 = param_4.clearcoat_roughness;\n    _8655 = param_4.sheen_color;\n    _8656 = param_4.sheen_roughness;\n    _8657 = param_4.anisotropy;\n    _8658 = param_4.anisotropy_rotation;\n    _8659 = param_4.specular;\n    _8660 = param_4.ior;\n    _8661 = param_4.specular_color;\n    _8662 = param_4.transmission;\n    _8663 = param_4.thickness;\n    _8664 = param_4.attenuation_color;\n    _8665 = param_4.attenuation_distance;\n    _8666 = param_4.hair;\n    _8667 = param_4.hair_shift;\n    _8668 = param_4.hair_secondary_shift;\n    _8669 = param_4.hair_secondary_color;\n    _8670 = param_4.hair_wrap;\n    _8671 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _8607;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _564, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _8646 = param_7;\n    _8648 = param_8;\n    if (_564.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _8646, _8647, _8648, _8649, _8650, _8651, _8652, _8653, _8654, _8655, _8656, _8657, _8658, _8659, _8660, _8661, _8662, _8663, _8664, _8665, _8666, _8667, _8668, _8669, _8670, _8671 };\n        float3 param_10 = _8607;\n        fa_apply_weather(param_9, param_10, fa_footprint, _564, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _8646 = param_9.albedo;\n        _8647 = param_9.alpha;\n        _8648 = param_9.normal;\n        _8649 = param_9.metallic;\n        _8650 = param_9.roughness;\n        _8651 = param_9.occlusion;\n        _8652 = param_9.emission;\n        _8653 = param_9.clearcoat;\n        _8654 = param_9.clearcoat_roughness;\n        _8655 = param_9.sheen_color;\n        _8656 = param_9.sheen_roughness;\n        _8657 = param_9.anisotropy;\n        _8658 = param_9.anisotropy_rotation;\n        _8659 = param_9.specular;\n        _8660 = param_9.ior;\n        _8661 = param_9.specular_color;\n        _8662 = param_9.transmission;\n        _8663 = param_9.thickness;\n        _8664 = param_9.attenuation_color;\n        _8665 = param_9.attenuation_distance;\n        _8666 = param_9.hair;\n        _8667 = param_9.hair_shift;\n        _8668 = param_9.hair_secondary_shift;\n        _8669 = param_9.hair_secondary_color;\n        _8670 = param_9.hair_wrap;\n        _8671 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_564.fa_emissive.w > 0.5)\n    {\n        result = _8646;\n    }\n    else\n    {\n        float3 _8215 = _8648;\n        float3 _8216 = fast::normalize(_8215);\n        _8648 = _8216;\n        float3 param_11 = _8216;\n        SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _8607, in.fa_world_tangent, _8128, in.fa_vertex_color, _8156, short(gl_FrontFacing) };\n        Surface param_13 = Surface{ _8646, _8647, _8648, _8649, _8650, _8651, _8652, _8653, _8654, _8655, _8656, _8657, _8658, _8659, _8660, _8661, _8662, _8663, _8664, _8665, _8666, _8667, _8668, _8669, _8670, _8671 };\n        float3 param_14 = fa_indirect_diffuse(param_11, _564, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap);\n        float3 lit = ambient(param_12, param_13, param_14, _564, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        int _8235 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _8235; ln++)\n        {\n            int param_15 = ln;\n            int _8248 = fa_cl_light(param_15, _564, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_16 = _8248;\n            if (fa_baked_keep(param_16, _564, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_17 = _8248;\n            float3 param_18 = in.fa_world_pos;\n            float3 param_19 = _8607;\n            LightSample _8264 = fa_light_shadowed(param_17, param_18, param_19, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _564, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2248, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            SurfaceInput param_20 = SurfaceInput{ in.fa_world_pos, _8607, in.fa_world_tangent, _8128, in.fa_vertex_color, _8156, short(gl_FrontFacing) };\n            Surface param_21 = Surface{ _8646, _8647, _8648, _8649, _8650, _8651, _8652, _8653, _8654, _8655, _8656, _8657, _8658, _8659, _8660, _8661, _8662, _8663, _8664, _8665, _8666, _8667, _8668, _8669, _8670, _8671 };\n            LightSample param_22 = _8264;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    float3 _8279 = result;\n    float3 _8280 = _8279 + _8652;\n    result = _8280;\n    float3 param_23 = _8280;\n    float3 param_24 = in.fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24, _2248);\n    bool _8289 = _564.fa_fog.w > 0.0;\n    bool _8296;\n    if (!_8289)\n    {\n        _8296 = _564.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _8296 = _8289;\n    }\n    if (_8296)\n    {\n        bool _8312;\n        if (_8135)\n        {\n            _8312 = gl_FragCoord.x >= _564.fa_stereo_px.x;\n        }\n        else\n        {\n            _8312 = _8135;\n        }\n        float4 _8313;\n        if (_8312)\n        {\n            _8313 = _564.fa_camera_pos_r;\n        }\n        else\n        {\n            _8313 = _564.fa_camera_pos;\n        }\n        float3 _8323 = in.fa_world_pos - _8313.xyz;\n        float _8329 = dot(_8323, _564.fa_fog_c.xyz);\n        bool _8333 = _564.fa_fog_c.w > 0.5;\n        float _8334;\n        if (_8333)\n        {\n            _8334 = _8329;\n        }\n        else\n        {\n            _8334 = length(_8323);\n        }\n        float _8346 = _8334 - _564.fa_fog_b.x;\n        if (_8346 > 0.0)\n        {\n            float _8355 = _564.fa_fog.w * _8346;\n            float tau = _8355 * _8355;\n            if (_564.fa_fog_b.y > 0.0)\n            {\n                float _8371;\n                if (_8333)\n                {\n                    _8371 = in.fa_world_pos.y - (_564.fa_fog_c.y * _8329);\n                }\n                else\n                {\n                    bool _8391;\n                    if (_8135)\n                    {\n                        _8391 = gl_FragCoord.x >= _564.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _8391 = _8135;\n                    }\n                    float4 _8392;\n                    if (_8391)\n                    {\n                        _8392 = _564.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _8392 = _564.fa_camera_pos;\n                    }\n                    _8371 = _8392.y;\n                }\n                float _8411 = mix(_8371, in.fa_world_pos.y, fast::clamp(_564.fa_fog_b.x / _8334, 0.0, 1.0));\n                float _8415 = in.fa_world_pos.y - _8411;\n                float _8420 = _8411 - _564.fa_fog_b.z;\n                float _8425 = in.fa_world_pos.y - _564.fa_fog_b.z;\n                bool _8428 = _8420 <= 0.0;\n                bool _8429 = !_8428;\n                bool _8435;\n                if (_8429)\n                {\n                    _8435 = _564.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8435 = _8428;\n                }\n                float _8436;\n                if (_8435)\n                {\n                    _8436 = _564.fa_fog_b.y;\n                }\n                else\n                {\n                    _8436 = _564.fa_fog_b.y * exp(-fast::min(_564.fa_fog_b.w * _8420, 80.0));\n                }\n                bool _8463;\n                if (_8429)\n                {\n                    _8463 = _564.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8463 = _8428;\n                }\n                float _8464;\n                if (_8463)\n                {\n                    _8464 = _564.fa_fog_b.y * _8420;\n                }\n                else\n                {\n                    _8464 = (_564.fa_fog_b.y * (1.0 - exp(-fast::min(_564.fa_fog_b.w * _8420, 80.0)))) / _564.fa_fog_b.w;\n                }\n                bool _8489 = _8425 <= 0.0;\n                bool _8496;\n                if (!_8489)\n                {\n                    _8496 = _564.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8496 = _8489;\n                }\n                float _8497;\n                if (_8496)\n                {\n                    _8497 = _564.fa_fog_b.y * _8425;\n                }\n                else\n                {\n                    _8497 = (_564.fa_fog_b.y * (1.0 - exp(-fast::min(_564.fa_fog_b.w * _8425, 80.0)))) / _564.fa_fog_b.w;\n                }\n                float _8524;\n                if (abs(_8415) < 0.001000000047497451305389404296875)\n                {\n                    _8524 = _8436;\n                }\n                else\n                {\n                    _8524 = (_8497 - _8464) / _8415;\n                }\n                tau += (_8346 * fast::max(_8524, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_564.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_8334 - _564.fa_retro_b.x) / fast::max(_564.fa_retro_b.y - _564.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _564.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_564.fa_retro.x > 0.0)\n    {\n        float3 param_25 = result;\n        float3 _8594 = fa_retro_depth(param_25, _564, gl_FragCoord);\n        result = _8594;\n    }\n    out.fa_frag_color = float4(result, _8647);\n    return out;\n}\n\n",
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
            "inst_name": "_564",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2248",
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
            "inst_name": "_564",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2248",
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
            "inst_name": "_564",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2248",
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
            "inst_name": "_564",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2248",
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
