{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "5c318d801aa107855a5d20a6b3635804b50d78bb15df7b3f4dcccb4f9458d420",
  "slang": "metal_macos",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _57)\n{\n    bool _66 = _57.fa_retro.x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57.fa_retro.x * _57.fa_retro.y, _57.fa_retro.x) * 0.5;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / float2(_91)) * _87) + float2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _57)\n{\n    float2 _115;\n    if (_57.fa_retro.z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread uint& gl_InstanceIndex, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57);\n    float3 _476 = _278.world_pos;\n    fa_world_pos = _476;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    bool _304 = _57.fa_stereo.x > 0.5;\n    int _305;\n    if (_304)\n    {\n        _305 = int(gl_InstanceIndex) & 1;\n    }\n    else\n    {\n        _305 = 0;\n    }\n    bool _316 = _305 == 1;\n    float4x4 _317;\n    if (_316)\n    {\n        _317 = _57.fa_view_proj_r;\n    }\n    else\n    {\n        _317 = _57.fa_view_proj;\n    }\n    float4 _329 = _317 * float4(_476, 1.0);\n    float4 clip = _329;\n    float4 param_6 = _329;\n    float4 _332 = fa_retro_snap(param_6, _57);\n    clip = _332;\n    float2 param_7 = _278.uv;\n    float4 param_8 = _332;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _57);\n    float inside = 1.0;\n    if (_304)\n    {\n        float _350 = _316 ? 1.0 : (-1.0);\n        float4 _481 = clip;\n        inside = _481.w + (_350 * _481.x);\n        _481.x = (0.5 * _481.x) + ((0.5 * _350) * _481.w);\n        clip = _481;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _57 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, gl_InstanceIndex, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct fa_material\n{\n    float4 glow;\n};\n\nconstant spvUnsafeArray<float, 63> _5021 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _714, thread float4& gl_FragCoord)\n{\n    float2 _8221;\n    if (_714.fa_retro_b.z > 0.5)\n    {\n        _8221 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8221 = uv;\n    }\n    return _8221;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1675 = _714.fa_cl_info.x < 0.0;\n    bool _1682;\n    if (!_1675)\n    {\n        _1682 = _714.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1682 = _1675;\n    }\n    bool _1690;\n    if (!_1682)\n    {\n        _1690 = _714.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1690 = _1682;\n    }\n    bool _1697;\n    if (!_1690)\n    {\n        _1697 = _714.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1697 = _1690;\n    }\n    bool _1704;\n    if (!_1697)\n    {\n        _1704 = _714.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1704 = _1697;\n    }\n    if (_1704)\n    {\n        return float4(0.0);\n    }\n    float4 _1714 = float4(world_pos, 1.0);\n    float _1720 = dot(_714.fa_cl_vpw, _1714);\n    if (!(_1720 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1742 = float2(dot(_714.fa_cl_vpx, _1714), dot(_714.fa_cl_vpy, _1714)) / float2(_1720);\n    int _1746 = int(_714.fa_cl_grid.x);\n    int _1750 = int(_714.fa_cl_grid.y);\n    int param = (int(_714.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_714.fa_cl_fwd.xyz, world_pos) + _714.fa_cl_fwd.w, _714.fa_cl_grid.w) / _714.fa_cl_grid.w) * _714.fa_cl_grid.z)), 0, int(_714.fa_cl_info.y) - 1) * _1750) + clamp(int(floor(((_1742.y * 0.5) + 0.5) * _714.fa_cl_grid.y)), 0, _1750 - 1)) * _1746)) + clamp(int(floor(((_1742.x * 0.5) + 0.5) * _714.fa_cl_grid.x)), 0, _1746 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1826 = fa_cluster_texel(param, _714, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1826.x), int(_1826.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6967 = dot(_714.fa_ct_fwd.xyz, world_pos) + _714.fa_ct_fwd.w;\n    float _6970 = fwidth(_6967);\n    bool _6973 = _714.fa_ct_b.y > 0.5;\n    bool _6980;\n    if (!_6973)\n    {\n        _6980 = _714.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6980 = _6973;\n    }\n    if (_6980)\n    {\n        fa_rt_slope = fast::min(1.5 * _6970, 0.100000001490116119384765625 * _6967);\n    }\n    fa_cl_ndir = int(_714.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6996 = fa_cluster_lookup(param, _714, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6996.x;\n    fa_cl_local = _6996.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8205 = fa_linear_to_srgb(param);\n        c = _8205;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8213 = fa_srgb_to_linear(param_1);\n            c = _8213;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _597;\n    if (bool(i.front_facing))\n    {\n        _597 = i.world_normal;\n    }\n    else\n    {\n        _597 = -i.world_normal;\n    }\n    float3 _621 = fast::normalize(i.world_tangent.xyz - (_597 * dot(_597, i.world_tangent.xyz)));\n    float3 _648 = fast::normalize(((_621 * m.x) + ((cross(_597, _621) * i.world_tangent.w) * m.y)) + (_597 * m.z));\n    float3 _651;\n    if (bool(i.front_facing))\n    {\n        _651 = _648;\n    }\n    else\n    {\n        _651 = -_648;\n    }\n    return _651;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _714, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_714.fa_env_horizon.w));\n    float param = _714.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8367 = fa_tex_fix(param_2, param_3);\n    float4 _11783 = base_t;\n    _11783.x = _8367.x;\n    _11783.y = _8367.y;\n    _11783.z = _8367.z;\n    base_t = _11783;\n    float4 _8381 = (_11783 * _714.fa_base_color) * i.vertex_color;\n    float3 _11509 = i.world_normal;\n    float2 _11532 = float2(0.0);\n    if (_714.fa_maps.z > 0.5)\n    {\n        float param_4 = _714.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_714.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8416 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8416 * 2.0) - float3(1.0);\n        bool _8423 = _714.fa_layers_f.w > 0.5;\n        bool _8430;\n        if (_8423)\n        {\n            _8430 = _714.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8430 = _8423;\n        }\n        if (_8430)\n        {\n            _11532 = m.xy;\n        }\n        else\n        {\n            float3 _8439 = m;\n            float2 _8441 = _8439.xy * _714.fa_maps.x;\n            float3 _11791 = _8439;\n            _11791.x = _8441.x;\n            _11791.y = _8441.y;\n            m = _11791;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11791;\n            _11509 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_714.fa_env_horizon.w));\n    float param_10 = _714.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8471 = fa_tex_fix(param_12, param_13);\n    float4 _11794 = mrt;\n    _11794.x = _8471.x;\n    _11794.y = _8471.y;\n    _11794.z = _8471.z;\n    mrt = _11794;\n    float4 _8501 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_714.fa_env_horizon.w));\n    float param_14 = _714.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8501.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8512 = fa_tex_fix(param_16, param_17);\n    float param_18 = _714.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_714.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8544 = fa_tex_fix(param_20, param_21);\n    float _11514 = _714.fa_layers_a.x;\n    float _11515 = _714.fa_layers_a.y;\n    float _11518 = _714.fa_layers_a.z;\n    float _11517 = _714.fa_layers_b.w;\n    float _11520 = _714.fa_layers_c.x;\n    if (_714.fa_layers_c.z > 0.5)\n    {\n        if (mod(_714.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11514 *= _8512.y;\n            _11515 *= _8512.z;\n            _11517 *= _8501.w;\n        }\n        if (_714.fa_layers_c.z > 1.5)\n        {\n            _11518 *= mrt.x;\n            _11520 *= mrt.w;\n        }\n    }\n    return Surface{ _8381.xyz, _8381.w, _11509, fast::clamp(_714.fa_pbr.x * _8471.z, 0.0, 1.0), fast::clamp(_714.fa_pbr.y * _8471.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_714.fa_maps.y * (_8512.x - 1.0)), _714.fa_emissive.xyz + (_714.fa_model_emissive.xyz * _8544), _11514, _11515, _714.fa_layers_b.xyz, _11517, _11518, _714.fa_layers_a.w, _11520, _714.fa_layers_c.y, _714.fa_layers_d.xyz, _714.fa_tr_a.x, _714.fa_tr_a.y, _714.fa_tr_b.xyz, _714.fa_tr_a.z, _714.fa_layers_e.x, _714.fa_layers_e.y, _714.fa_layers_e.z, _714.fa_layers_f.xyz, _714.fa_layers_e.w, _11532 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, constant fa_material& _8158)\n{\n    s.emission += (_8158.glow.xyz * _8158.glow.w);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1906 = rect.zw - rect.xy;\n    float2 _1910 = _1906 * atlas;\n    float2 _1914 = ddx * _1910;\n    float2 _1918 = ddy * _1910;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1906)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1914, _1914), dot(_1918, _1918)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1951 = _714.fa_counts.y < 0.5;\n    bool _1958;\n    if (!_1951)\n    {\n        _1958 = _714.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1958 = _1951;\n    }\n    if (_1958)\n    {\n        return;\n    }\n    float3 _1964 = dfdx(world_pos);\n    float3 _1967 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1971 = fa_cluster_texel(param, _714, fa_light_tex, fa_shadow_smp);\n    int _1975 = int(_1971.w);\n    if (_1975 < 1)\n    {\n        return;\n    }\n    int _1985 = int(_714.fa_counts.y + 0.5);\n    int param_1 = _1985;\n    float4 _1989 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1992 = _1989.yz;\n    int _1996 = int(_1989.w);\n    int param_2 = _1985 + 1;\n    float4 _2001 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2002 = _2001.x;\n    int _2008 = int(_714.fa_counts.w + 0.5) - 1;\n    int _2012 = int(_1971.z);\n    float3 _2277;\n    for (int k = 0; k < _1975; k++)\n    {\n        int _2025 = _2012 + k;\n        int param_3 = _1996 + (_2025 >> 2);\n        int _2042 = (_1985 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2025 & 3]) * 7);\n        int param_4 = _2042 + 6;\n        float4 _2047 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2047.w + 0.5) >> _2008) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2042;\n        float4 _2062 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2042 + 1;\n        float4 _2067 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2042 + 2;\n        float4 _2072 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2075 = _2062.xyz;\n        float _2080 = dot(_2075, world_pos) + _2062.w;\n        float3 _2082 = _2067.xyz;\n        float _2087 = dot(_2082, world_pos) + _2067.w;\n        float3 _2089 = _2072.xyz;\n        float _2094 = dot(_2089, world_pos) + _2072.w;\n        bool _2099 = abs(_2080) > 0.5;\n        bool _2107;\n        if (!_2099)\n        {\n            _2107 = abs(_2087) > 0.5;\n        }\n        else\n        {\n            _2107 = _2099;\n        }\n        bool _2115;\n        if (!_2107)\n        {\n            _2115 = abs(_2094) > 0.5;\n        }\n        else\n        {\n            _2115 = _2107;\n        }\n        if (_2115)\n        {\n            continue;\n        }\n        float _2130 = fast::clamp(dot(geo_normal, fast::normalize(_2089)) * _2047.z, 0.0, 1.0);\n        if (_2130 <= 0.0)\n        {\n            continue;\n        }\n        float _2150 = (fast::clamp((0.5 - abs(_2094)) * 10.0, 0.0, 1.0) * _2130) * _2047.x;\n        float2 _2158 = float2(_2080 + 0.5, 0.5 - _2087);\n        float2 _2168 = float2(dot(_2075, _1964), dot(_2082, _1964));\n        float2 _2178 = float2(dot(_2075, _1967), dot(_2082, _1967));\n        int param_8 = _2042 + 5;\n        float4 _2183 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2042 + 3;\n        float4 _2188 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2042 + 4;\n        float4 _2193 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2183.xyz;\n        bool _2203 = _2188.z > _2188.x;\n        if (_2203)\n        {\n            float4 param_11 = _2188;\n            float2 param_12 = _2158;\n            float2 param_13 = _1992;\n            float2 param_14 = _2168;\n            float2 param_15 = _2178;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2002 > 0.5) && (_2002 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2229 = fa_dc_to_linear(param_16);\n                float4 _11610 = tx;\n                _11610.x = _2229.x;\n                _11610.y = _2229.y;\n                _11610.z = _2229.z;\n                tx = _11610;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2150 * tex_a) * _2183.w, 0.0, 1.0)));\n        if (_2193.z > _2193.x)\n        {\n            float4 param_17 = _2193;\n            float2 param_18 = _2158;\n            float2 param_19 = _1992;\n            float2 param_20 = _2168;\n            float2 param_21 = _2178;\n            float4 _2273 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2002 > 1.5)\n            {\n                float3 param_22 = _2273.xyz;\n                float3 _2283 = fa_dc_to_srgb(param_22);\n                _2277 = _2283;\n            }\n            else\n            {\n                _2277 = _2273.xyz;\n            }\n            float3 _2292 = (_2277 * 2.0) - float3(1.0);\n            float2 _2297 = _2292.xy * _2047.y;\n            float3 _2319 = (fast::normalize(_2075) * _2297.x) + (fast::normalize(_2082) * _2297.y);\n            float3 _2322 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2322, fast::normalize((_2322 * fast::max(_2292.z, 0.0500000007450580596923828125)) + (_2319 - (_2322 * dot(_2322, _2319)))), float3(fast::clamp(_2150 * (_2203 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8873 = ix < org.x;\n    bool _8882;\n    if (!_8873)\n    {\n        _8882 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8882 = _8873;\n    }\n    bool _8890;\n    if (!_8882)\n    {\n        _8890 = iz < org.y;\n    }\n    else\n    {\n        _8890 = _8882;\n    }\n    bool _8899;\n    if (!_8890)\n    {\n        _8899 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8899 = _8890;\n    }\n    if (_8899)\n    {\n        return 0.0;\n    }\n    int _8909 = ((ix & 31) * 32) + (iz & 31);\n    int _8914 = base + (_8909 >> 2);\n    float4 _8925 = fa_light_tex.read(uint2(int2(_8914 & 1023, _8914 >> 10)), 0);\n    int _8928 = _8909 & 3;\n    float _8932;\n    if (_8928 == 0)\n    {\n        _8932 = _8925.x;\n    }\n    else\n    {\n        float _8940;\n        if (_8928 == 1)\n        {\n            _8940 = _8925.y;\n        }\n        else\n        {\n            float _8948;\n            if (_8928 == 2)\n            {\n                _8948 = _8925.z;\n            }\n            else\n            {\n                _8948 = _8925.w;\n            }\n            _8940 = _8948;\n        }\n        _8932 = _8940;\n    }\n    return float(y < (_8932 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_714.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8978 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8983 = _8978.xz - float2(0.5);\n    float2 _8986 = floor(_8983);\n    float2 _8990 = _8983 - _8986;\n    int _8994 = int(_8986.x);\n    int _8998 = int(_8986.y);\n    int _9002 = int(_714.fa_weather3.x);\n    int2 _9010 = int2(int(_714.fa_weather3.y), int(_714.fa_weather3.z));\n    int param = _8994;\n    int param_1 = _8998;\n    float _9018 = _8978.y;\n    float param_2 = _9018;\n    int param_3 = _9002;\n    int2 param_4 = _9010;\n    int _9026 = _8994 + 1;\n    int param_5 = _9026;\n    int param_6 = _8998;\n    float param_7 = _9018;\n    int param_8 = _9002;\n    int2 param_9 = _9010;\n    int _9040 = _8998 + 1;\n    int param_10 = _8994;\n    int param_11 = _9040;\n    float param_12 = _9018;\n    int param_13 = _9002;\n    int2 param_14 = _9010;\n    int param_15 = _9026;\n    int param_16 = _9040;\n    float param_17 = _9018;\n    int param_18 = _9002;\n    int2 param_19 = _9010;\n    float _9070 = _8990.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _9070), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _9070), _8990.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _714)\n{\n    return _714.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8660 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8670 = _8660 + float3(dot(_8660, _8660.yzx + float3(33.3300018310546875)));\n    return fract((_8670.x + _8670.y) * _8670.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8684 = floor(p);\n    float2 _8687 = fract(p);\n    float2 _8695 = (_8687 * _8687) * (float2(3.0) - (_8687 * 2.0));\n    float2 _8700 = mod(_8684, float2(period));\n    float2 _8707 = mod(_8684 + float2(1.0), float2(period));\n    float2 param = _8700;\n    float2 param_1 = float2(_8707.x, _8700.y);\n    float _8719 = _8695.x;\n    float2 param_2 = float2(_8700.x, _8707.y);\n    float2 param_3 = _8707;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8719), mix(fa_hash21(param_2), fa_hash21(param_3), _8719), _8695.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _714)\n{\n    float _8762 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8762 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8770 = xz * 3.0;\n    float2 _8776 = mod(floor(_8770), float2(3840.0));\n    float2 param = _8776 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8794 = fract(_8770) - float2(0.5);\n    float2 param_1 = _8776 + float2(3.0);\n    float2 param_2 = _8776 + float2(29.0);\n    float2 _8812 = _8794 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8776 + float2(17.0);\n    float _8824 = fract((_714.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8827 = length(_8812);\n    float _8832 = _8827 - (_8824 * 0.3499999940395355224609375);\n    return (_8812 / float2(fast::max(_8827, 9.9999997473787516355514526367188e-05))) * ((sin(_8832 * 70.0) * (((1.0 - _8824) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8832)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8794.x), abs(_8794.y))))) * _8762);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9086 = fast::clamp(_714.fa_weather.x, 0.0, 1.0);\n    float wet = _9086;\n    float _9090 = fast::clamp(_714.fa_weather.y, 0.0, 1.0);\n    float snow = _9090;\n    float _9094 = fast::clamp(_714.fa_weather.w, 0.0, 1.0);\n    float pud = _9094;\n    if (((_9086 <= 0.0) && (_9090 <= 0.0)) && (_9094 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9112 = 1.0 - fa_shelter(param, _714, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9114 = wet;\n    float _9115 = _9114 * _9112;\n    wet = _9115;\n    float _9117 = snow;\n    float _9118 = _9117 * _9112;\n    snow = _9118;\n    float _9120 = pud;\n    float _9121 = _9120 * _9112;\n    pud = _9121;\n    if (((_9115 <= 0.0) && (_9118 <= 0.0)) && (_9121 <= 0.0))\n    {\n        return;\n    }\n    float3 _9136 = s.normal;\n    float _9140 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9136).y);\n    float _9143 = s.metallic;\n    float _9145 = 1.0 - fast::clamp(_9143, 0.0, 1.0);\n    float _9149 = 1.0 - _9140;\n    float _9150 = wet * _9149;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9150) * _9145));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9150);\n    float _9173 = (0.300000011920928955078125 * _9150) * _9145;\n    if (_9173 > s.clearcoat)\n    {\n        s.clearcoat = _9173;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9186;\n    if (pud > 0.0)\n    {\n        _9186 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9186 = 0.0;\n    }\n    if (_9186 > 0.0)\n    {\n        float2 _9204 = fa_world_pos.xz + fa_weather_origin(_714);\n        float2 param_1 = _9204 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9204 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9237 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9186) * _9149;\n        if (_9237 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9237));\n            float _9252 = fast::clamp(_714.fa_weather2.x, 0.0, 1.0);\n            if (_9252 > 0.0)\n            {\n                float2 param_5 = _9204;\n                float param_6 = _9252;\n                float param_7 = fa_footprint;\n                float2 _9264 = fa_ripples(param_5, param_6, param_7, _714);\n                n += (float3(_9264.x, 0.0, _9264.y) * _9237);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9237));\n            s.metallic *= (1.0 - _9237);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9237);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9237);\n            s.clearcoat = fast::max(s.clearcoat, _9237);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_714.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9140 * 0.949999988079071044921875));\n    s.metallic *= _9149;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9140);\n    s.clearcoat *= _9149;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4946 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4954 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4957 = int(_4946);\n    int _4960 = int(_4954);\n    float _4970 = _4954 - float(_4960);\n    int _5025 = (_4957 * 9) + _4960;\n    int _5045 = ((_4957 + 1) * 9) + _4960;\n    return mix(mix(_5021[_5025], _5021[_5025 + 1], _4970), mix(_5021[_5045], _5021[_5045 + 1], _4970), _4946 - float(_4957));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11418 = false;\n    float _11419 = 1.0;\n    float _11420 = 1.0;\n    float _11421 = 1.0;\n    float _11422 = 0.0;\n    float _11423 = 0.0;\n    float _11424 = 0.0;\n    float _11425 = 0.0;\n    float _11427 = 1.0;\n    bool _11428 = false;\n    float3 _11429 = float3(0.0);\n    float _11430 = 1.0;\n    float _11431 = 1.0;\n    float _11432 = 1.0;\n    float _11433 = 0.0;\n    float _11434 = 0.0;\n    float3 _11435 = float3(1.0, 0.0, 0.0);\n    float3 _11436 = float3(0.0, 0.0, 1.0);\n    float _11437 = 1.0;\n    float _11438 = 1.0;\n    bool _11439 = false;\n    float _11440 = 0.0;\n    float3 _11441 = float3(1.0, 0.0, 0.0);\n    float _11442 = 0.0;\n    float _11443 = 0.0;\n    float3 _11444 = float3(1.0);\n    float _11445 = 0.0;\n    float _5105 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5109 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5114 = (_5105 != 1.0) || (_5109 != 1.5);\n    bool _5123;\n    if (!_5114)\n    {\n        _5123 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5123 = _5114;\n    }\n    if (_5123)\n    {\n        float _5131 = (_5109 - 1.0) / (_5109 + 1.0);\n        f0 = mix(fast::min(float3(_5131 * _5131) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5105, s.albedo, float3(metallic));\n        _11419 = mix(_5105, 1.0, metallic);\n        _11418 = true;\n    }\n    float _5158 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5158 > 0.0)\n    {\n        float _5166 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11422 = _5158;\n        _11423 = _5166;\n        float _5173 = _5166 * _5166;\n        _11424 = _5173;\n        _11425 = _5173 * _5173;\n        float _5185 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11427 = _5185;\n        _11420 = 1.0 - (_5158 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5185, 0.0, 1.0), 5.0))));\n        _11418 = true;\n    }\n    float3 _5204 = fast::max(s.sheen_color, float3(0.0));\n    float _5213 = fast::max(_5204.x, fast::max(_5204.y, _5204.z));\n    if (_5213 > 0.0)\n    {\n        float _5221 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11428 = true;\n        _11429 = _5204;\n        _11430 = _5221;\n        _11431 = _5221 * _5221;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5221;\n        float _5238 = fa_sheen_albedo(param, param_1);\n        _11433 = _5238;\n        _11432 = 1.0 - fast::min(_5213 * _5238, 1.0);\n        _11418 = true;\n    }\n    _11421 = _11420 * _11432;\n    float _5257 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5257 != 0.0)\n    {\n        float3 _5272 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5272;\n        if (dot(_5272, _5272) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5288 = t;\n        float3 _5289 = fast::normalize(_5288);\n        t = _5289;\n        float3 _5314 = fast::normalize((_5289 * cos(s.anisotropy_rotation)) + ((cross(n, _5289) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11435 = _5314;\n        _11436 = cross(n, _5314);\n        float _5324 = roughness * roughness;\n        float _5330 = mix(_5324, 1.0, _5257 * _5257);\n        bool _5332 = _5257 > 0.0;\n        _11437 = _5332 ? _5330 : _5324;\n        _11438 = _5332 ? _5324 : _5330;\n        _11434 = _5257;\n        _11418 = true;\n    }\n    float _5349 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5349 > 0.0)\n    {\n        float3 _5364 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5364;\n        if (dot(_5364, _5364) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5379 = t_1;\n        float3 _5380 = fast::normalize(_5379);\n        t_1 = _5380;\n        float3 _5389 = cross(n, _5380) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11441 = fast::normalize((t_1 * s.hair_flow.x) + (_5389 * s.hair_flow.y));\n        }\n        else\n        {\n            _11441 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5389 * sin(s.anisotropy_rotation)));\n        }\n        _11439 = true;\n        _11440 = _5349;\n        _11442 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11443 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11444 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11445 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5349;\n        _11418 = true;\n    }\n    return FaLayers{ short(_11418), _11419, _11420, _11421, _11422, _11423, _11424, _11425, i.world_normal, _11427, short(_11428), _11429, _11430, _11431, _11432, _11433, _11434, _11435, _11436, _11437, _11438, short(_11439), _11440, _11441, _11442, _11443, _11444, _11445 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _714, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_714.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4101 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4101;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _714)\n{\n    return 1.0 + (3.0 * fast::clamp(_714.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _714, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4757 = (1.0 - _714.fa_rpa_tile.w) - _714.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4762 = _714.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4757 > 0.0005000000237487256526947021484375)\n    {\n        if (_4762)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _714.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _714, fa_env_smp, fa_probe_atlas) * _4757;\n            }\n        }\n        else\n        {\n            amb = _714.fa_ambient.xyz * _4757;\n        }\n    }\n    bool _4813 = _714.fa_rpa_tile.w > 0.0;\n    if (_4813)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _714.fa_rpa_tile.xy;\n            float param_4 = _714.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _714, fa_env_smp, fa_probe_atlas) * _714.fa_rpa_tile.w);\n        }\n    }\n    bool _4844 = _714.fa_rpb_tile.w > 0.0;\n    if (_4844)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _714.fa_rpb_tile.xy;\n            float param_7 = _714.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _714, fa_env_smp, fa_probe_atlas) * _714.fa_rpb_tile.w);\n        }\n    }\n    if ((_4762 || _4813) || _4844)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_714);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4121 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4124 = _4121.x;\n    float _4126 = _4121.z;\n    float2 e = float2(_4124, _4126);\n    if (_4121.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4126)) * ((_4124 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4124)) * ((_4126 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9353 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9358 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9363 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9368 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9371 = _9368.z < 0.5;\n    bool _9379;\n    if (!_9371)\n    {\n        _9379 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9379 = _9371;\n    }\n    if (_9379)\n    {\n        return float3(0.0);\n    }\n    float _9386 = fast::max(_9353.w, 9.9999997473787516355514526367188e-05);\n    float3 _9389 = _9358.xyz;\n    float3 _9393 = _9353.xyz;\n    float3 _9397 = (fa_world_pos - _9393) / float3(_9386);\n    float3 _9406 = fast::min(_9397 + float3(0.5), (_9389 - float3(0.5)) - _9397);\n    float _9415 = fast::min(_9406.x, fast::min(_9406.y, _9406.z));\n    if (!(_9415 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9430 = _9389 - float3(1.0);\n    float3 _9431 = fast::clamp(_9397, float3(0.0), _9430);\n    float3 _9439 = fast::min(floor(_9431), fast::max(_9389 - float3(2.0), float3(0.0)));\n    float3 _9443 = _9431 - _9439;\n    float3 _9454 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9386));\n    int _9459 = int(_9363.y + 0.5);\n    float _9464 = 0.3257350027561187744140625 * n.y;\n    float _9468 = 0.3257350027561187744140625 * n.z;\n    float _9472 = 0.3257350027561187744140625 * n.x;\n    float _9479 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9486 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9495 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9502 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9515 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9522 = 8 + int(_9368.w);\n    float _9549;\n    float _9562;\n    float _9576;\n    for (int k = 0; k < _9522; k++)\n    {\n        float _9535 = float(k & 1);\n        float _9539 = float((k >> 1) & 1);\n        float _9543 = float((k >> 2) & 1);\n        if (_9535 > 0.5)\n        {\n            _9549 = _9443.x;\n        }\n        else\n        {\n            _9549 = 1.0 - _9443.x;\n        }\n        if (_9539 > 0.5)\n        {\n            _9562 = _9443.y;\n        }\n        else\n        {\n            _9562 = 1.0 - _9443.y;\n        }\n        if (_9543 > 0.5)\n        {\n            _9576 = _9443.z;\n        }\n        else\n        {\n            _9576 = 1.0 - _9443.z;\n        }\n        float _9586 = (_9549 * _9562) * _9576;\n        if (!(_9586 > 0.0))\n        {\n            continue;\n        }\n        float3 _9599 = fast::min(_9439 + float3(_9535, _9539, _9543), _9430);\n        int _9619 = int(((_9363.x + _9599.x) + (_9358.x * (_9599.y + (_9358.y * _9599.z)))) + 0.5);\n        float2 _9634 = float2(float(_9619 % _9459) * 10.0, 1024.0 + (float(_9619 / _9459) * 11.0));\n        float2 param_4 = _9634 + float2(9.5, 10.5);\n        float4 _9642 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9645 = _9642.y < 0.5;\n        bool _9654;\n        if (!_9645)\n        {\n            _9654 = _9642.x > _9368.y;\n        }\n        else\n        {\n            _9654 = _9645;\n        }\n        if (_9654)\n        {\n            continue;\n        }\n        float3 _9666 = _9454 - (_9393 + (_9599 * _9386));\n        float _9669 = length(_9666);\n        float3 _9675 = _9666 / float3(fast::max(_9669, 9.9999997473787516355514526367188e-05));\n        float _9685 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9675, n) + 1.0) * 0.5);\n        float w = _9586 * (_9685 * _9685);\n        float3 param_5 = _9675;\n        float2 param_6 = (_9634 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9704 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9711 = _9669 / fast::max(_9363.z, 9.9999997473787516355514526367188e-05);\n        float _9714 = _9704.x;\n        if (_9711 > _9714)\n        {\n            float _9727 = fast::max(_9704.y - (_9714 * _9714), 0.0);\n            float _9732 = _9711 - _9714;\n            float _9741 = _9727 / fast::max(_9727 + (_9732 * _9732), 9.9999999600419720025001879548654e-13);\n            w *= ((_9741 * _9741) * _9741);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9634 + float2(0.5, 10.5);\n        float2 param_8 = _9634 + float2(1.5, 10.5);\n        float2 param_9 = _9634 + float2(2.5, 10.5);\n        float2 param_10 = _9634 + float2(3.5, 10.5);\n        float2 param_11 = _9634 + float2(4.5, 10.5);\n        float2 param_12 = _9634 + float2(5.5, 10.5);\n        float2 param_13 = _9634 + float2(6.5, 10.5);\n        float2 param_14 = _9634 + float2(7.5, 10.5);\n        float2 param_15 = _9634 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9464)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9468)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9472)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9479)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9486)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9495)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9502)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9515)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9415 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9865;\n    if (_714.fa_gi.z > 0.5)\n    {\n        _9865 = _9368.x;\n    }\n    else\n    {\n        _9865 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9363.w * _9865);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _9886 = _714.fa_stereo_px.x > 0.0;\n    bool _9894;\n    if (_9886)\n    {\n        _9894 = gl_FragCoord.x >= _714.fa_stereo_px.x;\n    }\n    else\n    {\n        _9894 = _9886;\n    }\n    float4 _9895;\n    if (_9894)\n    {\n        _9895 = _714.fa_camera_pos_r;\n    }\n    else\n    {\n        _9895 = _714.fa_camera_pos;\n    }\n    float3 _9907 = fast::normalize(_9895.xyz - fa_world_pos);\n    int _9912 = int(_714.fa_gi.x + 0.5);\n    int _9917 = int(_714.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9917) && (k < 8); k++)\n    {\n        int param = _9912 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9907;\n        float3 _9942 = fa_gi_grid(param, param_1, param_2, param_3, _714, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9947 = param_3 * left;\n        acc += (_9942 * _9947);\n        left -= _9947;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_714.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9976 = fa_gi_light(param, param_1, _714, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9976;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _714, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_714.fa_gi_px.x > 0.5)\n    {\n        float4 _10018 = float4(fa_world_pos, 1.0);\n        float2 _10037 = float2(dot(_714.fa_ct_vpx, _10018), dot(_714.fa_ct_vpy, _10018)) / float2(fast::max(dot(_714.fa_ct_vpw, _10018), 9.9999997473787516355514526367188e-05));\n        float _10046;\n        if (_714.fa_ct_a.y > 0.5)\n        {\n            _10046 = (_10037.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10046 = 0.5 - (_10037.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_10037.x * 0.5) + 0.5, _10046) * _714.fa_ct_a.zw), int2(0), int2(_714.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_714.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _714.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _714, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_714.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _714, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_714.fa_cl_info.x) + int(_714.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _714, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _714)\n{\n    return li * ((_714.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _714) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6937;\n    if (fa_lm.z > 0.5)\n    {\n        _6937 = 0.0;\n    }\n    else\n    {\n        _6937 = 1.0 - fast::clamp(_714.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6948 = _6937 < 1.0;\n    bool _6954;\n    if (_6948)\n    {\n        int param = li;\n        _6954 = fa_light_baked(param, _714, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6954 = _6948;\n    }\n    return _6954 ? _6937 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _714) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _714);\n    float3 _7169 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _7175;\n    if (fa_light_type(param_2, _714, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _7175 = fast::normalize(_7169);\n    }\n    else\n    {\n        _7175 = fast::normalize(_7169 - world_pos);\n    }\n    float3 _7190;\n    if (dot(gn, _7175) < 0.0)\n    {\n        _7190 = -gn;\n    }\n    else\n    {\n        _7190 = gn;\n    }\n    return _7190;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _901 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _914 = (c - (ru * hx)) - p;\n        float3 _920 = ru * (2.0 * hx);\n        float _926 = fast::max(dot(_920, _920), 9.9999999392252902907785028219223e-09);\n        float _930 = dot(_914, _920);\n        float t = fast::clamp((-_930) / _926, 0.0, 1.0);\n        if (_901)\n        {\n            float _945 = dot(r, _920);\n            float _951 = _926 - (_945 * _945);\n            if (abs(_951) > (9.9999997473787516355514526367188e-06 * _926))\n            {\n                t = fast::clamp(((dot(r, _914) * _945) - _930) / _951, 0.0, 1.0);\n            }\n        }\n        return (p + _914) + (_920 * t);\n    }\n    float3 q = p;\n    float _983 = dot(r, axis);\n    bool _991;\n    if (_901)\n    {\n        _991 = abs(_983) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _991 = _901;\n    }\n    if (_991)\n    {\n        float _1001 = dot(c - p, axis) / _983;\n        if (_1001 > 0.0)\n        {\n            q = p + (r * _1001);\n        }\n    }\n    float3 _1014 = q - c;\n    float2 xy = float2(dot(_1014, ru), dot(_1014, uu));\n    if (shape > 0.5)\n    {\n        float _1029 = length(xy);\n        if (_1029 > hx)\n        {\n            xy *= (hx / _1029);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _663 = abs(d);\n    float _665 = _663.x;\n    float _667 = _663.y;\n    bool _668 = _665 >= _667;\n    bool _676;\n    if (_668)\n    {\n        _676 = _665 >= _663.z;\n    }\n    else\n    {\n        _676 = _668;\n    }\n    int _677;\n    if (_676)\n    {\n        _677 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _691;\n        if (_667 >= _663.z)\n        {\n            _691 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _691 = (d.z > 0.0) ? 4 : 5;\n        }\n        _677 = _691;\n    }\n    return _677;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _821 = dot(d, right);\n    float _825 = dot(d, up);\n    float _836;\n    if (((_821 * _821) + (_825 * _825)) > 1.0000000133514319600180897396058e-10)\n    {\n        _836 = precise::atan2(_825, _821) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _836 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_836 - floor(_836)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1067 = fa_light_base(param, _714);\n    bool _1071 = _714.fa_ambient.w > 4.5;\n    int param_1 = _1067;\n    float4 _1075 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1067 + 1;\n    float4 _1080 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1083 = _1080.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1095 = _1071 && (_1083 > 2.5);\n    fa_light_is_area = _1095;\n    bool _1097 = _1083 < 0.5;\n    float3 l;\n    if (_1097)\n    {\n        l = fast::normalize(_1075.xyz);\n        if (_1071)\n        {\n            int param_3 = _1067 + 6;\n            float4 _1111 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1111.z > 0.5)\n            {\n                int param_4 = _1067 + 4;\n                float4 _1121 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1067 + 5;\n                float4 _1126 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1111.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1121.xyz) * _1121.w, (-dot(world_pos, _1126.xyz)) * _1126.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1156 = _1075.xyz;\n        float3 _1158 = _1156 - world_pos;\n        float3 to_light = _1158;\n        float _1161 = length(_1158);\n        float reach = _1161;\n        bool front = true;\n        if (_1095)\n        {\n            int param_8 = _1067 + 7;\n            reach = fast::max(_1161 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1067 + 4;\n            float4 _1185 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1067 + 5;\n            float4 _1190 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1067 + 6;\n            float4 _1195 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1196 = _1195.w;\n            int param_12 = _1067 + 2;\n            float3 _1203 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1205 = _1196 > 1.5;\n            bool _1213;\n            if (!_1205)\n            {\n                _1213 = dot(_1203, to_light) < 0.0;\n            }\n            else\n            {\n                _1213 = _1205;\n            }\n            front = _1213;\n            float3 r = float3(0.0);\n            bool _1220 = _714.fa_stereo_px.x > 0.0;\n            bool _1231;\n            if (_1220)\n            {\n                _1231 = gl_FragCoord.x >= _714.fa_stereo_px.x;\n            }\n            else\n            {\n                _1231 = _1220;\n            }\n            float4 _1232;\n            if (_1231)\n            {\n                _1232 = _714.fa_camera_pos_r;\n            }\n            else\n            {\n                _1232 = _714.fa_camera_pos;\n            }\n            float3 _1245 = _1232.xyz - world_pos;\n            bool _1249 = dot(n, n) > 0.5;\n            bool _1257;\n            if (_1249)\n            {\n                _1257 = dot(_1245, _1245) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1257 = _1249;\n            }\n            if (_1257)\n            {\n                r = reflect(-fast::normalize(_1245), fast::normalize(n));\n            }\n            float3 param_13 = _1156;\n            float3 param_14 = _1203;\n            float3 param_15 = _1185.xyz;\n            float3 param_16 = _1190.xyz;\n            float param_17 = _1185.w;\n            float param_18 = _1190.w;\n            float param_19 = _1196;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1293 = length(to_light);\n        dist = _1293;\n        l = to_light / float3(fast::max(_1293, 9.9999997473787516355514526367188e-05));\n        float _1307 = reach / fast::max(_1075.w, 0.001000000047497451305389404296875);\n        float _1313 = fast::clamp(1.0 - (_1307 * _1307), 0.0, 1.0);\n        float _1315;\n        if (front)\n        {\n            _1315 = _1313 * _1313;\n        }\n        else\n        {\n            _1315 = 0.0;\n        }\n        atten = _1315;\n        bool _1326 = _1083 < 2.5;\n        if ((_1083 > 1.5) && _1326)\n        {\n            int param_22 = _1067 + 2;\n            float4 _1334 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1344 = _1334.w;\n            int param_23 = _1067 + 3;\n            float4 _1349 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1350 = _1349.x;\n            float cos_inner = _1350;\n            if (_1350 > 1.5)\n            {\n                cos_inner = mix(_1344, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1344, cos_inner, dot(-l, fast::normalize(_1334.xyz)));\n        }\n        if (_1071 && (_1083 < 1.5))\n        {\n            int param_24 = _1067 + 6;\n            float4 _1374 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1374.z > 0.5)\n            {\n                float3 _1382 = -to_light;\n                int param_25 = _1067 + 4;\n                int param_26 = _1067 + 5;\n                float3 _1396 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1400 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1409 = float3(dot(_1382, _1396), dot(_1382, _1400), dot(_1382, cross(_1396, _1400)));\n                float3 param_27 = _1409;\n                int _1413 = fa_cube_face(param_27);\n                int param_28 = _1413;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1440 = float2(dot(_1409, cross(param_29, param_30)), dot(_1409, param_30)) / float2(fast::max(dot(_1409, param_29), 9.9999997473787516355514526367188e-05));\n                int _1444 = _1413 / 3;\n                float2 param_31 = _1374.xy + (float2(float(_1413 - (_1444 * 3)), float(_1444)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1440.x), 0.5 - (0.5 * _1440.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1067 + 7;\n            float4 _1474 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1474.z > 0.5)\n            {\n                int param_34 = _1067 + 2;\n                int param_35 = _1067 + 4;\n                int param_36 = _1067 + 5;\n                float2 param_37 = _1474.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1071 && _1326)\n            {\n                int param_42 = _1067 + 6;\n                float4 _1521 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1067 + 7;\n                float4 _1526 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1529 = _1521.z > 0.5;\n                bool _1536;\n                if (!_1529)\n                {\n                    _1536 = _1526.z > 0.5;\n                }\n                else\n                {\n                    _1536 = _1529;\n                }\n                if (_1536)\n                {\n                    int param_44 = _1067 + 2;\n                    float4 _1543 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1547 = fast::normalize(_1543.xyz);\n                    int param_45 = _1067 + 4;\n                    float4 _1552 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1067 + 5;\n                    float4 _1557 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1529)\n                    {\n                        float3 _1565 = -to_light;\n                        float _1572 = _1543.w;\n                        float _1588 = 0.5 / fast::max(dot(_1565, _1547) * (sqrt(fast::max(1.0 - (_1572 * _1572), 0.0)) / fast::max(_1572, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1521.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1565, _1552.xyz) * _1588), 0.5 - (dot(_1565, _1557.xyz) * _1588));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1526.z > 0.5)\n                    {\n                        float2 param_49 = _1526.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1547;\n                        float3 param_52 = _1552.xyz;\n                        float3 param_53 = _1557.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11406 = _1080.xyz * atten;\n    if (_1071)\n    {\n        _11406 *= fa_light_tint;\n    }\n    int _1657;\n    if (_1097)\n    {\n        _1657 = 0;\n    }\n    else\n    {\n        _1657 = ((_1083 > 1.5) && (_1083 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11406, atten, 1.0, dist, _1657 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2411)\n{\n    float _2401;\n    if (i == 0)\n    {\n        _2401 = _2411.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2417;\n        if (i == 1)\n        {\n            _2417 = _2411.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2425;\n            if (i == 2)\n            {\n                _2425 = _2411.fa_shadow_split.z;\n            }\n            else\n            {\n                _2425 = _2411.fa_shadow_split.w;\n            }\n            _2417 = _2425;\n        }\n        _2401 = _2417;\n    }\n    return _2401;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2458 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2462;\n    if (conv.x < 0.5)\n    {\n        _2462 = _2458;\n    }\n    else\n    {\n        _2462 = (conv.y * conv.z) / (conv.z - (_2458 * (conv.z - conv.y)));\n    }\n    return _2462;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _714, thread float4& gl_FragCoord)\n{\n    float _2362;\n    if (gl_FragCoord.x >= _714.fa_stereo_px.x)\n    {\n        _2362 = _714.fa_stereo_px.x;\n    }\n    else\n    {\n        _2362 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2362, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2411, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2508 = fa_shadow_noise(_714, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2514 = float2(cos(_2508), sin(_2508));\n    float2 dir = _2514;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2523;\n        if (k < 0.0)\n        {\n            _2523 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2523 = k;\n        }\n        float _2542 = fast::clamp((_2523 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2561 = sqrt((float(i) + 0.5) * 0.0625) * _2542;\n            float2 param_3 = uv + (dir * (_2411.fa_shadow_bias.zw * _2561));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2575 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2575 < (zr - (_2561 * plane)))\n            {\n                sum += _2575;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2603 = sum / cnt;\n        float _2613;\n        if (k < 0.0)\n        {\n            _2613 = (-k) / fast::max(_2603, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2613 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2603, 0.0) * unit) * _2613) / texel_m, 1.5, 16.0);\n        dir = _2514;\n    }\n    float lit = 0.0;\n    int _2639 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2639; i_1++)\n    {\n        float _2658 = sqrt((float(i_1) + 0.5) / float(_2639)) * radius;\n        float2 param_7 = uv + (dir * (_2411.fa_shadow_bias.zw * _2658));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2658 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2639);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2411, texture2d<float> fa_shadow_tex)\n{\n    float _2704 = fast::max(_2411.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2709 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2715 = sqrt(1.0 - (_2709 * _2709));\n    float _2723 = fast::min(_2715 / fast::max(_2709, 0.20000000298023223876953125), 4.0);\n    float _2728;\n    if (_2411.fa_shadow_bias.y > 0.0)\n    {\n        _2728 = _2411.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2728 = 1.5 * _2411.fa_shadow_info[ci].x;\n    }\n    float4 _2753 = _2411.fa_shadow_mat[ci] * float4(world + (n * (_2728 * _2715)), 1.0);\n    float _2760 = _2753.x;\n    bool _2763 = _2760 < _2411.fa_shadow_rect[ci].x;\n    bool _2772;\n    if (!_2763)\n    {\n        _2772 = _2760 > _2411.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2772 = _2763;\n    }\n    bool _2781;\n    if (!_2772)\n    {\n        _2781 = _2753.y < _2411.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2781 = _2772;\n    }\n    bool _2790;\n    if (!_2781)\n    {\n        _2790 = _2753.y > _2411.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2790 = _2781;\n    }\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = _2753.z > 1.0;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return -1.0;\n    }\n    float _2805;\n    if (_2411.fa_shadow_bias.x > 0.0)\n    {\n        _2805 = _2411.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2805 = 1.5 * _2411.fa_shadow_info[ci].x;\n    }\n    float2 param = _2753.xy;\n    float4 param_1 = _2411.fa_shadow_rect[ci];\n    float param_2 = _2753.z - ((_2805 * (1.0 + (0.5 * _2723))) / _2704);\n    float param_3 = _2411.fa_shadow_info[ci].x;\n    float param_4 = _2704;\n    float param_5 = _2704 * 0.25;\n    float param_6 = ((_2411.fa_shadow_info[ci].x * fast::min(_2723, 3.0)) * 0.5) / _2704;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2411.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2411.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _714, fa_shadow_smp, gl_FragCoord, _2411, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2411, texture2d<float> fa_shadow_tex)\n{\n    if (_714.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3183 = int(_2411.fa_shadow_cfg.x + 0.5);\n    if (_3183 < 1)\n    {\n        return 1.0;\n    }\n    float _3198 = dot(world - _2411.fa_shadow_eye.xyz, _2411.fa_shadow_fwd.xyz);\n    int param = _3183 - 1;\n    if (_3198 > fa_shadow_split_at(param, _2411))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3210 = _3183 > 1;\n    bool _3217;\n    if (_3210)\n    {\n        _3217 = _3198 > _2411.fa_shadow_split.x;\n    }\n    else\n    {\n        _3217 = _3210;\n    }\n    if (_3217)\n    {\n        ci = 1;\n    }\n    bool _3221 = _3183 > 2;\n    bool _3228;\n    if (_3221)\n    {\n        _3228 = _3198 > _2411.fa_shadow_split.y;\n    }\n    else\n    {\n        _3228 = _3221;\n    }\n    if (_3228)\n    {\n        ci = 2;\n    }\n    bool _3232 = _3183 > 3;\n    bool _3239;\n    if (_3232)\n    {\n        _3239 = _3198 > _2411.fa_shadow_split.z;\n    }\n    else\n    {\n        _3239 = _3232;\n    }\n    if (_3239)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3250 = min(_3183, 4);\n    float _3291;\n    for (int c = ci; c < _3250; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3270 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _714, fa_shadow_smp, gl_FragCoord, _2411, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3270;\n            break;\n        }\n        if (_3270 < 0.0)\n        {\n            continue;\n        }\n        s = _3270;\n        ci = c;\n        if (_2411.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3291 = fa_shadow_split_at(param_5, _2411);\n            }\n            else\n            {\n                _3291 = _2411.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3310 = _2411.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2411) - _3291, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3198 - (fa_shadow_split_at(param_7, _2411) - _3310)) / _3310, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3342;\n        if ((ci + 1) < _3183)\n        {\n            _3342 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3342 = 1.0;\n        }\n        s = mix(s, _3342, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2411, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3450 = _714.fa_ct_b.y > 0.5;\n    bool _3456;\n    if (_3450)\n    {\n        _3456 = _714.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3456 = _3450;\n    }\n    if (_3456)\n    {\n        float _3470 = dot(_714.fa_ct_fwd.xyz, fa_world_pos) + _714.fa_ct_fwd.w;\n        float4 _3478 = float4(fa_world_pos, 1.0);\n        float _3484 = dot(_714.fa_ct_vpw, _3478);\n        if (_3484 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3503 = float2(dot(_714.fa_ct_vpx, _3478), dot(_714.fa_ct_vpy, _3478)) / float2(_3484);\n            float _3508 = (_3503.x * 0.5) + 0.5;\n            float _3512;\n            if (_714.fa_ct_a.y > 0.5)\n            {\n                _3512 = (_3503.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3512 = 0.5 - (_3503.y * 0.5);\n            }\n            bool _3528 = _3508 >= 0.0;\n            bool _3534;\n            if (_3528)\n            {\n                _3534 = _3508 < 1.0;\n            }\n            else\n            {\n                _3534 = _3528;\n            }\n            bool _3540;\n            if (_3534)\n            {\n                _3540 = _3512 >= 0.0;\n            }\n            else\n            {\n                _3540 = _3534;\n            }\n            bool _3546;\n            if (_3540)\n            {\n                _3546 = _3512 < 1.0;\n            }\n            else\n            {\n                _3546 = _3540;\n            }\n            if (_3546)\n            {\n                float4 _3571 = fa_screen_tex.read(uint2(clamp(int2(float2(_3508, _3512) * _714.fa_ct_a.zw), int2(0), int2(_714.fa_ct_a.zw) - int2(1))), 0);\n                bool _3574 = _3571.w > 0.5;\n                bool _3590;\n                if (_3574)\n                {\n                    _3590 = abs(_3470 - _3571.x) <= (((0.00200000009499490261077880859375 * _3470) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3590 = _3574;\n                }\n                if (_3590)\n                {\n                    rt_hit = true;\n                    rt_vis = _3571.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3597 = !rt_hit;\n    bool _3604;\n    if (!_3597)\n    {\n        _3604 = _714.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3604 = _3597;\n    }\n    if (_3604)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _714, fa_shadow_smp, gl_FragCoord, _2411, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3620;\n        if (_714.fa_ct_b.z > 0.5)\n        {\n            _3620 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3620 = rt_vis;\n        }\n        return _3620;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3643 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3646 = _3643.w > 0.5;\n    bool _3656;\n    if (_3646)\n    {\n        _3656 = abs(d - _3643.x) <= tol;\n    }\n    else\n    {\n        _3656 = _3646;\n    }\n    if (_3656)\n    {\n        best = fast::min(best, mod(floor(_3643.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2411, texture2d<float> fa_shadow_tex)\n{\n    bool _2863 = _714.fa_pbr.z < 0.5;\n    bool _2870;\n    if (!_2863)\n    {\n        _2870 = _2411.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2870 = _2863;\n    }\n    if (_2870)\n    {\n        return 1.0;\n    }\n    int param = (int(_2411.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2883 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2884 = _2883.x;\n    if (_2884 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2893 = int(_2884 + 0.5);\n    int param_1 = _2893;\n    float4 _2897 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2893 + 1;\n    float4 _2902 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2905 = _2897.y;\n    if (_2905 > 0.0)\n    {\n        float _2922 = 1.0 - smoothstep(0.75 * _2905, _2905, length(world - _2411.fa_shadow_eye.xyz));\n        fade = _2922;\n        if (_2922 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2897.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2946 = (_2893 + 2) + (face * 6);\n    int param_4 = _2946;\n    int param_5 = _2946 + 1;\n    int param_6 = _2946 + 3;\n    float4 _2960 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2946 + 4;\n    float4 _2965 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2946 + 5;\n    float4 _2970 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2982 = _2970.x * fast::max(dot(_2960, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2987 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3010 = fast::clamp(dot(n, _2960.xyz), -1.0, 1.0);\n    float _3029 = fast::min(sqrt(1.0 - (_3010 * _3010)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2960, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3032 = _2902.y;\n    float _3034;\n    if (_3032 > 0.0)\n    {\n        _3034 = _3032;\n    }\n    else\n    {\n        _3034 = 1.5 * _2982;\n    }\n    float4 _3054 = float4(world + (n * (_3034 * sqrt(1.0 - (_2987 * _2987)))), 1.0);\n    float _3058 = dot(_2960, _3054);\n    float _3061 = _2970.y;\n    if (_3058 < _3061)\n    {\n        return 1.0;\n    }\n    float2 _3076 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3054), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3054)) / float2(_3058);\n    float _3078 = _3076.x;\n    bool _3081 = _3078 < _2965.x;\n    bool _3090;\n    if (!_3081)\n    {\n        _3090 = _3078 > _2965.z;\n    }\n    else\n    {\n        _3090 = _3081;\n    }\n    bool _3099;\n    if (!_3090)\n    {\n        _3099 = _3076.y < _2965.y;\n    }\n    else\n    {\n        _3099 = _3090;\n    }\n    bool _3108;\n    if (!_3099)\n    {\n        _3108 = _3076.y > _2965.w;\n    }\n    else\n    {\n        _3108 = _3099;\n    }\n    if (_3108)\n    {\n        return 1.0;\n    }\n    float _3114 = _2902.x;\n    float _3116;\n    if (_3114 > 0.0)\n    {\n        _3116 = _3114;\n    }\n    else\n    {\n        _3116 = 1.5 * _2982;\n    }\n    float2 param_9 = _3076;\n    float4 param_10 = _2965;\n    float param_11 = _3058 - (_3116 * (1.0 + (0.5 * _3029)));\n    float param_12 = _2982;\n    float param_13 = 1.0;\n    float param_14 = _2970.z * 0.25;\n    float param_15 = (_2982 * fast::min(_3029, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3061, _2970.z);\n    int param_17 = int(_2897.z + 0.5);\n    float param_18 = _2897.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _714, fa_shadow_smp, gl_FragCoord, _2411, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2411, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3676 = _714.fa_ct_b.w > 0.5;\n    bool _3682;\n    if (_3676)\n    {\n        _3682 = _714.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3682 = _3676;\n    }\n    bool _3688;\n    if (_3682)\n    {\n        _3688 = _2411.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3688 = _3682;\n    }\n    if (_3688)\n    {\n        int param = (int(_2411.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3700 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3701 = _3700.z;\n        if (_3701 > 0.5)\n        {\n            traced = true;\n            float _3714 = dot(_714.fa_ct_fwd.xyz, world) + _714.fa_ct_fwd.w;\n            float _3720 = ((0.00200000009499490261077880859375 * _3714) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3726 = float4(world, 1.0);\n            float _3731 = dot(_714.fa_ct_vpw, _3726);\n            if (_3731 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3748 = float2(dot(_714.fa_ct_vpx, _3726), dot(_714.fa_ct_vpy, _3726)) / float2(_3731);\n                float _3753 = (_3748.x * 0.5) + 0.5;\n                float _3757;\n                if (_714.fa_ct_a.y > 0.5)\n                {\n                    _3757 = (_3748.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3757 = 0.5 - (_3748.y * 0.5);\n                }\n                bool _3773 = _3753 >= 0.0;\n                bool _3779;\n                if (_3773)\n                {\n                    _3779 = _3753 < 1.0;\n                }\n                else\n                {\n                    _3779 = _3773;\n                }\n                bool _3785;\n                if (_3779)\n                {\n                    _3785 = _3757 >= 0.0;\n                }\n                else\n                {\n                    _3785 = _3779;\n                }\n                bool _3791;\n                if (_3785)\n                {\n                    _3791 = _3757 < 1.0;\n                }\n                else\n                {\n                    _3791 = _3785;\n                }\n                if (_3791)\n                {\n                    int2 _3798 = int2(_714.fa_ct_a.zw);\n                    int2 _3809 = clamp(int2(float2(_3753, _3757) * _714.fa_ct_a.zw), int2(0), _3798 - int2(1));\n                    float _3813;\n                    if (_3701 < 1.5)\n                    {\n                        _3813 = 1.0;\n                    }\n                    else\n                    {\n                        _3813 = (_3701 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3828 = fa_screen_tex.read(uint2(_3809), 0);\n                    bool _3831 = _3828.w > 0.5;\n                    bool _3841;\n                    if (_3831)\n                    {\n                        _3841 = abs(_3714 - _3828.x) <= _3720;\n                    }\n                    else\n                    {\n                        _3841 = _3831;\n                    }\n                    if (_3841)\n                    {\n                        best = mod(floor(_3828.z / _3813), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3809 + int2(-1);\n                        int2 param_2 = _3798;\n                        float param_3 = _3714;\n                        float param_4 = _3720;\n                        float param_5 = _3813;\n                        float param_6 = best;\n                        float _3867 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3867;\n                        int2 param_7 = _3809 + int2(0, -1);\n                        int2 param_8 = _3798;\n                        float param_9 = _3714;\n                        float param_10 = _3720;\n                        float param_11 = _3813;\n                        float param_12 = _3867;\n                        float _3882 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3882;\n                        int2 param_13 = _3809 + int2(1, -1);\n                        int2 param_14 = _3798;\n                        float param_15 = _3714;\n                        float param_16 = _3720;\n                        float param_17 = _3813;\n                        float param_18 = _3882;\n                        float _3897 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3897;\n                        int2 param_19 = _3809 + int2(-1, 0);\n                        int2 param_20 = _3798;\n                        float param_21 = _3714;\n                        float param_22 = _3720;\n                        float param_23 = _3813;\n                        float param_24 = _3897;\n                        float _3912 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3912;\n                        int2 param_25 = _3809 + int2(1, 0);\n                        int2 param_26 = _3798;\n                        float param_27 = _3714;\n                        float param_28 = _3720;\n                        float param_29 = _3813;\n                        float param_30 = _3912;\n                        float _3927 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3927;\n                        int2 param_31 = _3809 + int2(-1, 1);\n                        int2 param_32 = _3798;\n                        float param_33 = _3714;\n                        float param_34 = _3720;\n                        float param_35 = _3813;\n                        float param_36 = _3927;\n                        float _3942 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3942;\n                        int2 param_37 = _3809 + int2(0, 1);\n                        int2 param_38 = _3798;\n                        float param_39 = _3714;\n                        float param_40 = _3720;\n                        float param_41 = _3813;\n                        float param_42 = _3942;\n                        float _3957 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3957;\n                        int2 param_43 = _3809 + int2(1);\n                        int2 param_44 = _3798;\n                        float param_45 = _3714;\n                        float param_46 = _3720;\n                        float param_47 = _3813;\n                        float param_48 = _3957;\n                        float _3972 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3972;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3975 = !traced;\n    bool _3982;\n    if (!_3975)\n    {\n        _3982 = _714.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3982 = _3975;\n    }\n    if (_3982)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _714, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2411, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2411, texture2d<float> fa_screen_tex)\n{\n    bool _6134 = _714.fa_ct_a.x < 0.5;\n    bool _6141;\n    if (!_6134)\n    {\n        _6141 = _2411.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6141 = _6134;\n    }\n    if (_6141)\n    {\n        return 1.0;\n    }\n    int param = (int(_2411.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6154 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6155 = _6154.y;\n    float len = _6155;\n    if (_6155 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6165 = _714.fa_stereo_px.x > 0.0;\n    bool _6173;\n    if (_6165)\n    {\n        _6173 = gl_FragCoord.x >= _714.fa_stereo_px.x;\n    }\n    else\n    {\n        _6173 = _6165;\n    }\n    float4 _6174;\n    if (_6173)\n    {\n        _6174 = _714.fa_camera_pos_r;\n    }\n    else\n    {\n        _6174 = _714.fa_camera_pos;\n    }\n    float _6185 = length(world - _6174.xyz);\n    float _6194 = 1.0 - smoothstep(0.5 * _714.fa_ct_b.x, _714.fa_ct_b.x, _6185);\n    if (_6194 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6200 = len;\n    float _6203 = fast::min(_6200, 0.89999997615814208984375 * dist);\n    len = _6203;\n    float _6208 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6185);\n    float _6213 = _6208 + (0.5 * _6203);\n    float3 _6219 = world + (gn * _6208);\n    float _6221 = fa_shadow_noise(_714, gl_FragCoord);\n    float occ = 0.0;\n    float _6282;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6236 = (float(k) + _6221) * 0.083333335816860198974609375;\n        float3 _6244 = _6219 + (l * (_6236 * len));\n        float4 _6250 = float4(_6244, 1.0);\n        float _6255 = dot(_714.fa_ct_vpw, _6250);\n        if (_6255 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6273 = float2(dot(_714.fa_ct_vpx, _6250), dot(_714.fa_ct_vpy, _6250)) / float2(_6255);\n        float _6277 = _6273.x * 0.5;\n        float _6278 = _6277 + 0.5;\n        if (_714.fa_ct_a.y > 0.5)\n        {\n            _6282 = (_6273.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6282 = 0.5 - (_6273.y * 0.5);\n        }\n        bool _6298 = _6278 < 0.0;\n        bool _6305;\n        if (!_6298)\n        {\n            _6305 = _6278 >= 1.0;\n        }\n        else\n        {\n            _6305 = _6298;\n        }\n        bool _6312;\n        if (!_6305)\n        {\n            _6312 = _6282 < 0.0;\n        }\n        else\n        {\n            _6312 = _6305;\n        }\n        bool _6319;\n        if (!_6312)\n        {\n            _6319 = _6282 >= 1.0;\n        }\n        else\n        {\n            _6319 = _6312;\n        }\n        if (_6319)\n        {\n            break;\n        }\n        float4 _6343 = fa_screen_tex.read(uint2(clamp(int2(float2(_6278, _6282) * _714.fa_ct_a.zw), int2(0), int2(_714.fa_ct_a.zw) - int2(1))), 0);\n        if (_6343.w < 0.5)\n        {\n            continue;\n        }\n        float _6361 = (dot(_714.fa_ct_fwd.xyz, _6244) + _714.fa_ct_fwd.w) - _6343.x;\n        if ((_6361 > _6208) && (_6361 < _6213))\n        {\n            occ = fast::max(occ, (1.0 - (_6236 * _6236)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6278, 0.5 - _6277), fast::min(_6282, 1.0 - _6282))));\n        }\n    }\n    return 1.0 - (occ * _6194);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2411, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7022 = fa_baked_keep(param, _714, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7022 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _714, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7048 = fa_light_sample_n(param_2, param_3, param_4, _714, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _11489 = _7048.color;\n    float _11490 = _7048.attenuation;\n    float _11491 = _7048.shadow;\n    bool _7051 = _7048.type == 0;\n    if (_7051 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7048.direction;\n        float _7062 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _714, fa_shadow_smp, gl_FragCoord, _2411, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11491 = _7062;\n        _11489 *= _7062;\n    }\n    else\n    {\n        bool _7073 = _7048.type != 0;\n        bool _7079;\n        if (_7073)\n        {\n            _7079 = _11490 > 0.0;\n        }\n        else\n        {\n            _7079 = _7073;\n        }\n        if (_7079)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _714);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7048.direction;\n            float _7098 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _714, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2411, fa_shadow_tex, fa_screen_tex);\n            _11491 = _7098;\n            _11489 *= _7098;\n        }\n    }\n    bool _7108 = _714.fa_ct_a.x > 0.5;\n    bool _7114;\n    if (_7108)\n    {\n        _7114 = _11490 > 0.0;\n    }\n    else\n    {\n        _7114 = _7108;\n    }\n    if (_7114)\n    {\n        float _7121;\n        if (_7051)\n        {\n            _7121 = 1000000000.0;\n        }\n        else\n        {\n            _7121 = _7048._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7048.direction;\n        float param_18 = _7121;\n        float _7139 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _714, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2411, fa_screen_tex);\n        _11491 *= _7139;\n        _11489 *= _7139;\n    }\n    float _7152 = _11490;\n    float _7153 = _7152 * _7022;\n    _11490 = _7153;\n    float3 _7157 = _11489;\n    float3 _7158 = _7157 * _7022;\n    _11489 = _7158;\n    return LightSample{ _7048.direction, _7158, _7153, _11491, _7048._distance, _7048.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7229 = v - (n * dot(v, n));\n    float3 t = _7229;\n    float _7233 = dot(_7229, _7229);\n    float l2 = _7233;\n    if (_7233 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7243;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7243 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7243 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7243;\n        l2 = dot(_7243, _7243);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7630;\n    if ((j == 0) || (j == 7))\n    {\n        _7630 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7640;\n        if ((j == 3) || (j == 4))\n        {\n            _7640 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7640 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7630 = _7640;\n    }\n    float _7661;\n    if ((j == 1) || (j == 2))\n    {\n        _7661 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7670;\n        if ((j == 5) || (j == 6))\n        {\n            _7670 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7670 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7661 = _7670;\n    }\n    return (pc + (ex * _7630)) + (ey * _7661);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7278 = dot(a, a);\n    float _7282 = dot(b, b);\n    if ((_7278 < 1.0000000195414813782625560981111e-24) || (_7282 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7296 = a * rsqrt(_7278);\n    float3 _7301 = b * rsqrt(_7282);\n    float _7305 = dot(_7296, _7301);\n    float _7308 = abs(_7305);\n    float g = (((((((((((0.0416471660137176513671875 * _7308) - 0.1924748718738555908203125) * _7308) + 0.4179156124591827392578125) * _7308) - 0.616057217121124267578125) * _7308) + 0.777722418308258056640625) * _7308) - 0.999542415142059326171875) * _7308) + 1.570791721343994140625;\n    if (_7305 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7305 * _7305), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7296, _7301) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7365 = a.z > 0.0;\n    bool _7369 = b.z > 0.0;\n    if (_7365 && _7369)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7365 != _7369)\n        {\n            float3 _7404 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7404.z = 0.0;\n            if (_7365)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7404;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7404;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7404;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7404;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7453 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7479 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7505 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7531 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7453;\n    float3 param_1 = _7479;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7479;\n    float3 param_7 = _7505;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7505;\n    float3 param_13 = _7531;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7531;\n    float3 param_19 = _7453;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7699 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7717;\n    for (int k = 0; k < (2 * _7699); k++)\n    {\n        bool _7714 = k >= _7699;\n        if (_7714)\n        {\n            _7717 = k - _7699;\n        }\n        else\n        {\n            _7717 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7699 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7763 = 2 * _7717;\n            int param_4 = _7763 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7763 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7763 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7714));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7811 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7714)\n        {\n            float2 _11760 = sum;\n            _11760.y = _11760.y + _7811;\n            sum = _11760;\n        }\n        else\n        {\n            float2 _11763 = sum;\n            _11763.x = _11763.x + _7811;\n            sum = _11763;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7835 = fa_light_base(param, _714);\n    int param_1 = _7835;\n    int param_2 = _7835 + 1;\n    int param_3 = _7835 + 2;\n    int param_4 = _7835 + 4;\n    float4 _7857 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7835 + 5;\n    float4 _7862 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7835 + 6;\n    float4 _7867 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7868 = _7867.w;\n    float3 _7873 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7875 = _7868 < 1.5;\n    bool _7882;\n    if (_7875)\n    {\n        _7882 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7873) >= 0.0;\n    }\n    else\n    {\n        _7882 = _7875;\n    }\n    if (_7882)\n    {\n        return float3(0.0);\n    }\n    bool _7891 = (_7868 > 0.5) && _7875;\n    float _7895 = _7891 ? 1.0539000034332275390625 : 1.0;\n    float3 _7898 = _7857.xyz;\n    float _7900 = _7857.w;\n    float3 _7906 = _7862.xyz;\n    float _7908 = _7862.w;\n    float3 up = _7906 * (_7908 * _7895);\n    float _7914;\n    if (_7891)\n    {\n        _7914 = (3.1415927410125732421875 * _7900) * _7900;\n    }\n    else\n    {\n        _7914 = (4.0 * _7900) * _7908;\n    }\n    if (_7868 > 1.5)\n    {\n        float3 _7940 = cross(_7898, -_7873);\n        float3 perp = _7940;\n        float _7944 = dot(_7940, _7940);\n        float3 _7947;\n        if (_7944 > 1.0000000133514319600180897396058e-10)\n        {\n            _7947 = perp * rsqrt(_7944);\n        }\n        else\n        {\n            _7947 = _7906;\n        }\n        perp = _7947;\n        up = _7947 * _7908;\n    }\n    float _7968 = fast::max(_7914, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7978 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7978;\n    float3 param_10 = n;\n    float3 param_11 = _7873;\n    float3 param_12 = _7978;\n    float3 param_13 = n;\n    float3 param_14 = _7898 * (_7900 * _7895);\n    float3 param_15 = _7978;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8009 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _8009;\n    float2 param_21 = _8009 + float2(64.0, 0.0);\n    float4 _8019 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7868;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8031 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8031.x) + (((f0 * _8019.x) + ((float3(f90) - f0) * _8019.y)) * _8031.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7873, _7873)) + _7968) / _7968) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _714) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5745 = 1.0 / alpha;\n    return ((2.0 + _5745) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5745)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5780 = fast::max(dot(L.nc, l), 0.0);\n    float _5786 = fast::max(dot(L.nc, h), 0.0);\n    float _5795 = ((_5786 * _5786) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5795) * _5795)) * (0.5 / fast::max(mix((2.0 * _5780) * L.coat_ndv, _5780 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5780)) * _5780;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _714, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8068;\n    if (bool(L.sheen_on))\n    {\n        _8068 = L.sheen_scale;\n    }\n    else\n    {\n        _8068 = 1.0;\n    }\n    float3 result = base * (L.keep * _8068);\n    float3 _8081 = fast::normalize(l + v);\n    int param = li;\n    float3 _8092 = fa_light_rgb(param, _714, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8101 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _8081), 0.0);\n        float param_3 = _8101;\n        float param_4 = ndv;\n        result += ((L.sheen * _8092) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8101)) * _8101) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8081;\n        float param_8 = fast::max(dot(v, _8081), 0.0);\n        result += (_8092 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5648 = tdh / at;\n    float _5652 = bdh / ab;\n    float _5664 = ((_5648 * _5648) + (_5652 * _5652)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5664) * _5664);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5848 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5852 = fast::max(_5848 * 0.25, 1.0);\n    float _5874 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5878 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5874) * powr(sqrt(fast::max(1.0 - (_5874 * _5874), 0.0)), _5848)) * (_5848 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5878) * powr(sqrt(fast::max(1.0 - (_5878 * _5878), 0.0)), _5852)) * (_5852 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5925 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5938 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6004 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6004) * _6004);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5938 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5925);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5938;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5938 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5925, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5925));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4910 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4913 = _4910.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4913 * _4913, exp2((-9.27999973297119140625) * ndv)) * _4913) + _4910.y)) + _4910.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4341 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4348 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4355 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4361 = dot(bx.xyz, d);\n    float _4365 = dot(by.xyz, d);\n    float _4369 = dot(bz.xyz, d);\n    float _4375;\n    if (_4361 > 9.9999999747524270787835121154785e-07)\n    {\n        _4375 = (1.0 - _4341) / _4361;\n    }\n    else\n    {\n        float _4389;\n        if (_4361 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4389 = ((-1.0) - _4341) / _4361;\n        }\n        else\n        {\n            _4389 = 1000000015047466219876688855040.0;\n        }\n        _4375 = _4389;\n    }\n    float tx = _4375;\n    float _4406;\n    if (_4365 > 9.9999999747524270787835121154785e-07)\n    {\n        _4406 = (1.0 - _4348) / _4365;\n    }\n    else\n    {\n        float _4419;\n        if (_4365 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4419 = ((-1.0) - _4348) / _4365;\n        }\n        else\n        {\n            _4419 = 1000000015047466219876688855040.0;\n        }\n        _4406 = _4419;\n    }\n    float ty = _4406;\n    float _4435;\n    if (_4369 > 9.9999999747524270787835121154785e-07)\n    {\n        _4435 = (1.0 - _4355) / _4369;\n    }\n    else\n    {\n        float _4448;\n        if (_4369 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4448 = ((-1.0) - _4355) / _4369;\n        }\n        else\n        {\n            _4448 = 1000000015047466219876688855040.0;\n        }\n        _4435 = _4448;\n    }\n    float _4460 = tx;\n    float _4463 = (_4460 > 0.0) ? _4460 : 1000000015047466219876688855040.0;\n    tx = _4463;\n    float _4464 = ty;\n    float _4467 = (_4464 > 0.0) ? _4464 : 1000000015047466219876688855040.0;\n    ty = _4467;\n    float _4477 = fast::min(_4463, fast::min(_4467, (_4435 > 0.0) ? _4435 : 1000000015047466219876688855040.0));\n    if (_4477 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4493 = (fa_world_pos + (d * _4477)) - posw.xyz;\n    float3 _4498;\n    if (dot(_4493, _4493) > 1.0000000133514319600180897396058e-10)\n    {\n        _4498 = fast::normalize(_4493);\n    }\n    else\n    {\n        _4498 = d;\n    }\n    return _4498;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4173;\n    if (lv == 0)\n    {\n        _4173 = 0.0;\n    }\n    else\n    {\n        _4173 = res + 2.0;\n    }\n    float _4183;\n    if (lv == 0)\n    {\n        _4183 = 0.0;\n    }\n    else\n    {\n        _4183 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4173, _4183)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4229;\n    if (res > 64.5)\n    {\n        _4229 = 5.0;\n    }\n    else\n    {\n        _4229 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4244 = fast::clamp(rough, 0.0, 1.0) * (_4229 - 1.0);\n    int _4251 = int(fast::min(floor(_4244), _4229 - 2.0));\n    float _4256 = _4244 - float(_4251);\n    float3 param = d;\n    float2 _4260 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4251;\n    float2 param_4 = _4260;\n    float3 _4270 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4256 < 0.00200000009499490261077880859375)\n    {\n        return _4270;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4251 + 1;\n    float2 param_8 = _4260;\n    return mix(_4270, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4256));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _714, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4524 = (1.0 - _714.fa_rpa_tile.w) - _714.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4528 = _4524 > 0.0005000000237487256526947021484375;\n    bool _4535;\n    if (_4528)\n    {\n        _4535 = _714.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4535 = _4528;\n    }\n    if (_4535)\n    {\n        float _4541 = rough * rough;\n        float _4572 = 0.60000002384185791015625 * _4541;\n        outc = mix(mix(_714.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_714.fa_env_horizon.xyz, _714.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4541)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4572, 0.0500000007450580596923828125 + _4572, d.y))), ((_714.fa_env_sky.xyz + _714.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4541 * 0.60000002384185791015625)) * _4524;\n    }\n    float4 _4636;\n    float4 _4657;\n    float4 _4671;\n    float4 _4685;\n    float4 _4699;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _714.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4524;\n        bool _4626;\n        if (_4528)\n        {\n            _4626 = _714.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4626 = _4528;\n        }\n        bool run = _4626;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4636 = _714.fa_rpa_tile;\n            }\n            else\n            {\n                _4636 = _714.fa_rpb_tile;\n            }\n            origin = _4636.xy;\n            res = _4636.z;\n            wgt = _4636.w;\n            run = _4636.w > 0.0;\n            if (t == 1)\n            {\n                _4657 = _714.fa_rpa_pos;\n            }\n            else\n            {\n                _4657 = _714.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4671 = _714.fa_rpa_bx;\n            }\n            else\n            {\n                _4671 = _714.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4685 = _714.fa_rpa_by;\n            }\n            else\n            {\n                _4685 = _714.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4699 = _714.fa_rpa_bz;\n            }\n            else\n            {\n                _4699 = _714.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4657;\n                float4 param_2 = _4671;\n                float4 param_3 = _4685;\n                float4 param_4 = _4699;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_714);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _714, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5468 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5468, _5468) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5468), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5496;\n            if (L.aniso >= 0.0)\n            {\n                _5496 = L.b;\n            }\n            else\n            {\n                _5496 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5496, v), _5496), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5527 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5527.x) + (float3(L.f90) * _5527.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5597 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5597.x) + _5597.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _714, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _714)\n{\n    return fast::max(floor(_714.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _714)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _714).y;\n    }\n    return float2(_714.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6465 = fa_xm_size(param, _714);\n    int param_1 = k;\n    float2 _6469 = fa_xm_origin(param_1, _714);\n    float2 _6475 = (uv * _6465) - float2(0.5);\n    float2 _6478 = fract(_6475);\n    float2 _6481 = floor(_6475);\n    float2 param_2 = _6465;\n    float2 param_3 = _6469;\n    float2 param_4 = _6481;\n    float2 param_5 = _6465;\n    float2 param_6 = _6469;\n    float2 param_7 = _6481 + float2(1.0, 0.0);\n    float2 param_8 = _6465;\n    float2 param_9 = _6469;\n    float2 param_10 = _6481 + float2(0.0, 1.0);\n    float2 param_11 = _6465;\n    float2 param_12 = _6469;\n    float2 param_13 = _6481 + float2(1.0);\n    float3 _6523 = float3(_6478.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6523), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6523), float3(_6478.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6542 = fast::max(_714.fa_tr_b.w - 1.0, 0.0);\n    float _6546 = fast::clamp(lod, 0.0, _6542);\n    int _6550 = int(floor(_6546));\n    int param = _6550;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _714, fa_shadow_smp, fa_screen_tex);\n    float _6560 = float(_6550);\n    float _6561 = _6546 - _6560;\n    bool _6563 = _6561 > 0.001000000047497451305389404296875;\n    bool _6570;\n    if (_6563)\n    {\n        _6570 = _6560 < _6542;\n    }\n    else\n    {\n        _6570 = _6563;\n    }\n    if (_6570)\n    {\n        int param_2 = _6550 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _714, fa_shadow_smp, fa_screen_tex), float3(_6561));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _714, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6596 = fa_env_brdf(param, param_1);\n    float3 _6620 = ((float3(1.0) - fast::clamp((f0 * _6596.x) + (float3(f90) * _6596.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6620;\n    float _6626 = fast::max(s.thickness, 0.0);\n    bool _6631 = _6626 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6631)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6626);\n    }\n    bool _6656 = _714.fa_tr_a.w > 1.5;\n    bool _6662;\n    if (_6656)\n    {\n        _6662 = _714.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6662 = _6656;\n    }\n    bool _6669;\n    if (!_6662)\n    {\n        _6669 = _714.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6669 = _6662;\n    }\n    if (_6669)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6684 = float4(fa_world_pos, 1.0);\n    float _6689 = dot(_714.fa_ct_vpw, _6684);\n    float2 uv0 = float2(0.5);\n    if (_6689 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6707 = float2(dot(_714.fa_ct_vpx, _6684), dot(_714.fa_ct_vpy, _6684)) / float2(_6689);\n        float _6715;\n        if (_714.fa_ct_a.y > 0.5)\n        {\n            _6715 = (_6707.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6715 = 0.5 - (_6707.y * 0.5);\n        }\n        uv0 = float2((_6707.x * 0.5) + 0.5, _6715);\n    }\n    if (_714.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6736 = fa_xm_size(param_2, _714);\n        float2 _6744 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6736);\n        if (fa_screen_tex.read(uint2(int2(_6744)), 0).w > 0.5)\n        {\n            int _6764 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6787 = abs(dx) > _6764;\n                    bool _6795;\n                    if (!_6787)\n                    {\n                        _6795 = abs(dy) > _6764;\n                    }\n                    else\n                    {\n                        _6795 = _6787;\n                    }\n                    if (_6795)\n                    {\n                        continue;\n                    }\n                    float4 _6816 = fa_screen_tex.read(uint2(int2(fast::clamp(_6744 + float2(float(dx), float(dy)), float2(0.0), _6736 - float2(1.0)))), 0);\n                    if (_6816.w > 0.5)\n                    {\n                        acc += _6816.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6620 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6631)\n    {\n        float4 _6864 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6626), 1.0);\n        float _6869 = dot(_714.fa_ct_vpw, _6864);\n        uv = float2(0.5);\n        if (_6869 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6886 = float2(dot(_714.fa_ct_vpx, _6864), dot(_714.fa_ct_vpy, _6864)) / float2(_6869);\n            float _6894;\n            if (_714.fa_ct_a.y > 0.5)\n            {\n                _6894 = (_6886.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6894 = 0.5 - (_6886.y * 0.5);\n            }\n            uv = float2((_6886.x * 0.5) + 0.5, _6894);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_714.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _714, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2411)\n{\n    if (_2411.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3370 = int(_2411.fa_shadow_cfg.x + 0.5);\n    float _3380 = dot(world - _2411.fa_shadow_eye.xyz, _2411.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3385 = _3370 > 0;\n    bool _3394;\n    if (_3385)\n    {\n        int param = _3370 - 1;\n        _3394 = _3380 <= fa_shadow_split_at(param, _2411);\n    }\n    else\n    {\n        _3394 = _3385;\n    }\n    if (_3394)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3400 = _3370 > 1;\n        bool _3407;\n        if (_3400)\n        {\n            _3407 = _3380 > _2411.fa_shadow_split.x;\n        }\n        else\n        {\n            _3407 = _3400;\n        }\n        if (_3407)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3413 = _3370 > 2;\n        bool _3420;\n        if (_3413)\n        {\n            _3420 = _3380 > _2411.fa_shadow_split.y;\n        }\n        else\n        {\n            _3420 = _3413;\n        }\n        if (_3420)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3426 = _3370 > 3;\n        bool _3433;\n        if (_3426)\n        {\n            _3433 = _3380 > _2411.fa_shadow_split.z;\n        }\n        else\n        {\n            _3433 = _3426;\n        }\n        if (_3433)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8237 = int2(frag) & int2(3);\n    int _8240 = _8237.x;\n    int _8243 = _8237.y;\n    int _8244 = _8243 & 1;\n    int _8257 = _8243 >> 1;\n    return (float((4 * ((2 * ((_8240 & 1) ^ _8244)) + _8244)) + ((2 * ((_8240 >> 1) ^ _8257)) + _8257)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _714, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8280 = _714.fa_retro.z > 0.5;\n    if (_8280)\n    {\n        float3 param = c;\n        float3 _8285 = fa_linear_to_srgb(param);\n        c = _8285;\n    }\n    float _8290 = exp2(_714.fa_retro.x) - 1.0;\n    float _8295;\n    if (_714.fa_retro.y > 0.5)\n    {\n        float _8305;\n        if (gl_FragCoord.x >= _714.fa_stereo_px.x)\n        {\n            _8305 = _714.fa_stereo_px.x;\n        }\n        else\n        {\n            _8305 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8305, 0.0);\n        _8295 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8295 = 0.5;\n    }\n    c = floor((c * _8290) + float3(_8295)) / float3(_8290);\n    if (_8280)\n    {\n        float3 param_2 = c;\n        float3 _8335 = fa_srgb_to_linear(param_2);\n        c = _8335;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _714 [[buffer(1)]], constant fa_material& _8158 [[buffer(5)]], constant fa_shadows& _2411 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11010 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11010 = -_11010;\n    }\n    float2 param = in.fa_uv;\n    float2 _10152 = fa_retro_uv(param, _714, gl_FragCoord);\n    bool _10159 = _714.fa_stereo_px.x > 0.0;\n    bool _10167;\n    if (_10159)\n    {\n        _10167 = gl_FragCoord.x >= _714.fa_stereo_px.x;\n    }\n    else\n    {\n        _10167 = _10159;\n    }\n    float4 _10168;\n    if (_10167)\n    {\n        _10168 = _714.fa_camera_pos_r;\n    }\n    else\n    {\n        _10168 = _714.fa_camera_pos;\n    }\n    float3 _10180 = fast::normalize(_10168.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _714, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11010, in.fa_world_tangent, _10152, in.fa_vertex_color, _10180, short(gl_FrontFacing) };\n    Surface _10188 = fa_standard_surface(param_2, _714, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11041 = _10188.albedo;\n    float _11042 = _10188.alpha;\n    float3 _11043 = _10188.normal;\n    float _11044 = _10188.metallic;\n    float _11045 = _10188.roughness;\n    float _11046 = _10188.occlusion;\n    float3 _11047 = _10188.emission;\n    float _11048 = _10188.clearcoat;\n    float _11049 = _10188.clearcoat_roughness;\n    float3 _11050 = _10188.sheen_color;\n    float _11051 = _10188.sheen_roughness;\n    float _11052 = _10188.anisotropy;\n    float _11053 = _10188.anisotropy_rotation;\n    float _11054 = _10188.specular;\n    float _11055 = _10188.ior;\n    float3 _11056 = _10188.specular_color;\n    float _11057 = _10188.transmission;\n    float _11058 = _10188.thickness;\n    float3 _11059 = _10188.attenuation_color;\n    float _11060 = _10188.attenuation_distance;\n    float _11061 = _10188.hair;\n    float _11062 = _10188.hair_shift;\n    float _11063 = _10188.hair_secondary_shift;\n    float3 _11064 = _10188.hair_secondary_color;\n    float _11065 = _10188.hair_wrap;\n    float2 _11066 = _10188.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11010, in.fa_world_tangent, _10152, in.fa_vertex_color, _10180, short(gl_FrontFacing) };\n    Surface param_4 = _10188;\n    surface(param_3, param_4, _8158);\n    _11041 = param_4.albedo;\n    _11042 = param_4.alpha;\n    _11043 = param_4.normal;\n    _11044 = param_4.metallic;\n    _11045 = param_4.roughness;\n    _11046 = param_4.occlusion;\n    _11047 = param_4.emission;\n    _11048 = param_4.clearcoat;\n    _11049 = param_4.clearcoat_roughness;\n    _11050 = param_4.sheen_color;\n    _11051 = param_4.sheen_roughness;\n    _11052 = param_4.anisotropy;\n    _11053 = param_4.anisotropy_rotation;\n    _11054 = param_4.specular;\n    _11055 = param_4.ior;\n    _11056 = param_4.specular_color;\n    _11057 = param_4.transmission;\n    _11058 = param_4.thickness;\n    _11059 = param_4.attenuation_color;\n    _11060 = param_4.attenuation_distance;\n    _11061 = param_4.hair;\n    _11062 = param_4.hair_shift;\n    _11063 = param_4.hair_secondary_shift;\n    _11064 = param_4.hair_secondary_color;\n    _11065 = param_4.hair_wrap;\n    _11066 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _11010;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _714, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11041 = param_7;\n    _11043 = param_8;\n    if (_714.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _11041, _11042, _11043, _11044, _11045, _11046, _11047, _11048, _11049, _11050, _11051, _11052, _11053, _11054, _11055, _11056, _11057, _11058, _11059, _11060, _11061, _11062, _11063, _11064, _11065, _11066 };\n        float3 param_10 = _11010;\n        fa_apply_weather(param_9, param_10, fa_footprint, _714, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11041 = param_9.albedo;\n        _11042 = param_9.alpha;\n        _11043 = param_9.normal;\n        _11044 = param_9.metallic;\n        _11045 = param_9.roughness;\n        _11046 = param_9.occlusion;\n        _11047 = param_9.emission;\n        _11048 = param_9.clearcoat;\n        _11049 = param_9.clearcoat_roughness;\n        _11050 = param_9.sheen_color;\n        _11051 = param_9.sheen_roughness;\n        _11052 = param_9.anisotropy;\n        _11053 = param_9.anisotropy_rotation;\n        _11054 = param_9.specular;\n        _11055 = param_9.ior;\n        _11056 = param_9.specular_color;\n        _11057 = param_9.transmission;\n        _11058 = param_9.thickness;\n        _11059 = param_9.attenuation_color;\n        _11060 = param_9.attenuation_distance;\n        _11061 = param_9.hair;\n        _11062 = param_9.hair_shift;\n        _11063 = param_9.hair_secondary_shift;\n        _11064 = param_9.hair_secondary_color;\n        _11065 = param_9.hair_wrap;\n        _11066 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_714.fa_emissive.w > 0.5)\n    {\n        result = _11041;\n    }\n    else\n    {\n        float3 _10240 = fast::normalize(_11043);\n        float _10247 = fast::clamp(_11044, 0.0, 1.0);\n        float _10251 = fast::clamp(_11045, 0.0500000007450580596923828125, 1.0);\n        float _10255 = _10251 * _10251;\n        float _10259 = _10255 * _10255;\n        float _10264 = fast::max(dot(_10240, _10180), 9.9999997473787516355514526367188e-05);\n        float _10270 = 1.0 - _10247;\n        float _10271 = fast::clamp(_11057, 0.0, 1.0) * _10270;\n        float3 _10280 = (_11041 * _10270) * (1.0 - _10271);\n        float3 _10287 = mix(float3(0.039999999105930328369140625), _11041, float3(_10247));\n        float3 f0 = _10287;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _11010, in.fa_world_tangent, _10152, in.fa_vertex_color, _10180, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _11041, _11042, _11043, _11044, _11045, _11046, _11047, _11048, _11049, _11050, _11051, _11052, _11053, _11054, _11055, _11056, _11057, _11058, _11059, _11060, _11061, _11062, _11063, _11064, _11065, _11066 };\n        float3 param_13 = _10240;\n        float3 param_14 = _10180;\n        float param_15 = _10247;\n        float param_16 = _10251;\n        float3 param_17 = _10287;\n        FaLayers _10303 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10240;\n        float3 lit = (fa_indirect_diffuse(param_18, _714, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10280) * _11046;\n        if (_10303.on)\n        {\n            lit *= _10303.base_scale;\n        }\n        int _10325 = fa_cl_ndir + fa_cl_local;\n        float _10413;\n        for (int ln = 0; ln < _10325; ln++)\n        {\n            int param_19 = ln;\n            int _10338 = fa_cl_light(param_19, _714, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _10338;\n            if (fa_baked_keep(param_20, _714, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _11010;\n            bool _10351 = _714.fa_leaf_a.x > 0.0;\n            bool _10358;\n            if (_10351)\n            {\n                int param_21 = _10338;\n                _10358 = fa_light_type(param_21, _714, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _10358 = _10351;\n            }\n            if (_10358)\n            {\n                int param_22 = _10338;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _11010;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24, _714, fa_light_tex, fa_shadow_smp);\n            }\n            int param_25 = _10338;\n            float3 param_26 = in.fa_world_pos;\n            float3 param_27 = sgn;\n            LightSample _10377 = fa_light_shadowed(param_25, param_26, param_27, fa_rt_slope, _714, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2411, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _10384 = dot(_10240, _10377.direction);\n            float _10385 = fast::max(_10384, 0.0);\n            float _10391 = _10377.attenuation * _10377.shadow;\n            float3 _10396 = fast::normalize(_10377.direction + _10180);\n            float _10401 = fast::max(dot(_10240, _10396), 0.0);\n            float _10406 = fast::max(dot(_10180, _10396), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10303.on)\n                {\n                    _10413 = _10303.f90;\n                }\n                else\n                {\n                    _10413 = 1.0;\n                }\n                int param_28 = _10338;\n                float3 param_29 = in.fa_world_pos;\n                float3 param_30 = _10240;\n                float3 param_31 = _10180;\n                float3 param_32 = _10280;\n                float3 param_33 = f0;\n                float param_34 = _10413;\n                float param_35 = _10251;\n                float param_36 = _10264;\n                float param_37 = _10391;\n                float3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, _714, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_10303.on)\n                {\n                    FaLayers param_38 = _10303;\n                    float3 param_39 = area;\n                    int param_40 = _10338;\n                    float3 param_41 = _10240;\n                    float3 param_42 = _10180;\n                    float3 param_43 = _10377.direction;\n                    float param_44 = _10264;\n                    float param_45 = _10391;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, _714, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10303.on)\n                {\n                    FaLayers param_46 = _10303;\n                    float3 param_47 = _10280;\n                    float3 param_48 = f0;\n                    float3 param_49 = _10240;\n                    float3 param_50 = _10180;\n                    float3 param_51 = _10377.direction;\n                    float3 param_52 = _10396;\n                    float param_53 = _10385;\n                    float param_54 = _10264;\n                    float param_55 = _10401;\n                    float param_56 = _10406;\n                    float param_57 = _10255;\n                    float param_58 = _10259;\n                    int param_59 = _10338;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59, _714, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10391));\n                }\n                else\n                {\n                    float _10515 = ((_10401 * _10401) * (_10259 - 1.0)) + 1.0;\n                    int param_60 = _10338;\n                    lit += (((_10280 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10406, 5.0))) * (((_10259 / ((3.1415927410125732421875 * _10515) * _10515)) * (0.5 / fast::max(mix((2.0 * _10385) * _10264, _10385 + _10264, _10255), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10385))) * (fa_light_rgb(param_60, _714, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10385 * _10391));\n                }\n            }\n            if (_10351 && (!fa_light_is_area))\n            {\n                float _10583 = fast::clamp(-_10384, 0.0, 1.0);\n                if (_10583 > 0.0)\n                {\n                    int param_61 = _10338;\n                    lit += (((_10280 * _714.fa_leaf_b.xyz) * (fa_light_rgb(param_61, _714, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_10391 * _10583) * powr(fast::clamp(dot(_10180, -_10377.direction), 9.9999997473787516355514526367188e-05, 1.0), _714.fa_leaf_a.y)) * _714.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_62 = _10303;\n        float3 param_63 = _10240;\n        float3 param_64 = _10180;\n        float3 param_65 = f0;\n        float param_66 = _10251;\n        float param_67 = _11046;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67, _714, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_10271 > 0.0)\n        {\n            float _10644;\n            if (_10303.on)\n            {\n                _10644 = _10303.f90;\n            }\n            else\n            {\n                _10644 = 1.0;\n            }\n            float _10652;\n            if (_10303.on)\n            {\n                _10652 = _10303.base_scale;\n            }\n            else\n            {\n                _10652 = 1.0;\n            }\n            Surface param_68 = Surface{ _11041, _11042, _11043, _11044, _11045, _11046, _11047, _11048, _11049, _11050, _11051, _11052, _11053, _11054, _11055, _11056, _11057, _11058, _11059, _11060, _11061, _11062, _11063, _11064, _11065, _11066 };\n            float3 param_69 = _10240;\n            float3 param_70 = _10180;\n            float param_71 = _10251;\n            float3 param_72 = f0;\n            float param_73 = _10644;\n            float param_74 = _10652;\n            float param_75 = _10271;\n            float param_76 = fa_tr_blend;\n            float3 _10676 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, _714, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_76;\n            lit += _10676;\n        }\n        result = lit;\n    }\n    float3 _10683 = result;\n    float3 _10684 = _10683 + _11047;\n    result = _10684;\n    float3 param_77 = _10684;\n    float3 param_78 = in.fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78, _2411);\n    bool _10693 = _714.fa_fog.w > 0.0;\n    bool _10700;\n    if (!_10693)\n    {\n        _10700 = _714.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10700 = _10693;\n    }\n    if (_10700)\n    {\n        bool _10716;\n        if (_10159)\n        {\n            _10716 = gl_FragCoord.x >= _714.fa_stereo_px.x;\n        }\n        else\n        {\n            _10716 = _10159;\n        }\n        float4 _10717;\n        if (_10716)\n        {\n            _10717 = _714.fa_camera_pos_r;\n        }\n        else\n        {\n            _10717 = _714.fa_camera_pos;\n        }\n        float3 _10727 = in.fa_world_pos - _10717.xyz;\n        float _10733 = dot(_10727, _714.fa_fog_c.xyz);\n        bool _10737 = _714.fa_fog_c.w > 0.5;\n        float _10738;\n        if (_10737)\n        {\n            _10738 = _10733;\n        }\n        else\n        {\n            _10738 = length(_10727);\n        }\n        float _10750 = _10738 - _714.fa_fog_b.x;\n        if (_10750 > 0.0)\n        {\n            float _10759 = _714.fa_fog.w * _10750;\n            float tau = _10759 * _10759;\n            if (_714.fa_fog_b.y > 0.0)\n            {\n                float _10775;\n                if (_10737)\n                {\n                    _10775 = in.fa_world_pos.y - (_714.fa_fog_c.y * _10733);\n                }\n                else\n                {\n                    bool _10795;\n                    if (_10159)\n                    {\n                        _10795 = gl_FragCoord.x >= _714.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _10795 = _10159;\n                    }\n                    float4 _10796;\n                    if (_10795)\n                    {\n                        _10796 = _714.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _10796 = _714.fa_camera_pos;\n                    }\n                    _10775 = _10796.y;\n                }\n                float _10815 = mix(_10775, in.fa_world_pos.y, fast::clamp(_714.fa_fog_b.x / _10738, 0.0, 1.0));\n                float _10819 = in.fa_world_pos.y - _10815;\n                float _10824 = _10815 - _714.fa_fog_b.z;\n                float _10829 = in.fa_world_pos.y - _714.fa_fog_b.z;\n                bool _10832 = _10824 <= 0.0;\n                bool _10833 = !_10832;\n                bool _10839;\n                if (_10833)\n                {\n                    _10839 = _714.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10839 = _10832;\n                }\n                float _10840;\n                if (_10839)\n                {\n                    _10840 = _714.fa_fog_b.y;\n                }\n                else\n                {\n                    _10840 = _714.fa_fog_b.y * exp(-fast::min(_714.fa_fog_b.w * _10824, 80.0));\n                }\n                bool _10867;\n                if (_10833)\n                {\n                    _10867 = _714.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10867 = _10832;\n                }\n                float _10868;\n                if (_10867)\n                {\n                    _10868 = _714.fa_fog_b.y * _10824;\n                }\n                else\n                {\n                    _10868 = (_714.fa_fog_b.y * (1.0 - exp(-fast::min(_714.fa_fog_b.w * _10824, 80.0)))) / _714.fa_fog_b.w;\n                }\n                bool _10893 = _10829 <= 0.0;\n                bool _10900;\n                if (!_10893)\n                {\n                    _10900 = _714.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10900 = _10893;\n                }\n                float _10901;\n                if (_10900)\n                {\n                    _10901 = _714.fa_fog_b.y * _10829;\n                }\n                else\n                {\n                    _10901 = (_714.fa_fog_b.y * (1.0 - exp(-fast::min(_714.fa_fog_b.w * _10829, 80.0)))) / _714.fa_fog_b.w;\n                }\n                float _10928;\n                if (abs(_10819) < 0.001000000047497451305389404296875)\n                {\n                    _10928 = _10840;\n                }\n                else\n                {\n                    _10928 = (_10901 - _10868) / _10819;\n                }\n                tau += (_10750 * fast::max(_10928, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_714.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10738 - _714.fa_retro_b.x) / fast::max(_714.fa_retro_b.y - _714.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _714.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10981 = 1.0 - fa_tr_blend;\n        result /= float3(_10981);\n        _11042 *= _10981;\n    }\n    if (_714.fa_retro.x > 0.0)\n    {\n        float3 param_79 = result;\n        float3 _10998 = fa_retro_depth(param_79, _714, gl_FragCoord);\n        result = _10998;\n    }\n    out.fa_frag_color = float4(result, _11042);\n    return out;\n}\n\n",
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
            "inst_name": "_714",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2411",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8158",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _335)\n{\n    int _338 = int(_335.fa_skin_info.y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _335, thread uint& gl_VertexIndex)\n{\n    int _348 = fa_morph_header(fa_anim_header, _335);\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    float4 _357 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _367)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        float4 _419 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + int(gl_VertexIndex)) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _501 = tangent;\n    float3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(_335.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            float4 _533 = tangent;\n            float4 _535 = tangent;\n            float4 _540 = tangent;\n            float3 _542 = _540.xyz * rsqrt(fast::max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _335, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _335, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _97 = _89.fa_retro.x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        float2 _118 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        float2 _134 = (floor(((_119.xy / float2(_122)) * _118) + float2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _146;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread uint& gl_InstanceIndex, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float3 _788 = _574.world_pos;\n    fa_world_pos = _788;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    bool _600 = _89.fa_stereo.x > 0.5;\n    int _601;\n    if (_600)\n    {\n        _601 = int(gl_InstanceIndex) & 1;\n    }\n    else\n    {\n        _601 = 0;\n    }\n    bool _611 = _601 == 1;\n    float4x4 _612;\n    if (_611)\n    {\n        _612 = _89.fa_view_proj_r;\n    }\n    else\n    {\n        _612 = _89.fa_view_proj;\n    }\n    float4 _623 = _612 * float4(_788, 1.0);\n    float4 clip = _623;\n    float4 param_6 = _623;\n    float4 _626 = fa_retro_snap(param_6, _89);\n    clip = _626;\n    float2 param_7 = _574.uv;\n    float4 param_8 = _626;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _89);\n    float inside = 1.0;\n    if (_600)\n    {\n        float _644 = _611 ? 1.0 : (-1.0);\n        float4 _801 = clip;\n        inside = _801.w + (_644 * _801.x);\n        _801.x = (0.5 * _801.x) + ((0.5 * _644) * _801.w);\n        clip = _801;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_skin& _335 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _335, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _89, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, gl_InstanceIndex, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_714",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2411",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8158",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _346)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_346.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _359 = int(_346.fa_skin_layout.x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = as_type<float>(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            float4 _492 = float4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _79)\n{\n    float3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * _79.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _79)\n{\n    bool _86 = _79.fa_retro.x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        float2 _107 = float2(_79.fa_retro.x * _79.fa_retro.y, _79.fa_retro.x) * 0.5;\n        float4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        float2 _123 = (floor(((_108.xy / float2(_111)) * _107) + float2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _79)\n{\n    float2 _135;\n    if (_79.fa_retro.z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _79, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread uint& gl_InstanceIndex, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _79);\n    float3 _776 = _566.world_pos;\n    fa_world_pos = _776;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    bool _592 = _79.fa_stereo.x > 0.5;\n    int _593;\n    if (_592)\n    {\n        _593 = int(gl_InstanceIndex) & 1;\n    }\n    else\n    {\n        _593 = 0;\n    }\n    bool _604 = _593 == 1;\n    float4x4 _605;\n    if (_604)\n    {\n        _605 = _79.fa_view_proj_r;\n    }\n    else\n    {\n        _605 = _79.fa_view_proj;\n    }\n    float4 _616 = _605 * float4(_776, 1.0);\n    float4 clip = _616;\n    float4 param_6 = _616;\n    float4 _619 = fa_retro_snap(param_6, _79);\n    clip = _619;\n    float2 param_7 = _566.uv;\n    float4 param_8 = _619;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _79);\n    float inside = 1.0;\n    if (_592)\n    {\n        float _637 = _604 ? 1.0 : (-1.0);\n        float4 _793 = clip;\n        inside = _793.w + (_637 * _793.x);\n        _793.x = (0.5 * _793.x) + ((0.5 * _637) * _793.w);\n        clip = _793;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _79 [[buffer(0)]], constant fa_skin& _346 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _731 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _346);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _731;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _79, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, gl_InstanceIndex, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_714",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2411",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8158",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _372)\n{\n    int _597 = int(_372.fa_skin_info.y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _372, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _607 = fa_morph_header(fa_anim_header, _372);\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    float4 _616 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _626)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        float4 _678 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + int(gl_VertexIndex)) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _760 = tangent;\n    float3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(_372.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            float4 _792 = tangent;\n            float4 _794 = tangent;\n            float4 _799 = tangent;\n            float3 _801 = _799.xyz * rsqrt(fast::max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _372, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _372, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _372)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_372.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _385 = int(_372.fa_skin_layout.x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = as_type<float>(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            float4 _518 = float4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105)\n{\n    float3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * _105.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _105)\n{\n    bool _112 = _105.fa_retro.x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        float2 _133 = float2(_105.fa_retro.x * _105.fa_retro.y, _105.fa_retro.x) * 0.5;\n        float4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        float2 _149 = (floor(((_134.xy / float2(_137)) * _133) + float2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _105)\n{\n    float2 _161;\n    if (_105.fa_retro.z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread uint& gl_InstanceIndex, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _105);\n    float3 _1057 = _833.world_pos;\n    fa_world_pos = _1057;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    bool _859 = _105.fa_stereo.x > 0.5;\n    int _860;\n    if (_859)\n    {\n        _860 = int(gl_InstanceIndex) & 1;\n    }\n    else\n    {\n        _860 = 0;\n    }\n    bool _870 = _860 == 1;\n    float4x4 _871;\n    if (_870)\n    {\n        _871 = _105.fa_view_proj_r;\n    }\n    else\n    {\n        _871 = _105.fa_view_proj;\n    }\n    float4 _882 = _871 * float4(_1057, 1.0);\n    float4 clip = _882;\n    float4 param_6 = _882;\n    float4 _885 = fa_retro_snap(param_6, _105);\n    clip = _885;\n    float2 param_7 = _833.uv;\n    float4 param_8 = _885;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _105);\n    float inside = 1.0;\n    if (_859)\n    {\n        float _903 = _870 ? 1.0 : (-1.0);\n        float4 _1082 = clip;\n        inside = _1082.w + (_903 * _1082.x);\n        _1082.x = (0.5 * _1082.x) + ((0.5 * _903) * _1082.w);\n        clip = _1082;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _105 [[buffer(0)]], constant fa_skin& _372 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _372, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1017 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _372);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1017;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _105, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, gl_InstanceIndex, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_714",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2411",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8158",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _75)\n{\n    return _75.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _75)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _75)\n{\n    bool _83 = _75.fa_retro.x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75.fa_retro.x * _75.fa_retro.y, _75.fa_retro.x) * 0.5;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / float2(_108)) * _104) + float2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _75)\n{\n    float2 _132;\n    if (_75.fa_retro.z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _75, constant fa_vel_params& _343, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now(_75);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _75);\n    float3 _615 = _362.world_pos;\n    float4 _373 = float4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 _392 = _75.fa_view_proj * _373;\n    float4 clip = _392;\n    float4 param_6 = _392;\n    float4 _398 = fa_retro_snap(param_6, _75);\n    clip = _398;\n    float2 param_7 = _362.uv;\n    float4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _75);\n    fa_pre_depth = -(_75.fa_light_vp * _373).z;\n    fa_pre_r0 = float3(_75.fa_light_vp[0].x, _75.fa_light_vp[1].x, _75.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75.fa_light_vp[0].y, _75.fa_light_vp[1].y, _75.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75.fa_light_vp[0].z, _75.fa_light_vp[1].z, _75.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_347)\n    {\n        float4 _462 = float4(position, 1.0);\n        fa_vel_cur = float3((_343.fa_vel_vp * _373).xyw);\n        fa_vel_prev = float3((_343.fa_vel_prev_vp * float4((_615 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _75 [[buffer(0)]], constant fa_vel_params& _343 [[buffer(2)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _75, _343, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_material\n{\n    float4 glow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _215, thread float4& gl_FragCoord)\n{\n    float2 _220;\n    if (_215.fa_retro_b.z > 0.5)\n    {\n        _220 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _220 = uv;\n    }\n    return _220;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _198 = fa_linear_to_srgb(param);\n        c = _198;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _207 = fa_srgb_to_linear(param_1);\n            c = _207;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _215, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_215.fa_env_horizon.w));\n    float param = _215.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _273 = fa_tex_fix(param_2, param_3);\n    float4 _983 = base_t;\n    _983.x = _273.x;\n    _983.y = _273.y;\n    _983.z = _273.z;\n    base_t = _983;\n    float4 _288 = (_983 * _215.fa_base_color) * i.vertex_color;\n    float3 _926 = i.world_normal;\n    float2 _949 = float2(0.0);\n    if (_215.fa_maps.z > 0.5)\n    {\n        float param_4 = _215.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_215.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _326 = fa_tex_fix(param_6, param_7);\n        float3 m = (_326 * 2.0) - float3(1.0);\n        bool _334 = _215.fa_layers_f.w > 0.5;\n        bool _341;\n        if (_334)\n        {\n            _341 = _215.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _341 = _334;\n        }\n        if (_341)\n        {\n            _949 = m.xy;\n        }\n        else\n        {\n            float3 _350 = m;\n            float2 _352 = _350.xy * _215.fa_maps.x;\n            float3 _991 = _350;\n            _991.x = _352.x;\n            _991.y = _352.y;\n            m = _991;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _991;\n            _926 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_215.fa_env_horizon.w));\n    float param_10 = _215.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _383 = fa_tex_fix(param_12, param_13);\n    float4 _994 = mrt;\n    _994.x = _383.x;\n    _994.y = _383.y;\n    _994.z = _383.z;\n    mrt = _994;\n    float4 _415 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_215.fa_env_horizon.w));\n    float param_14 = _215.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _415.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _427 = fa_tex_fix(param_16, param_17);\n    float param_18 = _215.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_215.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _459 = fa_tex_fix(param_20, param_21);\n    float _931 = _215.fa_layers_a.x;\n    float _932 = _215.fa_layers_a.y;\n    float _935 = _215.fa_layers_a.z;\n    float _934 = _215.fa_layers_b.w;\n    float _937 = _215.fa_layers_c.x;\n    if (_215.fa_layers_c.z > 0.5)\n    {\n        if (mod(_215.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _931 *= _427.y;\n            _932 *= _427.z;\n            _934 *= _415.w;\n        }\n        if (_215.fa_layers_c.z > 1.5)\n        {\n            _935 *= mrt.x;\n            _937 *= mrt.w;\n        }\n    }\n    return Surface{ _288.xyz, _288.w, _926, fast::clamp(_215.fa_pbr.x * _383.z, 0.0, 1.0), fast::clamp(_215.fa_pbr.y * _383.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_215.fa_maps.y * (_427.x - 1.0)), _215.fa_emissive.xyz + (_215.fa_model_emissive.xyz * _459), _931, _932, _215.fa_layers_b.xyz, _934, _935, _215.fa_layers_a.w, _937, _215.fa_layers_c.y, _215.fa_layers_d.xyz, _215.fa_tr_a.x, _215.fa_tr_a.y, _215.fa_tr_b.xyz, _215.fa_tr_a.z, _215.fa_layers_e.x, _215.fa_layers_e.y, _215.fa_layers_e.z, _215.fa_layers_f.xyz, _215.fa_layers_e.w, _949 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, constant fa_material& _135)\n{\n    s.emission += (_135.glow.xyz * _135.glow.w);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _215 [[buffer(1)]], constant fa_material& _135 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _797 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _797 = -_797;\n    }\n    float2 param = in.fa_uv;\n    float2 _629 = fa_retro_uv(param, _215, gl_FragCoord);\n    bool _637 = _215.fa_stereo_px.x > 0.0;\n    bool _645;\n    if (_637)\n    {\n        _645 = gl_FragCoord.x >= _215.fa_stereo_px.x;\n    }\n    else\n    {\n        _645 = _637;\n    }\n    float4 _646;\n    if (_645)\n    {\n        _646 = _215.fa_camera_pos_r;\n    }\n    else\n    {\n        _646 = _215.fa_camera_pos;\n    }\n    float3 _659 = fast::normalize(_646.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _797, in.fa_world_tangent, _629, in.fa_vertex_color, _659, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _797, in.fa_world_tangent, _629, in.fa_vertex_color, _659, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _215, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, _135);\n    float3 _674 = fast::normalize(param_3.normal);\n    float3 _689 = fast::normalize(float3(dot(in.fa_pre_r0, _674), dot(in.fa_pre_r1, _674), dot(in.fa_pre_r2, _674)));\n    float _701 = _689.z;\n    float2 e = _689.xy / float2((abs(_689.x) + abs(_689.y)) + abs(_701));\n    if (_701 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _744 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _751;\n    if (_744)\n    {\n        _751 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _751 = _744;\n    }\n    if (_751)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _361)\n{\n    int _364 = int(_361.fa_skin_info.y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex)\n{\n    int _374 = fa_morph_header(fa_anim_header, _361);\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    float4 _383 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _393)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        float4 _445 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + int(gl_VertexIndex)) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _527 = tangent;\n    float3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(_361.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            float4 _559 = tangent;\n            float4 _561 = tangent;\n            float4 _566 = tangent;\n            float3 _568 = _566.xyz * rsqrt(fast::max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _112)\n{\n    return _112.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _112)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _112.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _112)\n{\n    bool _119 = _112.fa_retro.x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        float2 _140 = float2(_112.fa_retro.x * _112.fa_retro.y, _112.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _112)\n{\n    float2 _168;\n    if (_112.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _595 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _604)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _647 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + int(gl_VertexIndex)) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _652.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex)\n{\n    int _688 = int(_361.fa_skin_info.z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _361);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _112, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex, constant fa_vel_params& _797, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = _797.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now(_112);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _112);\n    float3 _1091 = _816.world_pos;\n    float4 _827 = float4(_1091, 1.0);\n    fa_world_pos = _1091;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    float4 _846 = _112.fa_view_proj * _827;\n    float4 clip = _846;\n    float4 param_6 = _846;\n    float4 _852 = fa_retro_snap(param_6, _112);\n    clip = _852;\n    float2 param_7 = _816.uv;\n    float4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _112);\n    fa_pre_depth = -(_112.fa_light_vp * _827).z;\n    fa_pre_r0 = float3(_112.fa_light_vp[0].x, _112.fa_light_vp[1].x, _112.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_112.fa_light_vp[0].y, _112.fa_light_vp[1].y, _112.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_112.fa_light_vp[0].z, _112.fa_light_vp[1].z, _112.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_801)\n    {\n        float4 _915 = float4(position, 1.0);\n        fa_vel_cur = float3((_797.fa_vel_vp * _827).xyw);\n        fa_vel_prev = float3((_797.fa_vel_prev_vp * float4((_1091 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _112 [[buffer(0)]], constant fa_vel_params& _797 [[buffer(2)]], constant fa_skin& _361 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _112, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex, _797, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _375)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_375.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _387 = int(_375.fa_skin_layout.x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = as_type<float>(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            float4 _520 = float4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _105)\n{\n    return _105.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _105.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _105)\n{\n    bool _111 = _105.fa_retro.x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        float2 _132 = float2(_105.fa_retro.x * _105.fa_retro.y, _105.fa_retro.x) * 0.5;\n        float4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        float2 _148 = (floor(((_133.xy / float2(_136)) * _132) + float2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _105)\n{\n    float2 _160;\n    if (_105.fa_retro.z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _375, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_375.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _605 = int(_375.fa_skin_layout.x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = as_type<float>(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            float4 _737 = float4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _375, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _375, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _105, sampler fa_pal_smp, constant fa_skin& _375, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _855, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = _855.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now(_105);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _105);\n    float3 _1153 = _874.world_pos;\n    float4 _885 = float4(_1153, 1.0);\n    fa_world_pos = _1153;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    float4 _904 = _105.fa_view_proj * _885;\n    float4 clip = _904;\n    float4 param_6 = _904;\n    float4 _910 = fa_retro_snap(param_6, _105);\n    clip = _910;\n    float2 param_7 = _874.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _105);\n    fa_pre_depth = -(_105.fa_light_vp * _885).z;\n    fa_pre_r0 = float3(_105.fa_light_vp[0].x, _105.fa_light_vp[1].x, _105.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_105.fa_light_vp[0].y, _105.fa_light_vp[1].y, _105.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_105.fa_light_vp[0].z, _105.fa_light_vp[1].z, _105.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_859)\n    {\n        float4 _974 = float4(position, 1.0);\n        fa_vel_cur = float3((_855.fa_vel_vp * _885).xyw);\n        fa_vel_prev = float3((_855.fa_vel_prev_vp * float4((_1153 + (fa_prev_model(fa_pal_smp, _375, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _105 [[buffer(0)]], constant fa_vel_params& _855 [[buffer(2)]], constant fa_skin& _375 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1105 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _375);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1105;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _105, fa_pal_smp, _375, fa_prev_pal_tex, _855, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _406)\n{\n    int _847 = int(_406.fa_skin_info.y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _857 = fa_morph_header(fa_anim_header, _406);\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    float4 _866 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _876)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        float4 _928 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + int(gl_VertexIndex)) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1010 = tangent;\n    float3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(_406.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            float4 _1042 = tangent;\n            float4 _1044 = tangent;\n            float4 _1049 = tangent;\n            float3 _1051 = _1049.xyz * rsqrt(fast::max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _406, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_406.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _418 = int(_406.fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = as_type<float>(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            float4 _551 = float4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _136)\n{\n    return _136.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _136)\n{\n    float3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * _136.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _136)\n{\n    bool _142 = _136.fa_retro.x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        float2 _163 = float2(_136.fa_retro.x * _136.fa_retro.y, _136.fa_retro.x) * 0.5;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / float2(_167)) * _163) + float2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _136)\n{\n    float2 _191;\n    if (_136.fa_retro.z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_406.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _636 = int(_406.fa_skin_layout.x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = as_type<float>(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            float4 _768 = float4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1078 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1087)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1130 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + int(gl_VertexIndex)) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1135.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1171 = int(_406.fa_skin_info.z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _406);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _406, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _406, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _136, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1275, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = _1275.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now(_136);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _136);\n    float3 _1590 = _1294.world_pos;\n    float4 _1305 = float4(_1590, 1.0);\n    fa_world_pos = _1590;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    float4 _1324 = _136.fa_view_proj * _1305;\n    float4 clip = _1324;\n    float4 param_6 = _1324;\n    float4 _1330 = fa_retro_snap(param_6, _136);\n    clip = _1330;\n    float2 param_7 = _1294.uv;\n    float4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _136);\n    fa_pre_depth = -(_136.fa_light_vp * _1305).z;\n    fa_pre_r0 = float3(_136.fa_light_vp[0].x, _136.fa_light_vp[1].x, _136.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_136.fa_light_vp[0].y, _136.fa_light_vp[1].y, _136.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_136.fa_light_vp[0].z, _136.fa_light_vp[1].z, _136.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1279)\n    {\n        float4 _1393 = float4(position, 1.0);\n        fa_vel_cur = float3((_1275.fa_vel_vp * _1305).xyw);\n        fa_vel_prev = float3((_1275.fa_vel_prev_vp * float4((_1590 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _406, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _136 [[buffer(0)]], constant fa_vel_params& _1275 [[buffer(2)]], constant fa_skin& _406 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _406, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1546 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _406);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1546;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _136, fa_pal_tex, fa_pal_smp, _406, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1275, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_135",
            "msl_buffer_n": 5
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_215",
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
