{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "5c318d801aa107855a5d20a6b3635804b50d78bb15df7b3f4dcccb4f9458d420",
  "slang": "metal_macos",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _57)\n{\n    bool _66 = _57.fa_retro.x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57.fa_retro.x * _57.fa_retro.y, _57.fa_retro.x) * 0.5;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / float2(_91)) * _87) + float2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _57)\n{\n    float2 _115;\n    if (_57.fa_retro.z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread uint& gl_InstanceIndex, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57);\n    float3 _476 = _278.world_pos;\n    fa_world_pos = _476;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    bool _304 = _57.fa_stereo.x > 0.5;\n    int _305;\n    if (_304)\n    {\n        _305 = int(gl_InstanceIndex) & 1;\n    }\n    else\n    {\n        _305 = 0;\n    }\n    bool _316 = _305 == 1;\n    float4x4 _317;\n    if (_316)\n    {\n        _317 = _57.fa_view_proj_r;\n    }\n    else\n    {\n        _317 = _57.fa_view_proj;\n    }\n    float4 _329 = _317 * float4(_476, 1.0);\n    float4 clip = _329;\n    float4 param_6 = _329;\n    float4 _332 = fa_retro_snap(param_6, _57);\n    clip = _332;\n    float2 param_7 = _278.uv;\n    float4 param_8 = _332;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _57);\n    float inside = 1.0;\n    if (_304)\n    {\n        float _350 = _316 ? 1.0 : (-1.0);\n        float4 _481 = clip;\n        inside = _481.w + (_350 * _481.x);\n        _481.x = (0.5 * _481.x) + ((0.5 * _350) * _481.w);\n        clip = _481;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _57 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, gl_InstanceIndex, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct fa_material\n{\n    float dark;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float skyAmount;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n};\n\nconstant spvUnsafeArray<float, 63> _4541 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _518, thread float4& gl_FragCoord)\n{\n    float2 _5956;\n    if (_518.fa_retro_b.z > 0.5)\n    {\n        _5956 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5956 = uv;\n    }\n    return _5956;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1470 = _518.fa_cl_info.x < 0.0;\n    bool _1477;\n    if (!_1470)\n    {\n        _1477 = _518.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1477 = _1470;\n    }\n    bool _1485;\n    if (!_1477)\n    {\n        _1485 = _518.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1485 = _1477;\n    }\n    bool _1492;\n    if (!_1485)\n    {\n        _1492 = _518.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1492 = _1485;\n    }\n    bool _1499;\n    if (!_1492)\n    {\n        _1499 = _518.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1499 = _1492;\n    }\n    if (_1499)\n    {\n        return float4(0.0);\n    }\n    float4 _1509 = float4(world_pos, 1.0);\n    float _1515 = dot(_518.fa_cl_vpw, _1509);\n    if (!(_1515 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1537 = float2(dot(_518.fa_cl_vpx, _1509), dot(_518.fa_cl_vpy, _1509)) / float2(_1515);\n    int _1541 = int(_518.fa_cl_grid.x);\n    int _1545 = int(_518.fa_cl_grid.y);\n    int param = (int(_518.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_518.fa_cl_fwd.xyz, world_pos) + _518.fa_cl_fwd.w, _518.fa_cl_grid.w) / _518.fa_cl_grid.w) * _518.fa_cl_grid.z)), 0, int(_518.fa_cl_info.y) - 1) * _1545) + clamp(int(floor(((_1537.y * 0.5) + 0.5) * _518.fa_cl_grid.y)), 0, _1545 - 1)) * _1541)) + clamp(int(floor(((_1537.x * 0.5) + 0.5) * _518.fa_cl_grid.x)), 0, _1541 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1621 = fa_cluster_texel(param, _518, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1621.x), int(_1621.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _5535 = dot(_518.fa_ct_fwd.xyz, world_pos) + _518.fa_ct_fwd.w;\n    float _5538 = fwidth(_5535);\n    bool _5541 = _518.fa_ct_b.y > 0.5;\n    bool _5548;\n    if (!_5541)\n    {\n        _5548 = _518.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _5548 = _5541;\n    }\n    if (_5548)\n    {\n        fa_rt_slope = fast::min(1.5 * _5538, 0.100000001490116119384765625 * _5535);\n    }\n    fa_cl_ndir = int(_518.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5564 = fa_cluster_lookup(param, _518, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _5564.x;\n    fa_cl_local = _5564.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _5940 = fa_linear_to_srgb(param);\n        c = _5940;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _5948 = fa_srgb_to_linear(param_1);\n            c = _5948;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _399;\n    if (bool(i.front_facing))\n    {\n        _399 = i.world_normal;\n    }\n    else\n    {\n        _399 = -i.world_normal;\n    }\n    float3 _423 = fast::normalize(i.world_tangent.xyz - (_399 * dot(_399, i.world_tangent.xyz)));\n    float3 _451 = fast::normalize(((_423 * m.x) + ((cross(_399, _423) * i.world_tangent.w) * m.y)) + (_399 * m.z));\n    float3 _454;\n    if (bool(i.front_facing))\n    {\n        _454 = _451;\n    }\n    else\n    {\n        _454 = -_451;\n    }\n    return _454;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _518, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_518.fa_env_horizon.w));\n    float param = _518.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6102 = fa_tex_fix(param_2, param_3);\n    float4 _8227 = base_t;\n    _8227.x = _6102.x;\n    _8227.y = _6102.y;\n    _8227.z = _6102.z;\n    base_t = _8227;\n    float4 _6116 = (_8227 * _518.fa_base_color) * i.vertex_color;\n    float3 _7988 = i.world_normal;\n    float2 _8011 = float2(0.0);\n    if (_518.fa_maps.z > 0.5)\n    {\n        float param_4 = _518.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_518.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6152 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6152 * 2.0) - float3(1.0);\n        bool _6159 = _518.fa_layers_f.w > 0.5;\n        bool _6166;\n        if (_6159)\n        {\n            _6166 = _518.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _6166 = _6159;\n        }\n        if (_6166)\n        {\n            _8011 = m.xy;\n        }\n        else\n        {\n            float3 _6175 = m;\n            float2 _6177 = _6175.xy * _518.fa_maps.x;\n            float3 _8235 = _6175;\n            _8235.x = _6177.x;\n            _8235.y = _6177.y;\n            m = _8235;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _8235;\n            _7988 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_518.fa_env_horizon.w));\n    float param_10 = _518.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6207 = fa_tex_fix(param_12, param_13);\n    float4 _8238 = mrt;\n    _8238.x = _6207.x;\n    _8238.y = _6207.y;\n    _8238.z = _6207.z;\n    mrt = _8238;\n    float4 _6237 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_518.fa_env_horizon.w));\n    float param_14 = _518.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _6237.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6248 = fa_tex_fix(param_16, param_17);\n    float param_18 = _518.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_518.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6280 = fa_tex_fix(param_20, param_21);\n    float _7993 = _518.fa_layers_a.x;\n    float _7994 = _518.fa_layers_a.y;\n    float _7997 = _518.fa_layers_a.z;\n    float _7996 = _518.fa_layers_b.w;\n    float _7999 = _518.fa_layers_c.x;\n    if (_518.fa_layers_c.z > 0.5)\n    {\n        if (mod(_518.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _7993 *= _6248.y;\n            _7994 *= _6248.z;\n            _7996 *= _6237.w;\n        }\n        if (_518.fa_layers_c.z > 1.5)\n        {\n            _7997 *= mrt.x;\n            _7999 *= mrt.w;\n        }\n    }\n    return Surface{ _6116.xyz, _6116.w, _7988, fast::clamp(_518.fa_pbr.x * _6207.z, 0.0, 1.0), fast::clamp(_518.fa_pbr.y * _6207.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_518.fa_maps.y * (_6248.x - 1.0)), _518.fa_emissive.xyz + (_518.fa_model_emissive.xyz * _6280), _7993, _7994, _518.fa_layers_b.xyz, _7996, _7997, _518.fa_layers_a.w, _7999, _518.fa_layers_c.y, _518.fa_layers_d.xyz, _518.fa_tr_a.x, _518.fa_tr_a.y, _518.fa_tr_b.xyz, _518.fa_tr_a.z, _518.fa_layers_e.x, _518.fa_layers_e.y, _518.fa_layers_e.z, _518.fa_layers_f.xyz, _518.fa_layers_e.w, _8011 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1701 = rect.zw - rect.xy;\n    float2 _1705 = _1701 * atlas;\n    float2 _1709 = ddx * _1705;\n    float2 _1713 = ddy * _1705;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1701)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1709, _1709), dot(_1713, _1713)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1746 = _518.fa_counts.y < 0.5;\n    bool _1753;\n    if (!_1746)\n    {\n        _1753 = _518.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1753 = _1746;\n    }\n    if (_1753)\n    {\n        return;\n    }\n    float3 _1759 = dfdx(world_pos);\n    float3 _1762 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1766 = fa_cluster_texel(param, _518, fa_light_tex, fa_shadow_smp);\n    int _1770 = int(_1766.w);\n    if (_1770 < 1)\n    {\n        return;\n    }\n    int _1780 = int(_518.fa_counts.y + 0.5);\n    int param_1 = _1780;\n    float4 _1784 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1787 = _1784.yz;\n    int _1791 = int(_1784.w);\n    int param_2 = _1780 + 1;\n    float4 _1796 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1797 = _1796.x;\n    int _1803 = int(_518.fa_counts.w + 0.5) - 1;\n    int _1807 = int(_1766.z);\n    float3 _2072;\n    for (int k = 0; k < _1770; k++)\n    {\n        int _1820 = _1807 + k;\n        int param_3 = _1791 + (_1820 >> 2);\n        int _1837 = (_1780 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1820 & 3]) * 7);\n        int param_4 = _1837 + 6;\n        float4 _1842 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1842.w + 0.5) >> _1803) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1837;\n        float4 _1857 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1837 + 1;\n        float4 _1862 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1837 + 2;\n        float4 _1867 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _1870 = _1857.xyz;\n        float _1875 = dot(_1870, world_pos) + _1857.w;\n        float3 _1877 = _1862.xyz;\n        float _1882 = dot(_1877, world_pos) + _1862.w;\n        float3 _1884 = _1867.xyz;\n        float _1889 = dot(_1884, world_pos) + _1867.w;\n        bool _1894 = abs(_1875) > 0.5;\n        bool _1902;\n        if (!_1894)\n        {\n            _1902 = abs(_1882) > 0.5;\n        }\n        else\n        {\n            _1902 = _1894;\n        }\n        bool _1910;\n        if (!_1902)\n        {\n            _1910 = abs(_1889) > 0.5;\n        }\n        else\n        {\n            _1910 = _1902;\n        }\n        if (_1910)\n        {\n            continue;\n        }\n        float _1925 = fast::clamp(dot(geo_normal, fast::normalize(_1884)) * _1842.z, 0.0, 1.0);\n        if (_1925 <= 0.0)\n        {\n            continue;\n        }\n        float _1945 = (fast::clamp((0.5 - abs(_1889)) * 10.0, 0.0, 1.0) * _1925) * _1842.x;\n        float2 _1953 = float2(_1875 + 0.5, 0.5 - _1882);\n        float2 _1963 = float2(dot(_1870, _1759), dot(_1877, _1759));\n        float2 _1973 = float2(dot(_1870, _1762), dot(_1877, _1762));\n        int param_8 = _1837 + 5;\n        float4 _1978 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1837 + 3;\n        float4 _1983 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1837 + 4;\n        float4 _1988 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _1978.xyz;\n        bool _1998 = _1983.z > _1983.x;\n        if (_1998)\n        {\n            float4 param_11 = _1983;\n            float2 param_12 = _1953;\n            float2 param_13 = _1787;\n            float2 param_14 = _1963;\n            float2 param_15 = _1973;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1797 > 0.5) && (_1797 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2024 = fa_dc_to_linear(param_16);\n                float4 _8089 = tx;\n                _8089.x = _2024.x;\n                _8089.y = _2024.y;\n                _8089.z = _2024.z;\n                tx = _8089;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_1945 * tex_a) * _1978.w, 0.0, 1.0)));\n        if (_1988.z > _1988.x)\n        {\n            float4 param_17 = _1988;\n            float2 param_18 = _1953;\n            float2 param_19 = _1787;\n            float2 param_20 = _1963;\n            float2 param_21 = _1973;\n            float4 _2068 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1797 > 1.5)\n            {\n                float3 param_22 = _2068.xyz;\n                float3 _2078 = fa_dc_to_srgb(param_22);\n                _2072 = _2078;\n            }\n            else\n            {\n                _2072 = _2068.xyz;\n            }\n            float3 _2087 = (_2072 * 2.0) - float3(1.0);\n            float2 _2092 = _2087.xy * _1842.y;\n            float3 _2114 = (fast::normalize(_1870) * _2092.x) + (fast::normalize(_1877) * _2092.y);\n            float3 _2117 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2117, fast::normalize((_2117 * fast::max(_2087.z, 0.0500000007450580596923828125)) + (_2114 - (_2117 * dot(_2117, _2114)))), float3(fast::clamp(_1945 * (_1998 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _6611 = ix < org.x;\n    bool _6620;\n    if (!_6611)\n    {\n        _6620 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6620 = _6611;\n    }\n    bool _6628;\n    if (!_6620)\n    {\n        _6628 = iz < org.y;\n    }\n    else\n    {\n        _6628 = _6620;\n    }\n    bool _6637;\n    if (!_6628)\n    {\n        _6637 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6637 = _6628;\n    }\n    if (_6637)\n    {\n        return 0.0;\n    }\n    int _6647 = ((ix & 31) * 32) + (iz & 31);\n    int _6652 = base + (_6647 >> 2);\n    float4 _6663 = fa_light_tex.read(uint2(int2(_6652 & 1023, _6652 >> 10)), 0);\n    int _6666 = _6647 & 3;\n    float _6670;\n    if (_6666 == 0)\n    {\n        _6670 = _6663.x;\n    }\n    else\n    {\n        float _6678;\n        if (_6666 == 1)\n        {\n            _6678 = _6663.y;\n        }\n        else\n        {\n            float _6686;\n            if (_6666 == 2)\n            {\n                _6686 = _6663.z;\n            }\n            else\n            {\n                _6686 = _6663.w;\n            }\n            _6678 = _6686;\n        }\n        _6670 = _6678;\n    }\n    return float(y < (_6670 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_518.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _6716 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _6721 = _6716.xz - float2(0.5);\n    float2 _6724 = floor(_6721);\n    float2 _6728 = _6721 - _6724;\n    int _6732 = int(_6724.x);\n    int _6736 = int(_6724.y);\n    int _6740 = int(_518.fa_weather3.x);\n    int2 _6748 = int2(int(_518.fa_weather3.y), int(_518.fa_weather3.z));\n    int param = _6732;\n    int param_1 = _6736;\n    float _6756 = _6716.y;\n    float param_2 = _6756;\n    int param_3 = _6740;\n    int2 param_4 = _6748;\n    int _6764 = _6732 + 1;\n    int param_5 = _6764;\n    int param_6 = _6736;\n    float param_7 = _6756;\n    int param_8 = _6740;\n    int2 param_9 = _6748;\n    int _6778 = _6736 + 1;\n    int param_10 = _6732;\n    int param_11 = _6778;\n    float param_12 = _6756;\n    int param_13 = _6740;\n    int2 param_14 = _6748;\n    int param_15 = _6764;\n    int param_16 = _6778;\n    float param_17 = _6756;\n    int param_18 = _6740;\n    int2 param_19 = _6748;\n    float _6808 = _6728.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _6808), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _6808), _6728.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _518)\n{\n    return _518.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _6398 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _6408 = _6398 + float3(dot(_6398, _6398.yzx + float3(33.3300018310546875)));\n    return fract((_6408.x + _6408.y) * _6408.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _6422 = floor(p);\n    float2 _6425 = fract(p);\n    float2 _6433 = (_6425 * _6425) * (float2(3.0) - (_6425 * 2.0));\n    float2 _6438 = mod(_6422, float2(period));\n    float2 _6445 = mod(_6422 + float2(1.0), float2(period));\n    float2 param = _6438;\n    float2 param_1 = float2(_6445.x, _6438.y);\n    float _6457 = _6433.x;\n    float2 param_2 = float2(_6438.x, _6445.y);\n    float2 param_3 = _6445;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6457), mix(fa_hash21(param_2), fa_hash21(param_3), _6457), _6433.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _518)\n{\n    float _6500 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6500 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _6508 = xz * 3.0;\n    float2 _6514 = mod(floor(_6508), float2(3840.0));\n    float2 param = _6514 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _6532 = fract(_6508) - float2(0.5);\n    float2 param_1 = _6514 + float2(3.0);\n    float2 param_2 = _6514 + float2(29.0);\n    float2 _6550 = _6532 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _6514 + float2(17.0);\n    float _6562 = fract((_518.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _6565 = length(_6550);\n    float _6570 = _6565 - (_6562 * 0.3499999940395355224609375);\n    return (_6550 / float2(fast::max(_6565, 9.9999997473787516355514526367188e-05))) * ((sin(_6570 * 70.0) * (((1.0 - _6562) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6570)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_6532.x), abs(_6532.y))))) * _6500);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _6824 = fast::clamp(_518.fa_weather.x, 0.0, 1.0);\n    float wet = _6824;\n    float _6828 = fast::clamp(_518.fa_weather.y, 0.0, 1.0);\n    float snow = _6828;\n    float _6832 = fast::clamp(_518.fa_weather.w, 0.0, 1.0);\n    float pud = _6832;\n    if (((_6824 <= 0.0) && (_6828 <= 0.0)) && (_6832 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _6850 = 1.0 - fa_shelter(param, _518, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _6852 = wet;\n    float _6853 = _6852 * _6850;\n    wet = _6853;\n    float _6855 = snow;\n    float _6856 = _6855 * _6850;\n    snow = _6856;\n    float _6858 = pud;\n    float _6859 = _6858 * _6850;\n    pud = _6859;\n    if (((_6853 <= 0.0) && (_6856 <= 0.0)) && (_6859 <= 0.0))\n    {\n        return;\n    }\n    float3 _6874 = s.normal;\n    float _6878 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_6874).y);\n    float _6881 = s.metallic;\n    float _6883 = 1.0 - fast::clamp(_6881, 0.0, 1.0);\n    float _6887 = 1.0 - _6878;\n    float _6888 = wet * _6887;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _6888) * _6883));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _6888);\n    float _6911 = (0.300000011920928955078125 * _6888) * _6883;\n    if (_6911 > s.clearcoat)\n    {\n        s.clearcoat = _6911;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _6924;\n    if (pud > 0.0)\n    {\n        _6924 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _6924 = 0.0;\n    }\n    if (_6924 > 0.0)\n    {\n        float2 _6942 = fa_world_pos.xz + fa_weather_origin(_518);\n        float2 param_1 = _6942 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_6942 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _6976 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _6924) * _6887;\n        if (_6976 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_6976));\n            float _6991 = fast::clamp(_518.fa_weather2.x, 0.0, 1.0);\n            if (_6991 > 0.0)\n            {\n                float2 param_5 = _6942;\n                float param_6 = _6991;\n                float param_7 = fa_footprint;\n                float2 _7003 = fa_ripples(param_5, param_6, param_7, _518);\n                n += (float3(_7003.x, 0.0, _7003.y) * _6976);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _6976));\n            s.metallic *= (1.0 - _6976);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _6976);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _6976);\n            s.clearcoat = fast::max(s.clearcoat, _6976);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_518.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_6878 * 0.949999988079071044921875));\n    s.metallic *= _6887;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _6878);\n    s.clearcoat *= _6887;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(thread int& fa_cl_ndir, thread int& fa_cl_local)\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_no_light()\n{\n    return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, 0 };\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_518.fa_cl_info.x) + int(_518.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _518, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _518)\n{\n    return li * ((_518.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _518) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _5505;\n    if (fa_lm.z > 0.5)\n    {\n        _5505 = 0.0;\n    }\n    else\n    {\n        _5505 = 1.0 - fast::clamp(_518.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _5516 = _5505 < 1.0;\n    bool _5522;\n    if (_5516)\n    {\n        int param = li;\n        _5522 = fa_light_baked(param, _518, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _5522 = _5516;\n    }\n    return _5522 ? _5505 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _696 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _709 = (c - (ru * hx)) - p;\n        float3 _715 = ru * (2.0 * hx);\n        float _721 = fast::max(dot(_715, _715), 9.9999999392252902907785028219223e-09);\n        float _725 = dot(_709, _715);\n        float t = fast::clamp((-_725) / _721, 0.0, 1.0);\n        if (_696)\n        {\n            float _740 = dot(r, _715);\n            float _746 = _721 - (_740 * _740);\n            if (abs(_746) > (9.9999997473787516355514526367188e-06 * _721))\n            {\n                t = fast::clamp(((dot(r, _709) * _740) - _725) / _746, 0.0, 1.0);\n            }\n        }\n        return (p + _709) + (_715 * t);\n    }\n    float3 q = p;\n    float _778 = dot(r, axis);\n    bool _786;\n    if (_696)\n    {\n        _786 = abs(_778) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _786 = _696;\n    }\n    if (_786)\n    {\n        float _796 = dot(c - p, axis) / _778;\n        if (_796 > 0.0)\n        {\n            q = p + (r * _796);\n        }\n    }\n    float3 _809 = q - c;\n    float2 xy = float2(dot(_809, ru), dot(_809, uu));\n    if (shape > 0.5)\n    {\n        float _824 = length(xy);\n        if (_824 > hx)\n        {\n            xy *= (hx / _824);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _616 = dot(d, right);\n    float _620 = dot(d, up);\n    float _631;\n    if (((_616 * _616) + (_620 * _620)) > 1.0000000133514319600180897396058e-10)\n    {\n        _631 = precise::atan2(_620, _616) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _631 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_631 - floor(_631)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _466 = abs(d);\n    float _468 = _466.x;\n    float _470 = _466.y;\n    bool _471 = _468 >= _470;\n    bool _479;\n    if (_471)\n    {\n        _479 = _468 >= _466.z;\n    }\n    else\n    {\n        _479 = _471;\n    }\n    int _480;\n    if (_479)\n    {\n        _480 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _494;\n        if (_470 >= _466.z)\n        {\n            _494 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _494 = (d.z > 0.0) ? 4 : 5;\n        }\n        _480 = _494;\n    }\n    return _480;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _862 = fa_light_base(param, _518);\n    bool _866 = _518.fa_ambient.w > 4.5;\n    int param_1 = _862;\n    float4 _870 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _862 + 1;\n    float4 _875 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _878 = _875.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _890 = _866 && (_878 > 2.5);\n    fa_light_is_area = _890;\n    bool _892 = _878 < 0.5;\n    float3 l;\n    if (_892)\n    {\n        l = fast::normalize(_870.xyz);\n        if (_866)\n        {\n            int param_3 = _862 + 6;\n            float4 _906 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_906.z > 0.5)\n            {\n                int param_4 = _862 + 4;\n                float4 _916 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _862 + 5;\n                float4 _921 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _906.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _916.xyz) * _916.w, (-dot(world_pos, _921.xyz)) * _921.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _951 = _870.xyz;\n        float3 _953 = _951 - world_pos;\n        float3 to_light = _953;\n        float _956 = length(_953);\n        float reach = _956;\n        bool front = true;\n        if (_890)\n        {\n            int param_8 = _862 + 7;\n            reach = fast::max(_956 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _862 + 4;\n            float4 _980 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _862 + 5;\n            float4 _985 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _862 + 6;\n            float4 _990 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _991 = _990.w;\n            int param_12 = _862 + 2;\n            float3 _998 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1000 = _991 > 1.5;\n            bool _1008;\n            if (!_1000)\n            {\n                _1008 = dot(_998, to_light) < 0.0;\n            }\n            else\n            {\n                _1008 = _1000;\n            }\n            front = _1008;\n            float3 r = float3(0.0);\n            bool _1015 = _518.fa_stereo_px.x > 0.0;\n            bool _1026;\n            if (_1015)\n            {\n                _1026 = gl_FragCoord.x >= _518.fa_stereo_px.x;\n            }\n            else\n            {\n                _1026 = _1015;\n            }\n            float4 _1027;\n            if (_1026)\n            {\n                _1027 = _518.fa_camera_pos_r;\n            }\n            else\n            {\n                _1027 = _518.fa_camera_pos;\n            }\n            float3 _1040 = _1027.xyz - world_pos;\n            bool _1044 = dot(n, n) > 0.5;\n            bool _1052;\n            if (_1044)\n            {\n                _1052 = dot(_1040, _1040) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1052 = _1044;\n            }\n            if (_1052)\n            {\n                r = reflect(-fast::normalize(_1040), fast::normalize(n));\n            }\n            float3 param_13 = _951;\n            float3 param_14 = _998;\n            float3 param_15 = _980.xyz;\n            float3 param_16 = _985.xyz;\n            float param_17 = _980.w;\n            float param_18 = _985.w;\n            float param_19 = _991;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1088 = length(to_light);\n        dist = _1088;\n        l = to_light / float3(fast::max(_1088, 9.9999997473787516355514526367188e-05));\n        float _1102 = reach / fast::max(_870.w, 0.001000000047497451305389404296875);\n        float _1108 = fast::clamp(1.0 - (_1102 * _1102), 0.0, 1.0);\n        float _1110;\n        if (front)\n        {\n            _1110 = _1108 * _1108;\n        }\n        else\n        {\n            _1110 = 0.0;\n        }\n        atten = _1110;\n        bool _1121 = _878 < 2.5;\n        if ((_878 > 1.5) && _1121)\n        {\n            int param_22 = _862 + 2;\n            float4 _1129 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1139 = _1129.w;\n            int param_23 = _862 + 3;\n            float4 _1144 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1145 = _1144.x;\n            float cos_inner = _1145;\n            if (_1145 > 1.5)\n            {\n                cos_inner = mix(_1139, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1139, cos_inner, dot(-l, fast::normalize(_1129.xyz)));\n        }\n        if (_866 && (_878 < 1.5))\n        {\n            int param_24 = _862 + 6;\n            float4 _1169 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1169.z > 0.5)\n            {\n                float3 _1177 = -to_light;\n                int param_25 = _862 + 4;\n                int param_26 = _862 + 5;\n                float3 _1191 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1195 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1204 = float3(dot(_1177, _1191), dot(_1177, _1195), dot(_1177, cross(_1191, _1195)));\n                float3 param_27 = _1204;\n                int _1208 = fa_cube_face(param_27);\n                int param_28 = _1208;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1235 = float2(dot(_1204, cross(param_29, param_30)), dot(_1204, param_30)) / float2(fast::max(dot(_1204, param_29), 9.9999997473787516355514526367188e-05));\n                int _1239 = _1208 / 3;\n                float2 param_31 = _1169.xy + (float2(float(_1208 - (_1239 * 3)), float(_1239)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1235.x), 0.5 - (0.5 * _1235.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _862 + 7;\n            float4 _1269 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1269.z > 0.5)\n            {\n                int param_34 = _862 + 2;\n                int param_35 = _862 + 4;\n                int param_36 = _862 + 5;\n                float2 param_37 = _1269.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_866 && _1121)\n            {\n                int param_42 = _862 + 6;\n                float4 _1316 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _862 + 7;\n                float4 _1321 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1324 = _1316.z > 0.5;\n                bool _1331;\n                if (!_1324)\n                {\n                    _1331 = _1321.z > 0.5;\n                }\n                else\n                {\n                    _1331 = _1324;\n                }\n                if (_1331)\n                {\n                    int param_44 = _862 + 2;\n                    float4 _1338 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1342 = fast::normalize(_1338.xyz);\n                    int param_45 = _862 + 4;\n                    float4 _1347 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _862 + 5;\n                    float4 _1352 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1324)\n                    {\n                        float3 _1360 = -to_light;\n                        float _1367 = _1338.w;\n                        float _1383 = 0.5 / fast::max(dot(_1360, _1342) * (sqrt(fast::max(1.0 - (_1367 * _1367), 0.0)) / fast::max(_1367, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1316.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1360, _1347.xyz) * _1383), 0.5 - (dot(_1360, _1352.xyz) * _1383));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1321.z > 0.5)\n                    {\n                        float2 param_49 = _1321.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1342;\n                        float3 param_52 = _1347.xyz;\n                        float3 param_53 = _1352.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _7759 = _875.xyz * atten;\n    if (_866)\n    {\n        _7759 *= fa_light_tint;\n    }\n    int _1452;\n    if (_892)\n    {\n        _1452 = 0;\n    }\n    else\n    {\n        _1452 = ((_878 > 1.5) && (_878 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _7759, atten, 1.0, dist, _1452 };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_unshadowed(thread const int& n, thread const SurfaceInput& i, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _5763 = n < 0;\n    bool _5770;\n    if (!_5763)\n    {\n        _5770 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _5770 = _5763;\n    }\n    if (_5770)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5778 = fa_cl_light(param, _518, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    int param_1 = _5778;\n    float _5782 = fa_baked_keep(param_1, _518, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_5782 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5778;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _5798 = fa_light_sample_n(param_2, param_3, param_4, _518, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    return LightSample{ _5798.direction, _5798.color * _5782, _5798.attenuation * _5782, _5798.shadow, _5798._distance, _5798.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _518) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3438 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3441 = _3438.w > 0.5;\n    bool _3451;\n    if (_3441)\n    {\n        _3451 = abs(d - _3438.x) <= tol;\n    }\n    else\n    {\n        _3451 = _3441;\n    }\n    if (_3451)\n    {\n        best = fast::min(best, mod(floor(_3438.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2253 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2257;\n    if (conv.x < 0.5)\n    {\n        _2257 = _2253;\n    }\n    else\n    {\n        _2257 = (conv.y * conv.z) / (conv.z - (_2253 * (conv.z - conv.y)));\n    }\n    return _2257;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _518, thread float4& gl_FragCoord)\n{\n    float _2157;\n    if (gl_FragCoord.x >= _518.fa_stereo_px.x)\n    {\n        _2157 = _518.fa_stereo_px.x;\n    }\n    else\n    {\n        _2157 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2157, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _518, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2206, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2303 = fa_shadow_noise(_518, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2309 = float2(cos(_2303), sin(_2303));\n    float2 dir = _2309;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2318;\n        if (k < 0.0)\n        {\n            _2318 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2318 = k;\n        }\n        float _2337 = fast::clamp((_2318 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2356 = sqrt((float(i) + 0.5) * 0.0625) * _2337;\n            float2 param_3 = uv + (dir * (_2206.fa_shadow_bias.zw * _2356));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2370 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2370 < (zr - (_2356 * plane)))\n            {\n                sum += _2370;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2398 = sum / cnt;\n        float _2408;\n        if (k < 0.0)\n        {\n            _2408 = (-k) / fast::max(_2398, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2408 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2398, 0.0) * unit) * _2408) / texel_m, 1.5, 16.0);\n        dir = _2309;\n    }\n    float lit = 0.0;\n    int _2434 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2434; i_1++)\n    {\n        float _2453 = sqrt((float(i_1) + 0.5) / float(_2434)) * radius;\n        float2 param_7 = uv + (dir * (_2206.fa_shadow_bias.zw * _2453));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2453 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2434);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2206, texture2d<float> fa_shadow_tex)\n{\n    bool _2658 = _518.fa_pbr.z < 0.5;\n    bool _2665;\n    if (!_2658)\n    {\n        _2665 = _2206.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2665 = _2658;\n    }\n    if (_2665)\n    {\n        return 1.0;\n    }\n    int param = (int(_2206.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2678 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2679 = _2678.x;\n    if (_2679 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2688 = int(_2679 + 0.5);\n    int param_1 = _2688;\n    float4 _2692 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2688 + 1;\n    float4 _2697 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2700 = _2692.y;\n    if (_2700 > 0.0)\n    {\n        float _2717 = 1.0 - smoothstep(0.75 * _2700, _2700, length(world - _2206.fa_shadow_eye.xyz));\n        fade = _2717;\n        if (_2717 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2692.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2741 = (_2688 + 2) + (face * 6);\n    int param_4 = _2741;\n    int param_5 = _2741 + 1;\n    int param_6 = _2741 + 3;\n    float4 _2755 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2741 + 4;\n    float4 _2760 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2741 + 5;\n    float4 _2765 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2777 = _2765.x * fast::max(dot(_2755, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2782 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2805 = fast::clamp(dot(n, _2755.xyz), -1.0, 1.0);\n    float _2824 = fast::min(sqrt(1.0 - (_2805 * _2805)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2755, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2827 = _2697.y;\n    float _2829;\n    if (_2827 > 0.0)\n    {\n        _2829 = _2827;\n    }\n    else\n    {\n        _2829 = 1.5 * _2777;\n    }\n    float4 _2849 = float4(world + (n * (_2829 * sqrt(1.0 - (_2782 * _2782)))), 1.0);\n    float _2853 = dot(_2755, _2849);\n    float _2856 = _2765.y;\n    if (_2853 < _2856)\n    {\n        return 1.0;\n    }\n    float2 _2871 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2849), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2849)) / float2(_2853);\n    float _2873 = _2871.x;\n    bool _2876 = _2873 < _2760.x;\n    bool _2885;\n    if (!_2876)\n    {\n        _2885 = _2873 > _2760.z;\n    }\n    else\n    {\n        _2885 = _2876;\n    }\n    bool _2894;\n    if (!_2885)\n    {\n        _2894 = _2871.y < _2760.y;\n    }\n    else\n    {\n        _2894 = _2885;\n    }\n    bool _2903;\n    if (!_2894)\n    {\n        _2903 = _2871.y > _2760.w;\n    }\n    else\n    {\n        _2903 = _2894;\n    }\n    if (_2903)\n    {\n        return 1.0;\n    }\n    float _2909 = _2697.x;\n    float _2911;\n    if (_2909 > 0.0)\n    {\n        _2911 = _2909;\n    }\n    else\n    {\n        _2911 = 1.5 * _2777;\n    }\n    float2 param_9 = _2871;\n    float4 param_10 = _2760;\n    float param_11 = _2853 - (_2911 * (1.0 + (0.5 * _2824)));\n    float param_12 = _2777;\n    float param_13 = 1.0;\n    float param_14 = _2765.z * 0.25;\n    float param_15 = (_2777 * fast::min(_2824, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2856, _2765.z);\n    int param_17 = int(_2692.z + 0.5);\n    float param_18 = _2692.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _518, fa_shadow_smp, gl_FragCoord, _2206, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2206, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3471 = _518.fa_ct_b.w > 0.5;\n    bool _3477;\n    if (_3471)\n    {\n        _3477 = _518.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3477 = _3471;\n    }\n    bool _3483;\n    if (_3477)\n    {\n        _3483 = _2206.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3483 = _3477;\n    }\n    if (_3483)\n    {\n        int param = (int(_2206.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3495 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3496 = _3495.z;\n        if (_3496 > 0.5)\n        {\n            traced = true;\n            float _3509 = dot(_518.fa_ct_fwd.xyz, world) + _518.fa_ct_fwd.w;\n            float _3515 = ((0.00200000009499490261077880859375 * _3509) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3521 = float4(world, 1.0);\n            float _3526 = dot(_518.fa_ct_vpw, _3521);\n            if (_3526 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3543 = float2(dot(_518.fa_ct_vpx, _3521), dot(_518.fa_ct_vpy, _3521)) / float2(_3526);\n                float _3548 = (_3543.x * 0.5) + 0.5;\n                float _3552;\n                if (_518.fa_ct_a.y > 0.5)\n                {\n                    _3552 = (_3543.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3552 = 0.5 - (_3543.y * 0.5);\n                }\n                bool _3568 = _3548 >= 0.0;\n                bool _3574;\n                if (_3568)\n                {\n                    _3574 = _3548 < 1.0;\n                }\n                else\n                {\n                    _3574 = _3568;\n                }\n                bool _3580;\n                if (_3574)\n                {\n                    _3580 = _3552 >= 0.0;\n                }\n                else\n                {\n                    _3580 = _3574;\n                }\n                bool _3586;\n                if (_3580)\n                {\n                    _3586 = _3552 < 1.0;\n                }\n                else\n                {\n                    _3586 = _3580;\n                }\n                if (_3586)\n                {\n                    int2 _3593 = int2(_518.fa_ct_a.zw);\n                    int2 _3604 = clamp(int2(float2(_3548, _3552) * _518.fa_ct_a.zw), int2(0), _3593 - int2(1));\n                    float _3608;\n                    if (_3496 < 1.5)\n                    {\n                        _3608 = 1.0;\n                    }\n                    else\n                    {\n                        _3608 = (_3496 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3623 = fa_screen_tex.read(uint2(_3604), 0);\n                    bool _3626 = _3623.w > 0.5;\n                    bool _3636;\n                    if (_3626)\n                    {\n                        _3636 = abs(_3509 - _3623.x) <= _3515;\n                    }\n                    else\n                    {\n                        _3636 = _3626;\n                    }\n                    if (_3636)\n                    {\n                        best = mod(floor(_3623.z / _3608), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3604 + int2(-1);\n                        int2 param_2 = _3593;\n                        float param_3 = _3509;\n                        float param_4 = _3515;\n                        float param_5 = _3608;\n                        float param_6 = best;\n                        float _3662 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3662;\n                        int2 param_7 = _3604 + int2(0, -1);\n                        int2 param_8 = _3593;\n                        float param_9 = _3509;\n                        float param_10 = _3515;\n                        float param_11 = _3608;\n                        float param_12 = _3662;\n                        float _3677 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3677;\n                        int2 param_13 = _3604 + int2(1, -1);\n                        int2 param_14 = _3593;\n                        float param_15 = _3509;\n                        float param_16 = _3515;\n                        float param_17 = _3608;\n                        float param_18 = _3677;\n                        float _3692 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3692;\n                        int2 param_19 = _3604 + int2(-1, 0);\n                        int2 param_20 = _3593;\n                        float param_21 = _3509;\n                        float param_22 = _3515;\n                        float param_23 = _3608;\n                        float param_24 = _3692;\n                        float _3707 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3707;\n                        int2 param_25 = _3604 + int2(1, 0);\n                        int2 param_26 = _3593;\n                        float param_27 = _3509;\n                        float param_28 = _3515;\n                        float param_29 = _3608;\n                        float param_30 = _3707;\n                        float _3722 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3722;\n                        int2 param_31 = _3604 + int2(-1, 1);\n                        int2 param_32 = _3593;\n                        float param_33 = _3509;\n                        float param_34 = _3515;\n                        float param_35 = _3608;\n                        float param_36 = _3722;\n                        float _3737 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3737;\n                        int2 param_37 = _3604 + int2(0, 1);\n                        int2 param_38 = _3593;\n                        float param_39 = _3509;\n                        float param_40 = _3515;\n                        float param_41 = _3608;\n                        float param_42 = _3737;\n                        float _3752 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3752;\n                        int2 param_43 = _3604 + int2(1);\n                        int2 param_44 = _3593;\n                        float param_45 = _3509;\n                        float param_46 = _3515;\n                        float param_47 = _3608;\n                        float param_48 = _3752;\n                        float _3767 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3767;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3770 = !traced;\n    bool _3777;\n    if (!_3770)\n    {\n        _3777 = _518.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3777 = _3770;\n    }\n    if (_3777)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _518, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2206, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2206)\n{\n    float _2196;\n    if (i == 0)\n    {\n        _2196 = _2206.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2212;\n        if (i == 1)\n        {\n            _2212 = _2206.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2220;\n            if (i == 2)\n            {\n                _2220 = _2206.fa_shadow_split.z;\n            }\n            else\n            {\n                _2220 = _2206.fa_shadow_split.w;\n            }\n            _2212 = _2220;\n        }\n        _2196 = _2212;\n    }\n    return _2196;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _518, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2206, texture2d<float> fa_shadow_tex)\n{\n    float _2499 = fast::max(_2206.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2504 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2510 = sqrt(1.0 - (_2504 * _2504));\n    float _2518 = fast::min(_2510 / fast::max(_2504, 0.20000000298023223876953125), 4.0);\n    float _2523;\n    if (_2206.fa_shadow_bias.y > 0.0)\n    {\n        _2523 = _2206.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2523 = 1.5 * _2206.fa_shadow_info[ci].x;\n    }\n    float4 _2548 = _2206.fa_shadow_mat[ci] * float4(world + (n * (_2523 * _2510)), 1.0);\n    float _2555 = _2548.x;\n    bool _2558 = _2555 < _2206.fa_shadow_rect[ci].x;\n    bool _2567;\n    if (!_2558)\n    {\n        _2567 = _2555 > _2206.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2567 = _2558;\n    }\n    bool _2576;\n    if (!_2567)\n    {\n        _2576 = _2548.y < _2206.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2576 = _2567;\n    }\n    bool _2585;\n    if (!_2576)\n    {\n        _2585 = _2548.y > _2206.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2585 = _2576;\n    }\n    bool _2592;\n    if (!_2585)\n    {\n        _2592 = _2548.z > 1.0;\n    }\n    else\n    {\n        _2592 = _2585;\n    }\n    if (_2592)\n    {\n        return -1.0;\n    }\n    float _2600;\n    if (_2206.fa_shadow_bias.x > 0.0)\n    {\n        _2600 = _2206.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2600 = 1.5 * _2206.fa_shadow_info[ci].x;\n    }\n    float2 param = _2548.xy;\n    float4 param_1 = _2206.fa_shadow_rect[ci];\n    float param_2 = _2548.z - ((_2600 * (1.0 + (0.5 * _2518))) / _2499);\n    float param_3 = _2206.fa_shadow_info[ci].x;\n    float param_4 = _2499;\n    float param_5 = _2499 * 0.25;\n    float param_6 = ((_2206.fa_shadow_info[ci].x * fast::min(_2518, 3.0)) * 0.5) / _2499;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2206.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2206.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _518, fa_shadow_smp, gl_FragCoord, _2206, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _518, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2206, texture2d<float> fa_shadow_tex)\n{\n    if (_518.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2978 = int(_2206.fa_shadow_cfg.x + 0.5);\n    if (_2978 < 1)\n    {\n        return 1.0;\n    }\n    float _2993 = dot(world - _2206.fa_shadow_eye.xyz, _2206.fa_shadow_fwd.xyz);\n    int param = _2978 - 1;\n    if (_2993 > fa_shadow_split_at(param, _2206))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3005 = _2978 > 1;\n    bool _3012;\n    if (_3005)\n    {\n        _3012 = _2993 > _2206.fa_shadow_split.x;\n    }\n    else\n    {\n        _3012 = _3005;\n    }\n    if (_3012)\n    {\n        ci = 1;\n    }\n    bool _3016 = _2978 > 2;\n    bool _3023;\n    if (_3016)\n    {\n        _3023 = _2993 > _2206.fa_shadow_split.y;\n    }\n    else\n    {\n        _3023 = _3016;\n    }\n    if (_3023)\n    {\n        ci = 2;\n    }\n    bool _3027 = _2978 > 3;\n    bool _3034;\n    if (_3027)\n    {\n        _3034 = _2993 > _2206.fa_shadow_split.z;\n    }\n    else\n    {\n        _3034 = _3027;\n    }\n    if (_3034)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3045 = min(_2978, 4);\n    float _3086;\n    for (int c = ci; c < _3045; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3065 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _518, fa_shadow_smp, gl_FragCoord, _2206, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3065;\n            break;\n        }\n        if (_3065 < 0.0)\n        {\n            continue;\n        }\n        s = _3065;\n        ci = c;\n        if (_2206.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3086 = fa_shadow_split_at(param_5, _2206);\n            }\n            else\n            {\n                _3086 = _2206.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3105 = _2206.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2206) - _3086, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_2993 - (fa_shadow_split_at(param_7, _2206) - _3105)) / _3105, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3137;\n        if ((ci + 1) < _2978)\n        {\n            _3137 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3137 = 1.0;\n        }\n        s = mix(s, _3137, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _518, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2206, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3245 = _518.fa_ct_b.y > 0.5;\n    bool _3251;\n    if (_3245)\n    {\n        _3251 = _518.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3251 = _3245;\n    }\n    if (_3251)\n    {\n        float _3265 = dot(_518.fa_ct_fwd.xyz, fa_world_pos) + _518.fa_ct_fwd.w;\n        float4 _3273 = float4(fa_world_pos, 1.0);\n        float _3279 = dot(_518.fa_ct_vpw, _3273);\n        if (_3279 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3298 = float2(dot(_518.fa_ct_vpx, _3273), dot(_518.fa_ct_vpy, _3273)) / float2(_3279);\n            float _3303 = (_3298.x * 0.5) + 0.5;\n            float _3307;\n            if (_518.fa_ct_a.y > 0.5)\n            {\n                _3307 = (_3298.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3307 = 0.5 - (_3298.y * 0.5);\n            }\n            bool _3323 = _3303 >= 0.0;\n            bool _3329;\n            if (_3323)\n            {\n                _3329 = _3303 < 1.0;\n            }\n            else\n            {\n                _3329 = _3323;\n            }\n            bool _3335;\n            if (_3329)\n            {\n                _3335 = _3307 >= 0.0;\n            }\n            else\n            {\n                _3335 = _3329;\n            }\n            bool _3341;\n            if (_3335)\n            {\n                _3341 = _3307 < 1.0;\n            }\n            else\n            {\n                _3341 = _3335;\n            }\n            if (_3341)\n            {\n                float4 _3366 = fa_screen_tex.read(uint2(clamp(int2(float2(_3303, _3307) * _518.fa_ct_a.zw), int2(0), int2(_518.fa_ct_a.zw) - int2(1))), 0);\n                bool _3369 = _3366.w > 0.5;\n                bool _3385;\n                if (_3369)\n                {\n                    _3385 = abs(_3265 - _3366.x) <= (((0.00200000009499490261077880859375 * _3265) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3385 = _3369;\n                }\n                if (_3385)\n                {\n                    rt_hit = true;\n                    rt_vis = _3366.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3392 = !rt_hit;\n    bool _3399;\n    if (!_3392)\n    {\n        _3399 = _518.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3399 = _3392;\n    }\n    if (_3399)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _518, fa_shadow_smp, gl_FragCoord, _2206, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3415;\n        if (_518.fa_ct_b.z > 0.5)\n        {\n            _3415 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3415 = rt_vis;\n        }\n        return _3415;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2206, texture2d<float> fa_screen_tex)\n{\n    bool _5232 = _518.fa_ct_a.x < 0.5;\n    bool _5239;\n    if (!_5232)\n    {\n        _5239 = _2206.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5239 = _5232;\n    }\n    if (_5239)\n    {\n        return 1.0;\n    }\n    int param = (int(_2206.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5252 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5253 = _5252.y;\n    float len = _5253;\n    if (_5253 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5263 = _518.fa_stereo_px.x > 0.0;\n    bool _5271;\n    if (_5263)\n    {\n        _5271 = gl_FragCoord.x >= _518.fa_stereo_px.x;\n    }\n    else\n    {\n        _5271 = _5263;\n    }\n    float4 _5272;\n    if (_5271)\n    {\n        _5272 = _518.fa_camera_pos_r;\n    }\n    else\n    {\n        _5272 = _518.fa_camera_pos;\n    }\n    float _5283 = length(world - _5272.xyz);\n    float _5292 = 1.0 - smoothstep(0.5 * _518.fa_ct_b.x, _518.fa_ct_b.x, _5283);\n    if (_5292 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5298 = len;\n    float _5301 = fast::min(_5298, 0.89999997615814208984375 * dist);\n    len = _5301;\n    float _5306 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5283);\n    float _5311 = _5306 + (0.5 * _5301);\n    float3 _5317 = world + (gn * _5306);\n    float _5319 = fa_shadow_noise(_518, gl_FragCoord);\n    float occ = 0.0;\n    float _5380;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5334 = (float(k) + _5319) * 0.083333335816860198974609375;\n        float3 _5342 = _5317 + (l * (_5334 * len));\n        float4 _5348 = float4(_5342, 1.0);\n        float _5353 = dot(_518.fa_ct_vpw, _5348);\n        if (_5353 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5371 = float2(dot(_518.fa_ct_vpx, _5348), dot(_518.fa_ct_vpy, _5348)) / float2(_5353);\n        float _5375 = _5371.x * 0.5;\n        float _5376 = _5375 + 0.5;\n        if (_518.fa_ct_a.y > 0.5)\n        {\n            _5380 = (_5371.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5380 = 0.5 - (_5371.y * 0.5);\n        }\n        bool _5396 = _5376 < 0.0;\n        bool _5403;\n        if (!_5396)\n        {\n            _5403 = _5376 >= 1.0;\n        }\n        else\n        {\n            _5403 = _5396;\n        }\n        bool _5410;\n        if (!_5403)\n        {\n            _5410 = _5380 < 0.0;\n        }\n        else\n        {\n            _5410 = _5403;\n        }\n        bool _5417;\n        if (!_5410)\n        {\n            _5417 = _5380 >= 1.0;\n        }\n        else\n        {\n            _5417 = _5410;\n        }\n        if (_5417)\n        {\n            break;\n        }\n        float4 _5441 = fa_screen_tex.read(uint2(clamp(int2(float2(_5376, _5380) * _518.fa_ct_a.zw), int2(0), int2(_518.fa_ct_a.zw) - int2(1))), 0);\n        if (_5441.w < 0.5)\n        {\n            continue;\n        }\n        float _5459 = (dot(_518.fa_ct_fwd.xyz, _5342) + _518.fa_ct_fwd.w) - _5441.x;\n        if ((_5459 > _5306) && (_5459 < _5311))\n        {\n            occ = fast::max(occ, (1.0 - (_5334 * _5334)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5376, 0.5 - _5375), fast::min(_5380, 1.0 - _5380))));\n        }\n    }\n    return 1.0 - (occ * _5292);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2206, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _5590 = fa_baked_keep(param, _518, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_5590 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _518, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _5616 = fa_light_sample_n(param_2, param_3, param_4, _518, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _7940 = _5616.color;\n    float _7941 = _5616.attenuation;\n    float _7942 = _5616.shadow;\n    bool _5619 = _5616.type == 0;\n    if (_5619 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _5616.direction;\n        float _5630 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _518, fa_shadow_smp, gl_FragCoord, _2206, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _7942 = _5630;\n        _7940 *= _5630;\n    }\n    else\n    {\n        bool _5641 = _5616.type != 0;\n        bool _5647;\n        if (_5641)\n        {\n            _5647 = _7941 > 0.0;\n        }\n        else\n        {\n            _5647 = _5641;\n        }\n        if (_5647)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _518);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _5616.direction;\n            float _5666 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _518, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2206, fa_shadow_tex, fa_screen_tex);\n            _7942 = _5666;\n            _7940 *= _5666;\n        }\n    }\n    bool _5676 = _518.fa_ct_a.x > 0.5;\n    bool _5682;\n    if (_5676)\n    {\n        _5682 = _7941 > 0.0;\n    }\n    else\n    {\n        _5682 = _5676;\n    }\n    if (_5682)\n    {\n        float _5689;\n        if (_5619)\n        {\n            _5689 = 1000000000.0;\n        }\n        else\n        {\n            _5689 = _5616._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _5616.direction;\n        float param_18 = _5689;\n        float _5707 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _518, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2206, fa_screen_tex);\n        _7942 *= _5707;\n        _7940 *= _5707;\n    }\n    float _5720 = _7941;\n    float _5721 = _5720 * _5590;\n    _7941 = _5721;\n    float3 _5725 = _7940;\n    float3 _5726 = _5725 * _5590;\n    _7940 = _5726;\n    return LightSample{ _5616.direction, _5726, _5721, _7942, _5616._distance, _5616.type };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light(thread const int& n, thread const SurfaceInput& i, thread float& fa_rt_slope, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2206, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _5737 = n < 0;\n    bool _5744;\n    if (!_5737)\n    {\n        _5744 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _5744 = _5737;\n    }\n    if (_5744)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param, _518, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    LightSample _5759 = fa_light_shadowed(param_1, param_2, param_3, fa_rt_slope, _518, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2206, fa_shadow_tex, fa_world_pos, fa_screen_tex, fa_lm);\n    return _5759;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4466 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4474 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4477 = int(_4466);\n    int _4480 = int(_4474);\n    float _4490 = _4474 - float(_4480);\n    int _4546 = (_4477 * 9) + _4480;\n    int _4566 = ((_4477 + 1) * 9) + _4480;\n    return mix(mix(_4541[_4546], _4541[_4546 + 1], _4490), mix(_4541[_4566], _4541[_4566 + 1], _4490), _4466 - float(_4477));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _7771 = false;\n    float _7772 = 1.0;\n    float _7773 = 1.0;\n    float _7774 = 1.0;\n    float _7775 = 0.0;\n    float _7776 = 0.0;\n    float _7777 = 0.0;\n    float _7778 = 0.0;\n    float _7780 = 1.0;\n    bool _7781 = false;\n    float3 _7782 = float3(0.0);\n    float _7783 = 1.0;\n    float _7784 = 1.0;\n    float _7785 = 1.0;\n    float _7786 = 0.0;\n    float _7787 = 0.0;\n    float3 _7788 = float3(1.0, 0.0, 0.0);\n    float3 _7789 = float3(0.0, 0.0, 1.0);\n    float _7790 = 1.0;\n    float _7791 = 1.0;\n    bool _7792 = false;\n    float _7793 = 0.0;\n    float3 _7794 = float3(1.0, 0.0, 0.0);\n    float _7795 = 0.0;\n    float _7796 = 0.0;\n    float3 _7797 = float3(1.0);\n    float _7798 = 0.0;\n    float _4626 = fast::clamp(s.specular, 0.0, 1.0);\n    float _4630 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _4635 = (_4626 != 1.0) || (_4630 != 1.5);\n    bool _4644;\n    if (!_4635)\n    {\n        _4644 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _4644 = _4635;\n    }\n    if (_4644)\n    {\n        float _4652 = (_4630 - 1.0) / (_4630 + 1.0);\n        f0 = mix(fast::min(float3(_4652 * _4652) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _4626, s.albedo, float3(metallic));\n        _7772 = mix(_4626, 1.0, metallic);\n        _7771 = true;\n    }\n    float _4679 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_4679 > 0.0)\n    {\n        float _4687 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _7775 = _4679;\n        _7776 = _4687;\n        float _4694 = _4687 * _4687;\n        _7777 = _4694;\n        _7778 = _4694 * _4694;\n        float _4706 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _7780 = _4706;\n        _7773 = 1.0 - (_4679 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _4706, 0.0, 1.0), 5.0))));\n        _7771 = true;\n    }\n    float3 _4725 = fast::max(s.sheen_color, float3(0.0));\n    float _4734 = fast::max(_4725.x, fast::max(_4725.y, _4725.z));\n    if (_4734 > 0.0)\n    {\n        float _4742 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _7781 = true;\n        _7782 = _4725;\n        _7783 = _4742;\n        _7784 = _4742 * _4742;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4742;\n        float _4759 = fa_sheen_albedo(param, param_1);\n        _7786 = _4759;\n        _7785 = 1.0 - fast::min(_4734 * _4759, 1.0);\n        _7771 = true;\n    }\n    _7774 = _7773 * _7785;\n    float _4778 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_4778 != 0.0)\n    {\n        float3 _4793 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _4793;\n        if (dot(_4793, _4793) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _4809 = t;\n        float3 _4810 = fast::normalize(_4809);\n        t = _4810;\n        float3 _4835 = fast::normalize((_4810 * cos(s.anisotropy_rotation)) + ((cross(n, _4810) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _7788 = _4835;\n        _7789 = cross(n, _4835);\n        float _4845 = roughness * roughness;\n        float _4851 = mix(_4845, 1.0, _4778 * _4778);\n        bool _4853 = _4778 > 0.0;\n        _7790 = _4853 ? _4851 : _4845;\n        _7791 = _4853 ? _4845 : _4851;\n        _7787 = _4778;\n        _7771 = true;\n    }\n    float _4870 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_4870 > 0.0)\n    {\n        float3 _4885 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _4885;\n        if (dot(_4885, _4885) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _4900 = t_1;\n        float3 _4901 = fast::normalize(_4900);\n        t_1 = _4901;\n        float3 _4910 = cross(n, _4901) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _7794 = fast::normalize((t_1 * s.hair_flow.x) + (_4910 * s.hair_flow.y));\n        }\n        else\n        {\n            _7794 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_4910 * sin(s.anisotropy_rotation)));\n        }\n        _7792 = true;\n        _7793 = _4870;\n        _7795 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _7796 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _7797 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _7798 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _4870;\n        _7771 = true;\n    }\n    return FaLayers{ short(_7771), _7772, _7773, _7774, _7775, _7776, _7777, _7778, i.world_normal, _7780, short(_7781), _7782, _7783, _7784, _7785, _7786, _7787, _7788, _7789, _7790, _7791, short(_7792), _7793, _7794, _7795, _7796, _7797, _7798 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4430 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4433 = _4430.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4433 * _4433, exp2((-9.27999973297119140625) * ndv)) * _4433) + _4430.y)) + _4430.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4007 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4014 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4021 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4027 = dot(bx.xyz, d);\n    float _4031 = dot(by.xyz, d);\n    float _4035 = dot(bz.xyz, d);\n    float _4041;\n    if (_4027 > 9.9999999747524270787835121154785e-07)\n    {\n        _4041 = (1.0 - _4007) / _4027;\n    }\n    else\n    {\n        float _4055;\n        if (_4027 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4055 = ((-1.0) - _4007) / _4027;\n        }\n        else\n        {\n            _4055 = 1000000015047466219876688855040.0;\n        }\n        _4041 = _4055;\n    }\n    float tx = _4041;\n    float _4072;\n    if (_4031 > 9.9999999747524270787835121154785e-07)\n    {\n        _4072 = (1.0 - _4014) / _4031;\n    }\n    else\n    {\n        float _4085;\n        if (_4031 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4085 = ((-1.0) - _4014) / _4031;\n        }\n        else\n        {\n            _4085 = 1000000015047466219876688855040.0;\n        }\n        _4072 = _4085;\n    }\n    float ty = _4072;\n    float _4101;\n    if (_4035 > 9.9999999747524270787835121154785e-07)\n    {\n        _4101 = (1.0 - _4021) / _4035;\n    }\n    else\n    {\n        float _4114;\n        if (_4035 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4114 = ((-1.0) - _4021) / _4035;\n        }\n        else\n        {\n            _4114 = 1000000015047466219876688855040.0;\n        }\n        _4101 = _4114;\n    }\n    float _4126 = tx;\n    float _4129 = (_4126 > 0.0) ? _4126 : 1000000015047466219876688855040.0;\n    tx = _4129;\n    float _4130 = ty;\n    float _4133 = (_4130 > 0.0) ? _4130 : 1000000015047466219876688855040.0;\n    ty = _4133;\n    float _4143 = fast::min(_4129, fast::min(_4133, (_4101 > 0.0) ? _4101 : 1000000015047466219876688855040.0));\n    if (_4143 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4159 = (fa_world_pos + (d * _4143)) - posw.xyz;\n    float3 _4164;\n    if (dot(_4159, _4159) > 1.0000000133514319600180897396058e-10)\n    {\n        _4164 = fast::normalize(_4159);\n    }\n    else\n    {\n        _4164 = d;\n    }\n    return _4164;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _3821 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3824 = _3821.x;\n    float _3826 = _3821.z;\n    float2 e = float2(_3824, _3826);\n    if (_3821.y < 0.0)\n    {\n        e = float2((1.0 - abs(_3826)) * ((_3824 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3824)) * ((_3826 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _3873;\n    if (lv == 0)\n    {\n        _3873 = 0.0;\n    }\n    else\n    {\n        _3873 = res + 2.0;\n    }\n    float _3883;\n    if (lv == 0)\n    {\n        _3883 = 0.0;\n    }\n    else\n    {\n        _3883 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_3873, _3883)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _3929;\n    if (res > 64.5)\n    {\n        _3929 = 5.0;\n    }\n    else\n    {\n        _3929 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3944 = fast::clamp(rough, 0.0, 1.0) * (_3929 - 1.0);\n    int _3951 = int(fast::min(floor(_3944), _3929 - 2.0));\n    float _3956 = _3944 - float(_3951);\n    float3 param = d;\n    float2 _3960 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3951;\n    float2 param_4 = _3960;\n    float3 _3970 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_3956 < 0.00200000009499490261077880859375)\n    {\n        return _3970;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3951 + 1;\n    float2 param_8 = _3960;\n    return mix(_3970, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_3956));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _518)\n{\n    return 1.0 + (3.0 * fast::clamp(_518.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _518, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4190 = (1.0 - _518.fa_rpa_tile.w) - _518.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4194 = _4190 > 0.0005000000237487256526947021484375;\n    bool _4201;\n    if (_4194)\n    {\n        _4201 = _518.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4201 = _4194;\n    }\n    if (_4201)\n    {\n        float _4207 = rough * rough;\n        float _4238 = 0.60000002384185791015625 * _4207;\n        outc = mix(mix(_518.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_518.fa_env_horizon.xyz, _518.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4207)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4238, 0.0500000007450580596923828125 + _4238, d.y))), ((_518.fa_env_sky.xyz + _518.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4207 * 0.60000002384185791015625)) * _4190;\n    }\n    float4 _4304;\n    float4 _4325;\n    float4 _4339;\n    float4 _4353;\n    float4 _4367;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _518.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4190;\n        bool _4294;\n        if (_4194)\n        {\n            _4294 = _518.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4294 = _4194;\n        }\n        bool run = _4294;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4304 = _518.fa_rpa_tile;\n            }\n            else\n            {\n                _4304 = _518.fa_rpb_tile;\n            }\n            origin = _4304.xy;\n            res = _4304.z;\n            wgt = _4304.w;\n            run = _4304.w > 0.0;\n            if (t == 1)\n            {\n                _4325 = _518.fa_rpa_pos;\n            }\n            else\n            {\n                _4325 = _518.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4339 = _518.fa_rpa_bx;\n            }\n            else\n            {\n                _4339 = _518.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4353 = _518.fa_rpa_by;\n            }\n            else\n            {\n                _4353 = _518.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4367 = _518.fa_rpa_bz;\n            }\n            else\n            {\n                _4367 = _518.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4325;\n                float4 param_2 = _4339;\n                float4 param_3 = _4353;\n                float4 param_4 = _4367;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_518);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _518, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _4989 = cross(cross(L.ht, v), L.ht);\n        if (dot(_4989, _4989) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_4989), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5017;\n            if (L.aniso >= 0.0)\n            {\n                _5017 = L.b;\n            }\n            else\n            {\n                _5017 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5017, v), _5017), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5048 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5048.x) + (float3(L.f90) * _5048.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5118 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5118.x) + _5118.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _518, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _518, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _5179 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _5183 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _5194 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _5194;\n    float3 param_3 = i.view_dir;\n    float param_4 = _5179;\n    float param_5 = _5183;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_5179));\n    FaLayers _5211 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5211;\n    float3 param_8 = _5194;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _5183;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _518, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lighting(thread const SurfaceInput& i, thread const Surface& s, thread float& fa_rt_slope, constant fa_mesh_fs_params& _518, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2206, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, texture2d<float> fa_probe_atlas, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local, constant fa_material& _5879)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(fa_cl_ndir, fa_cl_local); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _5828 = fa_light_unshadowed(param, param_1, _518, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _5836 = dot(_5828.color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_5836 > bestPower)\n        {\n            bestPower = _5836;\n            best = n;\n        }\n    }\n    float3 lit = (_518.fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _5865 = fa_light(param_2, param_3, fa_rt_slope, _518, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2206, fa_shadow_tex, fa_world_pos, fa_screen_tex, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _5873;\n        if (dot(s.normal, _5865.direction) > 0.5)\n        {\n            _5873 = 1.0;\n        }\n        else\n        {\n            _5873 = _5879.dark;\n        }\n        lit += ((s.albedo * _5865.color) * _5873);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5, _518, fa_env_smp, fa_world_pos, fa_probe_atlas) * _5879.skyAmount);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2206)\n{\n    if (_2206.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3165 = int(_2206.fa_shadow_cfg.x + 0.5);\n    float _3175 = dot(world - _2206.fa_shadow_eye.xyz, _2206.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3180 = _3165 > 0;\n    bool _3189;\n    if (_3180)\n    {\n        int param = _3165 - 1;\n        _3189 = _3175 <= fa_shadow_split_at(param, _2206);\n    }\n    else\n    {\n        _3189 = _3180;\n    }\n    if (_3189)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3195 = _3165 > 1;\n        bool _3202;\n        if (_3195)\n        {\n            _3202 = _3175 > _2206.fa_shadow_split.x;\n        }\n        else\n        {\n            _3202 = _3195;\n        }\n        if (_3202)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3208 = _3165 > 2;\n        bool _3215;\n        if (_3208)\n        {\n            _3215 = _3175 > _2206.fa_shadow_split.y;\n        }\n        else\n        {\n            _3215 = _3208;\n        }\n        if (_3215)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3221 = _3165 > 3;\n        bool _3228;\n        if (_3221)\n        {\n            _3228 = _3175 > _2206.fa_shadow_split.z;\n        }\n        else\n        {\n            _3228 = _3221;\n        }\n        if (_3228)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _5972 = int2(frag) & int2(3);\n    int _5975 = _5972.x;\n    int _5978 = _5972.y;\n    int _5979 = _5978 & 1;\n    int _5992 = _5978 >> 1;\n    return (float((4 * ((2 * ((_5975 & 1) ^ _5979)) + _5979)) + ((2 * ((_5975 >> 1) ^ _5992)) + _5992)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _518, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _6015 = _518.fa_retro.z > 0.5;\n    if (_6015)\n    {\n        float3 param = c;\n        float3 _6020 = fa_linear_to_srgb(param);\n        c = _6020;\n    }\n    float _6025 = exp2(_518.fa_retro.x) - 1.0;\n    float _6030;\n    if (_518.fa_retro.y > 0.5)\n    {\n        float _6040;\n        if (gl_FragCoord.x >= _518.fa_stereo_px.x)\n        {\n            _6040 = _518.fa_stereo_px.x;\n        }\n        else\n        {\n            _6040 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6040, 0.0);\n        _6030 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6030 = 0.5;\n    }\n    c = floor((c * _6025) + float3(_6030)) / float3(_6025);\n    if (_6015)\n    {\n        float3 param_2 = c;\n        float3 _6070 = fa_srgb_to_linear(param_2);\n        c = _6070;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _518 [[buffer(1)]], constant fa_material& _5879 [[buffer(5)]], constant fa_shadows& _2206 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_decal_tex [[texture(9)]], texture2d<float> fa_screen_tex [[texture(10)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _7542 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _7542 = -_7542;\n    }\n    float2 param = in.fa_uv;\n    float2 _7110 = fa_retro_uv(param, _518, gl_FragCoord);\n    bool _7117 = _518.fa_stereo_px.x > 0.0;\n    bool _7125;\n    if (_7117)\n    {\n        _7125 = gl_FragCoord.x >= _518.fa_stereo_px.x;\n    }\n    else\n    {\n        _7125 = _7117;\n    }\n    float4 _7126;\n    if (_7125)\n    {\n        _7126 = _518.fa_camera_pos_r;\n    }\n    else\n    {\n        _7126 = _518.fa_camera_pos;\n    }\n    float3 _7138 = fast::normalize(_7126.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _518, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _7542, in.fa_world_tangent, _7110, in.fa_vertex_color, _7138, short(gl_FrontFacing) };\n    Surface _7146 = fa_standard_surface(param_2, _518, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _7573 = _7146.albedo;\n    float _7574 = _7146.alpha;\n    float3 _7575 = _7146.normal;\n    float _7576 = _7146.metallic;\n    float _7577 = _7146.roughness;\n    float _7578 = _7146.occlusion;\n    float3 _7579 = _7146.emission;\n    float _7580 = _7146.clearcoat;\n    float _7581 = _7146.clearcoat_roughness;\n    float3 _7582 = _7146.sheen_color;\n    float _7583 = _7146.sheen_roughness;\n    float _7584 = _7146.anisotropy;\n    float _7585 = _7146.anisotropy_rotation;\n    float _7586 = _7146.specular;\n    float _7587 = _7146.ior;\n    float3 _7588 = _7146.specular_color;\n    float _7589 = _7146.transmission;\n    float _7590 = _7146.thickness;\n    float3 _7591 = _7146.attenuation_color;\n    float _7592 = _7146.attenuation_distance;\n    float _7593 = _7146.hair;\n    float _7594 = _7146.hair_shift;\n    float _7595 = _7146.hair_secondary_shift;\n    float3 _7596 = _7146.hair_secondary_color;\n    float _7597 = _7146.hair_wrap;\n    float2 _7598 = _7146.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _7542, in.fa_world_tangent, _7110, in.fa_vertex_color, _7138, short(gl_FrontFacing) };\n    Surface param_4 = _7146;\n    surface(param_3, param_4);\n    _7573 = param_4.albedo;\n    _7574 = param_4.alpha;\n    _7575 = param_4.normal;\n    _7576 = param_4.metallic;\n    _7577 = param_4.roughness;\n    _7578 = param_4.occlusion;\n    _7579 = param_4.emission;\n    _7580 = param_4.clearcoat;\n    _7581 = param_4.clearcoat_roughness;\n    _7582 = param_4.sheen_color;\n    _7583 = param_4.sheen_roughness;\n    _7584 = param_4.anisotropy;\n    _7585 = param_4.anisotropy_rotation;\n    _7586 = param_4.specular;\n    _7587 = param_4.ior;\n    _7588 = param_4.specular_color;\n    _7589 = param_4.transmission;\n    _7590 = param_4.thickness;\n    _7591 = param_4.attenuation_color;\n    _7592 = param_4.attenuation_distance;\n    _7593 = param_4.hair;\n    _7594 = param_4.hair_shift;\n    _7595 = param_4.hair_secondary_shift;\n    _7596 = param_4.hair_secondary_color;\n    _7597 = param_4.hair_wrap;\n    _7598 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _7542;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _518, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _7573 = param_7;\n    _7575 = param_8;\n    if (_518.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _7573, _7574, _7575, _7576, _7577, _7578, _7579, _7580, _7581, _7582, _7583, _7584, _7585, _7586, _7587, _7588, _7589, _7590, _7591, _7592, _7593, _7594, _7595, _7596, _7597, _7598 };\n        float3 param_10 = _7542;\n        fa_apply_weather(param_9, param_10, fa_footprint, _518, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _7573 = param_9.albedo;\n        _7574 = param_9.alpha;\n        _7575 = param_9.normal;\n        _7576 = param_9.metallic;\n        _7577 = param_9.roughness;\n        _7578 = param_9.occlusion;\n        _7579 = param_9.emission;\n        _7580 = param_9.clearcoat;\n        _7581 = param_9.clearcoat_roughness;\n        _7582 = param_9.sheen_color;\n        _7583 = param_9.sheen_roughness;\n        _7584 = param_9.anisotropy;\n        _7585 = param_9.anisotropy_rotation;\n        _7586 = param_9.specular;\n        _7587 = param_9.ior;\n        _7588 = param_9.specular_color;\n        _7589 = param_9.transmission;\n        _7590 = param_9.thickness;\n        _7591 = param_9.attenuation_color;\n        _7592 = param_9.attenuation_distance;\n        _7593 = param_9.hair;\n        _7594 = param_9.hair_shift;\n        _7595 = param_9.hair_secondary_shift;\n        _7596 = param_9.hair_secondary_color;\n        _7597 = param_9.hair_wrap;\n        _7598 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_518.fa_emissive.w > 0.5)\n    {\n        result = _7573;\n    }\n    else\n    {\n        float3 _7197 = _7575;\n        float3 _7198 = fast::normalize(_7197);\n        _7575 = _7198;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _7542, in.fa_world_tangent, _7110, in.fa_vertex_color, _7138, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _7573, _7574, _7198, _7576, _7577, _7578, _7579, _7580, _7581, _7582, _7583, _7584, _7585, _7586, _7587, _7588, _7589, _7590, _7591, _7592, _7593, _7594, _7595, _7596, _7597, _7598 };\n        float3 _7209 = lighting(param_11, param_12, fa_rt_slope, _518, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2206, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, fa_probe_atlas, in.fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local, _5879);\n        result = _7209;\n    }\n    float3 _7213 = result;\n    float3 _7214 = _7213 + _7579;\n    result = _7214;\n    float3 param_13 = _7214;\n    float3 param_14 = in.fa_world_pos;\n    result = fa_shadow_debug(param_13, param_14, _2206);\n    bool _7223 = _518.fa_fog.w > 0.0;\n    bool _7230;\n    if (!_7223)\n    {\n        _7230 = _518.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _7230 = _7223;\n    }\n    if (_7230)\n    {\n        bool _7246;\n        if (_7117)\n        {\n            _7246 = gl_FragCoord.x >= _518.fa_stereo_px.x;\n        }\n        else\n        {\n            _7246 = _7117;\n        }\n        float4 _7247;\n        if (_7246)\n        {\n            _7247 = _518.fa_camera_pos_r;\n        }\n        else\n        {\n            _7247 = _518.fa_camera_pos;\n        }\n        float3 _7257 = in.fa_world_pos - _7247.xyz;\n        float _7263 = dot(_7257, _518.fa_fog_c.xyz);\n        bool _7267 = _518.fa_fog_c.w > 0.5;\n        float _7268;\n        if (_7267)\n        {\n            _7268 = _7263;\n        }\n        else\n        {\n            _7268 = length(_7257);\n        }\n        float _7280 = _7268 - _518.fa_fog_b.x;\n        if (_7280 > 0.0)\n        {\n            float _7289 = _518.fa_fog.w * _7280;\n            float tau = _7289 * _7289;\n            if (_518.fa_fog_b.y > 0.0)\n            {\n                float _7305;\n                if (_7267)\n                {\n                    _7305 = in.fa_world_pos.y - (_518.fa_fog_c.y * _7263);\n                }\n                else\n                {\n                    bool _7325;\n                    if (_7117)\n                    {\n                        _7325 = gl_FragCoord.x >= _518.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _7325 = _7117;\n                    }\n                    float4 _7326;\n                    if (_7325)\n                    {\n                        _7326 = _518.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _7326 = _518.fa_camera_pos;\n                    }\n                    _7305 = _7326.y;\n                }\n                float _7345 = mix(_7305, in.fa_world_pos.y, fast::clamp(_518.fa_fog_b.x / _7268, 0.0, 1.0));\n                float _7349 = in.fa_world_pos.y - _7345;\n                float _7354 = _7345 - _518.fa_fog_b.z;\n                float _7359 = in.fa_world_pos.y - _518.fa_fog_b.z;\n                bool _7362 = _7354 <= 0.0;\n                bool _7363 = !_7362;\n                bool _7369;\n                if (_7363)\n                {\n                    _7369 = _518.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7369 = _7362;\n                }\n                float _7370;\n                if (_7369)\n                {\n                    _7370 = _518.fa_fog_b.y;\n                }\n                else\n                {\n                    _7370 = _518.fa_fog_b.y * exp(-fast::min(_518.fa_fog_b.w * _7354, 80.0));\n                }\n                bool _7397;\n                if (_7363)\n                {\n                    _7397 = _518.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7397 = _7362;\n                }\n                float _7398;\n                if (_7397)\n                {\n                    _7398 = _518.fa_fog_b.y * _7354;\n                }\n                else\n                {\n                    _7398 = (_518.fa_fog_b.y * (1.0 - exp(-fast::min(_518.fa_fog_b.w * _7354, 80.0)))) / _518.fa_fog_b.w;\n                }\n                bool _7423 = _7359 <= 0.0;\n                bool _7430;\n                if (!_7423)\n                {\n                    _7430 = _518.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7430 = _7423;\n                }\n                float _7431;\n                if (_7430)\n                {\n                    _7431 = _518.fa_fog_b.y * _7359;\n                }\n                else\n                {\n                    _7431 = (_518.fa_fog_b.y * (1.0 - exp(-fast::min(_518.fa_fog_b.w * _7359, 80.0)))) / _518.fa_fog_b.w;\n                }\n                float _7458;\n                if (abs(_7349) < 0.001000000047497451305389404296875)\n                {\n                    _7458 = _7370;\n                }\n                else\n                {\n                    _7458 = (_7431 - _7398) / _7349;\n                }\n                tau += (_7280 * fast::max(_7458, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_518.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_7268 - _518.fa_retro_b.x) / fast::max(_518.fa_retro_b.y - _518.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _518.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_518.fa_retro.x > 0.0)\n    {\n        float3 param_15 = result;\n        float3 _7528 = fa_retro_depth(param_15, _518, gl_FragCoord);\n        result = _7528;\n    }\n    out.fa_frag_color = float4(result, _7574);\n    return out;\n}\n\n",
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
            "inst_name": "_518",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2206",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5879",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          },
          {
            "slot": 10,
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
            "inst_name": "_518",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2206",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5879",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
          },
          {
            "slot": 12,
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
            "inst_name": "_518",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2206",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5879",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          },
          {
            "slot": 11,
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
            "inst_name": "_518",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2206",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5879",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
          },
          {
            "slot": 12,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _75)\n{\n    return _75.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _75)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _75)\n{\n    bool _83 = _75.fa_retro.x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75.fa_retro.x * _75.fa_retro.y, _75.fa_retro.x) * 0.5;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / float2(_108)) * _104) + float2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _75)\n{\n    float2 _132;\n    if (_75.fa_retro.z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _75, constant fa_vel_params& _343, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now(_75);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _75);\n    float3 _615 = _362.world_pos;\n    float4 _373 = float4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 _392 = _75.fa_view_proj * _373;\n    float4 clip = _392;\n    float4 param_6 = _392;\n    float4 _398 = fa_retro_snap(param_6, _75);\n    clip = _398;\n    float2 param_7 = _362.uv;\n    float4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _75);\n    fa_pre_depth = -(_75.fa_light_vp * _373).z;\n    fa_pre_r0 = float3(_75.fa_light_vp[0].x, _75.fa_light_vp[1].x, _75.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75.fa_light_vp[0].y, _75.fa_light_vp[1].y, _75.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75.fa_light_vp[0].z, _75.fa_light_vp[1].z, _75.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_347)\n    {\n        float4 _462 = float4(position, 1.0);\n        fa_vel_cur = float3((_343.fa_vel_vp * _373).xyw);\n        fa_vel_prev = float3((_343.fa_vel_prev_vp * float4((_615 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _75 [[buffer(0)]], constant fa_vel_params& _343 [[buffer(2)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _75, _343, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _199, thread float4& gl_FragCoord)\n{\n    float2 _205;\n    if (_199.fa_retro_b.z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _199, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param = _199.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _1023 = base_t;\n    _1023.x = _258.x;\n    _1023.y = _258.y;\n    _1023.z = _258.z;\n    base_t = _1023;\n    float4 _274 = (_1023 * _199.fa_base_color) * i.vertex_color;\n    float3 _966 = i.world_normal;\n    float2 _989 = float2(0.0);\n    if (_199.fa_maps.z > 0.5)\n    {\n        float param_4 = _199.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0) - float3(1.0);\n        bool _321 = _199.fa_layers_f.w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _989 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199.fa_maps.x;\n            float3 _1031 = _337;\n            _1031.x = _339.x;\n            _1031.y = _339.y;\n            m = _1031;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1031;\n            _966 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_10 = _199.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _1034 = mrt;\n    _1034.x = _370.x;\n    _1034.y = _370.y;\n    _1034.z = _370.z;\n    mrt = _1034;\n    float4 _402 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_14 = _199.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _971 = _199.fa_layers_a.x;\n    float _972 = _199.fa_layers_a.y;\n    float _975 = _199.fa_layers_a.z;\n    float _974 = _199.fa_layers_b.w;\n    float _977 = _199.fa_layers_c.x;\n    if (_199.fa_layers_c.z > 0.5)\n    {\n        if (mod(_199.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _971 *= _414.y;\n            _972 *= _414.z;\n            _974 *= _402.w;\n        }\n        if (_199.fa_layers_c.z > 1.5)\n        {\n            _975 *= mrt.x;\n            _977 *= mrt.w;\n        }\n    }\n    return Surface{ _274.xyz, _274.w, _966, fast::clamp(_199.fa_pbr.x * _370.z, 0.0, 1.0), fast::clamp(_199.fa_pbr.y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_199.fa_maps.y * (_414.x - 1.0)), _199.fa_emissive.xyz + (_199.fa_model_emissive.xyz * _446), _971, _972, _199.fa_layers_b.xyz, _974, _975, _199.fa_layers_a.w, _977, _199.fa_layers_c.y, _199.fa_layers_d.xyz, _199.fa_tr_a.x, _199.fa_tr_a.y, _199.fa_tr_b.xyz, _199.fa_tr_a.z, _199.fa_layers_e.x, _199.fa_layers_e.y, _199.fa_layers_e.z, _199.fa_layers_f.xyz, _199.fa_layers_e.w, _989 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _199 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _837 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _837 = -_837;\n    }\n    float2 param = in.fa_uv;\n    float2 _616 = fa_retro_uv(param, _199, gl_FragCoord);\n    bool _624 = _199.fa_stereo_px.x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199.fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199.fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199.fa_camera_pos;\n    }\n    float3 _646 = fast::normalize(_633.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _837, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _837, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _199, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _661 = fast::normalize(param_3.normal);\n    float3 _676 = fast::normalize(float3(dot(in.fa_pre_r0, _661), dot(in.fa_pre_r1, _661), dot(in.fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / float2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _731 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
