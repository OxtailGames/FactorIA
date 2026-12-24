{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "5c318d801aa107855a5d20a6b3635804b50d78bb15df7b3f4dcccb4f9458d420",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _57)\n{\n    bool _66 = _57.fa_retro.x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57.fa_retro.x * _57.fa_retro.y, _57.fa_retro.x) * 0.5;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / float2(_91)) * _87) + float2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _57)\n{\n    float2 _115;\n    if (_57.fa_retro.z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread uint& gl_InstanceIndex, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57);\n    float3 _473 = _278.world_pos;\n    fa_world_pos = _473;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    bool _304 = _57.fa_stereo.x > 0.5;\n    int _305;\n    if (_304)\n    {\n        _305 = int(gl_InstanceIndex) & 1;\n    }\n    else\n    {\n        _305 = 0;\n    }\n    bool _316 = _305 == 1;\n    float4x4 _317;\n    if (_316)\n    {\n        _317 = _57.fa_view_proj_r;\n    }\n    else\n    {\n        _317 = _57.fa_view_proj;\n    }\n    float4 _329 = _317 * float4(_473, 1.0);\n    float4 clip = _329;\n    float4 param_6 = _329;\n    float4 _332 = fa_retro_snap(param_6, _57);\n    clip = _332;\n    float2 param_7 = _278.uv;\n    float4 param_8 = _332;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _57);\n    float inside = 1.0;\n    if (_304)\n    {\n        float _350 = _316 ? 1.0 : (-1.0);\n        float4 _478 = clip;\n        inside = _478.w + (_350 * _478.x);\n        _478.x = (0.5 * _478.x) + ((0.5 * _350) * _478.w);\n        clip = _478;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _57 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, gl_InstanceIndex, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _4845 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _548, thread float4& gl_FragCoord)\n{\n    float2 _6085;\n    if (_548.fa_retro_b.z > 0.5)\n    {\n        _6085 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6085 = uv;\n    }\n    return _6085;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1499 = _548.fa_cl_info.x < 0.0;\n    bool _1506;\n    if (!_1499)\n    {\n        _1506 = _548.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1506 = _1499;\n    }\n    bool _1514;\n    if (!_1506)\n    {\n        _1514 = _548.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1514 = _1506;\n    }\n    bool _1521;\n    if (!_1514)\n    {\n        _1521 = _548.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1521 = _1514;\n    }\n    bool _1528;\n    if (!_1521)\n    {\n        _1528 = _548.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1528 = _1521;\n    }\n    if (_1528)\n    {\n        return float4(0.0);\n    }\n    float4 _1538 = float4(world_pos, 1.0);\n    float _1544 = dot(_548.fa_cl_vpw, _1538);\n    if (!(_1544 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1566 = float2(dot(_548.fa_cl_vpx, _1538), dot(_548.fa_cl_vpy, _1538)) / float2(_1544);\n    int _1570 = int(_548.fa_cl_grid.x);\n    int _1574 = int(_548.fa_cl_grid.y);\n    int param = (int(_548.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_548.fa_cl_fwd.xyz, world_pos) + _548.fa_cl_fwd.w, _548.fa_cl_grid.w) / _548.fa_cl_grid.w) * _548.fa_cl_grid.z)), 0, int(_548.fa_cl_info.y) - 1) * _1574) + clamp(int(floor(((_1566.y * 0.5) + 0.5) * _548.fa_cl_grid.y)), 0, _1574 - 1)) * _1570)) + clamp(int(floor(((_1566.x * 0.5) + 0.5) * _548.fa_cl_grid.x)), 0, _1570 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1650 = fa_cluster_texel(param, _548, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1650.x), int(_1650.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _5828 = dot(_548.fa_ct_fwd.xyz, world_pos) + _548.fa_ct_fwd.w;\n    float _5831 = fwidth(_5828);\n    bool _5834 = _548.fa_ct_b.y > 0.5;\n    bool _5841;\n    if (!_5834)\n    {\n        _5841 = _548.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _5841 = _5834;\n    }\n    if (_5841)\n    {\n        fa_rt_slope = fast::min(1.5 * _5831, 0.100000001490116119384765625 * _5828);\n    }\n    fa_cl_ndir = int(_548.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5857 = fa_cluster_lookup(param, _548, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _5857.x;\n    fa_cl_local = _5857.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _6069 = fa_linear_to_srgb(param);\n        c = _6069;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _6077 = fa_srgb_to_linear(param_1);\n            c = _6077;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _431;\n    if (bool(i.front_facing))\n    {\n        _431 = i.world_normal;\n    }\n    else\n    {\n        _431 = -i.world_normal;\n    }\n    float3 _455 = fast::normalize(i.world_tangent.xyz - (_431 * dot(_431, i.world_tangent.xyz)));\n    float3 _482 = fast::normalize(((_455 * m.x) + ((cross(_431, _455) * i.world_tangent.w) * m.y)) + (_431 * m.z));\n    float3 _485;\n    if (bool(i.front_facing))\n    {\n        _485 = _482;\n    }\n    else\n    {\n        _485 = -_482;\n    }\n    return _485;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _548, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_548.fa_env_horizon.w));\n    float param = _548.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6231 = fa_tex_fix(param_2, param_3);\n    float4 _9199 = base_t;\n    _9199.x = _6231.x;\n    _9199.y = _6231.y;\n    _9199.z = _6231.z;\n    base_t = _9199;\n    float4 _6245 = (_9199 * _548.fa_base_color) * i.vertex_color;\n    float3 _8960 = i.world_normal;\n    float2 _8983 = float2(0.0);\n    if (_548.fa_maps.z > 0.5)\n    {\n        float param_4 = _548.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_548.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6281 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6281 * 2.0) - float3(1.0);\n        bool _6288 = _548.fa_layers_f.w > 0.5;\n        bool _6295;\n        if (_6288)\n        {\n            _6295 = _548.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _6295 = _6288;\n        }\n        if (_6295)\n        {\n            _8983 = m.xy;\n        }\n        else\n        {\n            float3 _6304 = m;\n            float2 _6306 = _6304.xy * _548.fa_maps.x;\n            float3 _9207 = _6304;\n            _9207.x = _6306.x;\n            _9207.y = _6306.y;\n            m = _9207;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _9207;\n            _8960 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_548.fa_env_horizon.w));\n    float param_10 = _548.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6336 = fa_tex_fix(param_12, param_13);\n    float4 _9210 = mrt;\n    _9210.x = _6336.x;\n    _9210.y = _6336.y;\n    _9210.z = _6336.z;\n    mrt = _9210;\n    float4 _6366 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_548.fa_env_horizon.w));\n    float param_14 = _548.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _6366.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6377 = fa_tex_fix(param_16, param_17);\n    float param_18 = _548.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_548.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6409 = fa_tex_fix(param_20, param_21);\n    float _8965 = _548.fa_layers_a.x;\n    float _8966 = _548.fa_layers_a.y;\n    float _8969 = _548.fa_layers_a.z;\n    float _8968 = _548.fa_layers_b.w;\n    float _8971 = _548.fa_layers_c.x;\n    if (_548.fa_layers_c.z > 0.5)\n    {\n        if (mod(_548.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _8965 *= _6377.y;\n            _8966 *= _6377.z;\n            _8968 *= _6366.w;\n        }\n        if (_548.fa_layers_c.z > 1.5)\n        {\n            _8969 *= mrt.x;\n            _8971 *= mrt.w;\n        }\n    }\n    return Surface{ _6245.xyz, _6245.w, _8960, fast::clamp(_548.fa_pbr.x * _6336.z, 0.0, 1.0), fast::clamp(_548.fa_pbr.y * _6336.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_548.fa_maps.y * (_6377.x - 1.0)), _548.fa_emissive.xyz + (_548.fa_model_emissive.xyz * _6409), _8965, _8966, _548.fa_layers_b.xyz, _8968, _8969, _548.fa_layers_a.w, _8971, _548.fa_layers_c.y, _548.fa_layers_d.xyz, _548.fa_tr_a.x, _548.fa_tr_a.y, _548.fa_tr_b.xyz, _548.fa_tr_a.z, _548.fa_layers_e.x, _548.fa_layers_e.y, _548.fa_layers_e.z, _548.fa_layers_f.xyz, _548.fa_layers_e.w, _8983 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1730 = rect.zw - rect.xy;\n    float2 _1734 = _1730 * atlas;\n    float2 _1738 = ddx * _1734;\n    float2 _1742 = ddy * _1734;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1730)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1738, _1738), dot(_1742, _1742)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1775 = _548.fa_counts.y < 0.5;\n    bool _1782;\n    if (!_1775)\n    {\n        _1782 = _548.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1782 = _1775;\n    }\n    if (_1782)\n    {\n        return;\n    }\n    float3 _1788 = dfdx(world_pos);\n    float3 _1791 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1795 = fa_cluster_texel(param, _548, fa_light_tex, fa_shadow_smp);\n    int _1799 = int(_1795.w);\n    if (_1799 < 1)\n    {\n        return;\n    }\n    int _1809 = int(_548.fa_counts.y + 0.5);\n    int param_1 = _1809;\n    float4 _1813 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1816 = _1813.yz;\n    int _1820 = int(_1813.w);\n    int param_2 = _1809 + 1;\n    float4 _1825 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1826 = _1825.x;\n    int _1832 = int(_548.fa_counts.w + 0.5) - 1;\n    int _1836 = int(_1795.z);\n    float3 _2101;\n    for (int k = 0; k < _1799; k++)\n    {\n        int _1849 = _1836 + k;\n        int param_3 = _1820 + (_1849 >> 2);\n        int _1866 = (_1809 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1849 & 3]) * 7);\n        int param_4 = _1866 + 6;\n        float4 _1871 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1871.w + 0.5) >> _1832) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1866;\n        float4 _1886 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1866 + 1;\n        float4 _1891 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1866 + 2;\n        float4 _1896 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _1899 = _1886.xyz;\n        float _1904 = dot(_1899, world_pos) + _1886.w;\n        float3 _1906 = _1891.xyz;\n        float _1911 = dot(_1906, world_pos) + _1891.w;\n        float3 _1913 = _1896.xyz;\n        float _1918 = dot(_1913, world_pos) + _1896.w;\n        bool _1923 = abs(_1904) > 0.5;\n        bool _1931;\n        if (!_1923)\n        {\n            _1931 = abs(_1911) > 0.5;\n        }\n        else\n        {\n            _1931 = _1923;\n        }\n        bool _1939;\n        if (!_1931)\n        {\n            _1939 = abs(_1918) > 0.5;\n        }\n        else\n        {\n            _1939 = _1931;\n        }\n        if (_1939)\n        {\n            continue;\n        }\n        float _1954 = fast::clamp(dot(geo_normal, fast::normalize(_1913)) * _1871.z, 0.0, 1.0);\n        if (_1954 <= 0.0)\n        {\n            continue;\n        }\n        float _1974 = (fast::clamp((0.5 - abs(_1918)) * 10.0, 0.0, 1.0) * _1954) * _1871.x;\n        float2 _1982 = float2(_1904 + 0.5, 0.5 - _1911);\n        float2 _1992 = float2(dot(_1899, _1788), dot(_1906, _1788));\n        float2 _2002 = float2(dot(_1899, _1791), dot(_1906, _1791));\n        int param_8 = _1866 + 5;\n        float4 _2007 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1866 + 3;\n        float4 _2012 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1866 + 4;\n        float4 _2017 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2007.xyz;\n        bool _2027 = _2012.z > _2012.x;\n        if (_2027)\n        {\n            float4 param_11 = _2012;\n            float2 param_12 = _1982;\n            float2 param_13 = _1816;\n            float2 param_14 = _1992;\n            float2 param_15 = _2002;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1826 > 0.5) && (_1826 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2053 = fa_dc_to_linear(param_16);\n                float4 _9061 = tx;\n                _9061.x = _2053.x;\n                _9061.y = _2053.y;\n                _9061.z = _2053.z;\n                tx = _9061;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_1974 * tex_a) * _2007.w, 0.0, 1.0)));\n        if (_2017.z > _2017.x)\n        {\n            float4 param_17 = _2017;\n            float2 param_18 = _1982;\n            float2 param_19 = _1816;\n            float2 param_20 = _1992;\n            float2 param_21 = _2002;\n            float4 _2097 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1826 > 1.5)\n            {\n                float3 param_22 = _2097.xyz;\n                float3 _2107 = fa_dc_to_srgb(param_22);\n                _2101 = _2107;\n            }\n            else\n            {\n                _2101 = _2097.xyz;\n            }\n            float3 _2116 = (_2101 * 2.0) - float3(1.0);\n            float2 _2121 = _2116.xy * _1871.y;\n            float3 _2143 = (fast::normalize(_1899) * _2121.x) + (fast::normalize(_1906) * _2121.y);\n            float3 _2146 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2146, fast::normalize((_2146 * fast::max(_2116.z, 0.0500000007450580596923828125)) + (_2143 - (_2146 * dot(_2146, _2143)))), float3(fast::clamp(_1974 * (_2027 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _6740 = ix < org.x;\n    bool _6749;\n    if (!_6740)\n    {\n        _6749 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6749 = _6740;\n    }\n    bool _6757;\n    if (!_6749)\n    {\n        _6757 = iz < org.y;\n    }\n    else\n    {\n        _6757 = _6749;\n    }\n    bool _6766;\n    if (!_6757)\n    {\n        _6766 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6766 = _6757;\n    }\n    if (_6766)\n    {\n        return 0.0;\n    }\n    int _6776 = ((ix & 31) * 32) + (iz & 31);\n    int _6781 = base + (_6776 >> 2);\n    float4 _6792 = fa_light_tex.read(uint2(int2(_6781 & 1023, _6781 >> 10)), 0);\n    int _6795 = _6776 & 3;\n    float _6799;\n    if (_6795 == 0)\n    {\n        _6799 = _6792.x;\n    }\n    else\n    {\n        float _6807;\n        if (_6795 == 1)\n        {\n            _6807 = _6792.y;\n        }\n        else\n        {\n            float _6815;\n            if (_6795 == 2)\n            {\n                _6815 = _6792.z;\n            }\n            else\n            {\n                _6815 = _6792.w;\n            }\n            _6807 = _6815;\n        }\n        _6799 = _6807;\n    }\n    return float(y < (_6799 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_548.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _6845 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _6850 = _6845.xz - float2(0.5);\n    float2 _6853 = floor(_6850);\n    float2 _6857 = _6850 - _6853;\n    int _6861 = int(_6853.x);\n    int _6865 = int(_6853.y);\n    int _6869 = int(_548.fa_weather3.x);\n    int2 _6877 = int2(int(_548.fa_weather3.y), int(_548.fa_weather3.z));\n    int param = _6861;\n    int param_1 = _6865;\n    float _6885 = _6845.y;\n    float param_2 = _6885;\n    int param_3 = _6869;\n    int2 param_4 = _6877;\n    int _6893 = _6861 + 1;\n    int param_5 = _6893;\n    int param_6 = _6865;\n    float param_7 = _6885;\n    int param_8 = _6869;\n    int2 param_9 = _6877;\n    int _6907 = _6865 + 1;\n    int param_10 = _6861;\n    int param_11 = _6907;\n    float param_12 = _6885;\n    int param_13 = _6869;\n    int2 param_14 = _6877;\n    int param_15 = _6893;\n    int param_16 = _6907;\n    float param_17 = _6885;\n    int param_18 = _6869;\n    int2 param_19 = _6877;\n    float _6937 = _6857.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _6937), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _6937), _6857.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _548)\n{\n    return _548.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _6527 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _6537 = _6527 + float3(dot(_6527, _6527.yzx + float3(33.3300018310546875)));\n    return fract((_6537.x + _6537.y) * _6537.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _6551 = floor(p);\n    float2 _6554 = fract(p);\n    float2 _6562 = (_6554 * _6554) * (float2(3.0) - (_6554 * 2.0));\n    float2 _6567 = mod(_6551, float2(period));\n    float2 _6574 = mod(_6551 + float2(1.0), float2(period));\n    float2 param = _6567;\n    float2 param_1 = float2(_6574.x, _6567.y);\n    float _6586 = _6562.x;\n    float2 param_2 = float2(_6567.x, _6574.y);\n    float2 param_3 = _6574;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6586), mix(fa_hash21(param_2), fa_hash21(param_3), _6586), _6562.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _548)\n{\n    float _6629 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6629 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _6637 = xz * 3.0;\n    float2 _6643 = mod(floor(_6637), float2(3840.0));\n    float2 param = _6643 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _6661 = fract(_6637) - float2(0.5);\n    float2 param_1 = _6643 + float2(3.0);\n    float2 param_2 = _6643 + float2(29.0);\n    float2 _6679 = _6661 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _6643 + float2(17.0);\n    float _6691 = fract((_548.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _6694 = length(_6679);\n    float _6699 = _6694 - (_6691 * 0.3499999940395355224609375);\n    return (_6679 / float2(fast::max(_6694, 9.9999997473787516355514526367188e-05))) * ((sin(_6699 * 70.0) * (((1.0 - _6691) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6699)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_6661.x), abs(_6661.y))))) * _6629);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _6953 = fast::clamp(_548.fa_weather.x, 0.0, 1.0);\n    float wet = _6953;\n    float _6957 = fast::clamp(_548.fa_weather.y, 0.0, 1.0);\n    float snow = _6957;\n    float _6961 = fast::clamp(_548.fa_weather.w, 0.0, 1.0);\n    float pud = _6961;\n    if (((_6953 <= 0.0) && (_6957 <= 0.0)) && (_6961 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _6979 = 1.0 - fa_shelter(param, _548, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _6981 = wet;\n    float _6982 = _6981 * _6979;\n    wet = _6982;\n    float _6984 = snow;\n    float _6985 = _6984 * _6979;\n    snow = _6985;\n    float _6987 = pud;\n    float _6988 = _6987 * _6979;\n    pud = _6988;\n    if (((_6982 <= 0.0) && (_6985 <= 0.0)) && (_6988 <= 0.0))\n    {\n        return;\n    }\n    float3 _7003 = s.normal;\n    float _7007 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_7003).y);\n    float _7010 = s.metallic;\n    float _7012 = 1.0 - fast::clamp(_7010, 0.0, 1.0);\n    float _7016 = 1.0 - _7007;\n    float _7017 = wet * _7016;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7017) * _7012));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _7017);\n    float _7040 = (0.300000011920928955078125 * _7017) * _7012;\n    if (_7040 > s.clearcoat)\n    {\n        s.clearcoat = _7040;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7053;\n    if (pud > 0.0)\n    {\n        _7053 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7053 = 0.0;\n    }\n    if (_7053 > 0.0)\n    {\n        float2 _7071 = fa_world_pos.xz + fa_weather_origin(_548);\n        float2 param_1 = _7071 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_7071 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7105 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7053) * _7016;\n        if (_7105 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_7105));\n            float _7120 = fast::clamp(_548.fa_weather2.x, 0.0, 1.0);\n            if (_7120 > 0.0)\n            {\n                float2 param_5 = _7071;\n                float param_6 = _7120;\n                float param_7 = fa_footprint;\n                float2 _7132 = fa_ripples(param_5, param_6, param_7, _548);\n                n += (float3(_7132.x, 0.0, _7132.y) * _7105);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7105));\n            s.metallic *= (1.0 - _7105);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7105);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7105);\n            s.clearcoat = fast::max(s.clearcoat, _7105);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_548.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_7007 * 0.949999988079071044921875));\n    s.metallic *= _7016;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7007);\n    s.clearcoat *= _7016;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _548, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_548.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _3925 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _3925;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _548)\n{\n    return 1.0 + (3.0 * fast::clamp(_548.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _548, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4581 = (1.0 - _548.fa_rpa_tile.w) - _548.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4586 = _548.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4581 > 0.0005000000237487256526947021484375)\n    {\n        if (_4586)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _548.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _548, fa_env_smp, fa_probe_atlas) * _4581;\n            }\n        }\n        else\n        {\n            amb = _548.fa_ambient.xyz * _4581;\n        }\n    }\n    bool _4637 = _548.fa_rpa_tile.w > 0.0;\n    if (_4637)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _548.fa_rpa_tile.xy;\n            float param_4 = _548.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _548, fa_env_smp, fa_probe_atlas) * _548.fa_rpa_tile.w);\n        }\n    }\n    bool _4668 = _548.fa_rpb_tile.w > 0.0;\n    if (_4668)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _548.fa_rpb_tile.xy;\n            float param_7 = _548.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _548, fa_env_smp, fa_probe_atlas) * _548.fa_rpb_tile.w);\n        }\n    }\n    if ((_4586 || _4637) || _4668)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_548);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _3945 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3948 = _3945.x;\n    float _3950 = _3945.z;\n    float2 e = float2(_3948, _3950);\n    if (_3945.y < 0.0)\n    {\n        e = float2((1.0 - abs(_3950)) * ((_3948 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3948)) * ((_3950 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _7222 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _7227 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _7232 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _7237 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _7240 = _7237.z < 0.5;\n    bool _7248;\n    if (!_7240)\n    {\n        _7248 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _7248 = _7240;\n    }\n    if (_7248)\n    {\n        return float3(0.0);\n    }\n    float _7255 = fast::max(_7222.w, 9.9999997473787516355514526367188e-05);\n    float3 _7258 = _7227.xyz;\n    float3 _7262 = _7222.xyz;\n    float3 _7266 = (fa_world_pos - _7262) / float3(_7255);\n    float3 _7275 = fast::min(_7266 + float3(0.5), (_7258 - float3(0.5)) - _7266);\n    float _7284 = fast::min(_7275.x, fast::min(_7275.y, _7275.z));\n    if (!(_7284 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _7299 = _7258 - float3(1.0);\n    float3 _7300 = fast::clamp(_7266, float3(0.0), _7299);\n    float3 _7308 = fast::min(floor(_7300), fast::max(_7258 - float3(2.0), float3(0.0)));\n    float3 _7312 = _7300 - _7308;\n    float3 _7323 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7255));\n    int _7328 = int(_7232.y + 0.5);\n    float _7333 = 0.3257350027561187744140625 * n.y;\n    float _7337 = 0.3257350027561187744140625 * n.z;\n    float _7341 = 0.3257350027561187744140625 * n.x;\n    float _7348 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7355 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7364 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7371 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7384 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _7391 = 8 + int(_7237.w);\n    float _7418;\n    float _7431;\n    float _7445;\n    for (int k = 0; k < _7391; k++)\n    {\n        float _7404 = float(k & 1);\n        float _7408 = float((k >> 1) & 1);\n        float _7412 = float((k >> 2) & 1);\n        if (_7404 > 0.5)\n        {\n            _7418 = _7312.x;\n        }\n        else\n        {\n            _7418 = 1.0 - _7312.x;\n        }\n        if (_7408 > 0.5)\n        {\n            _7431 = _7312.y;\n        }\n        else\n        {\n            _7431 = 1.0 - _7312.y;\n        }\n        if (_7412 > 0.5)\n        {\n            _7445 = _7312.z;\n        }\n        else\n        {\n            _7445 = 1.0 - _7312.z;\n        }\n        float _7455 = (_7418 * _7431) * _7445;\n        if (!(_7455 > 0.0))\n        {\n            continue;\n        }\n        float3 _7468 = fast::min(_7308 + float3(_7404, _7408, _7412), _7299);\n        int _7488 = int(((_7232.x + _7468.x) + (_7227.x * (_7468.y + (_7227.y * _7468.z)))) + 0.5);\n        float2 _7503 = float2(float(_7488 % _7328) * 10.0, 1024.0 + (float(_7488 / _7328) * 11.0));\n        float2 param_4 = _7503 + float2(9.5, 10.5);\n        float4 _7511 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _7514 = _7511.y < 0.5;\n        bool _7523;\n        if (!_7514)\n        {\n            _7523 = _7511.x > _7237.y;\n        }\n        else\n        {\n            _7523 = _7514;\n        }\n        if (_7523)\n        {\n            continue;\n        }\n        float3 _7535 = _7323 - (_7262 + (_7468 * _7255));\n        float _7538 = length(_7535);\n        float3 _7544 = _7535 / float3(fast::max(_7538, 9.9999997473787516355514526367188e-05));\n        float _7554 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_7544, n) + 1.0) * 0.5);\n        float w = _7455 * (_7554 * _7554);\n        float3 param_5 = _7544;\n        float2 param_6 = (_7503 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _7573 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _7580 = _7538 / fast::max(_7232.z, 9.9999997473787516355514526367188e-05);\n        float _7583 = _7573.x;\n        if (_7580 > _7583)\n        {\n            float _7596 = fast::max(_7573.y - (_7583 * _7583), 0.0);\n            float _7601 = _7580 - _7583;\n            float _7610 = _7596 / fast::max(_7596 + (_7601 * _7601), 9.9999999600419720025001879548654e-13);\n            w *= ((_7610 * _7610) * _7610);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _7503 + float2(0.5, 10.5);\n        float2 param_8 = _7503 + float2(1.5, 10.5);\n        float2 param_9 = _7503 + float2(2.5, 10.5);\n        float2 param_10 = _7503 + float2(3.5, 10.5);\n        float2 param_11 = _7503 + float2(4.5, 10.5);\n        float2 param_12 = _7503 + float2(5.5, 10.5);\n        float2 param_13 = _7503 + float2(6.5, 10.5);\n        float2 param_14 = _7503 + float2(7.5, 10.5);\n        float2 param_15 = _7503 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _7333)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _7337)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _7341)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _7348)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _7355)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _7364)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _7371)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _7384)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_7284 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _7735;\n    if (_548.fa_gi.z > 0.5)\n    {\n        _7735 = _7237.x;\n    }\n    else\n    {\n        _7735 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_7232.w * _7735);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _7756 = _548.fa_stereo_px.x > 0.0;\n    bool _7764;\n    if (_7756)\n    {\n        _7764 = gl_FragCoord.x >= _548.fa_stereo_px.x;\n    }\n    else\n    {\n        _7764 = _7756;\n    }\n    float4 _7765;\n    if (_7764)\n    {\n        _7765 = _548.fa_camera_pos_r;\n    }\n    else\n    {\n        _7765 = _548.fa_camera_pos;\n    }\n    float3 _7777 = fast::normalize(_7765.xyz - fa_world_pos);\n    int _7782 = int(_548.fa_gi.x + 0.5);\n    int _7787 = int(_548.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _7787) && (k < 8); k++)\n    {\n        int param = _7782 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _7777;\n        float3 _7812 = fa_gi_grid(param, param_1, param_2, param_3, _548, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _7817 = param_3 * left;\n        acc += (_7812 * _7817);\n        left -= _7817;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_548.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _7846 = fa_gi_light(param, param_1, _548, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _7846;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _548, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_548.fa_gi_px.x > 0.5)\n    {\n        float4 _7888 = float4(fa_world_pos, 1.0);\n        float2 _7907 = float2(dot(_548.fa_ct_vpx, _7888), dot(_548.fa_ct_vpy, _7888)) / float2(fast::max(dot(_548.fa_ct_vpw, _7888), 9.9999997473787516355514526367188e-05));\n        float _7916;\n        if (_548.fa_ct_a.y > 0.5)\n        {\n            _7916 = (_7907.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7916 = 0.5 - (_7907.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_7907.x * 0.5) + 0.5, _7916) * _548.fa_ct_a.zw), int2(0), int2(_548.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_548.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _548.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _548, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_548.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _548, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4770 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4778 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4781 = int(_4770);\n    int _4784 = int(_4778);\n    float _4794 = _4778 - float(_4784);\n    int _4849 = (_4781 * 9) + _4784;\n    int _4869 = ((_4781 + 1) * 9) + _4784;\n    return mix(mix(_4845[_4849], _4845[_4849 + 1], _4794), mix(_4845[_4869], _4845[_4869 + 1], _4794), _4770 - float(_4781));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _8784 = false;\n    float _8785 = 1.0;\n    float _8786 = 1.0;\n    float _8787 = 1.0;\n    float _8788 = 0.0;\n    float _8789 = 0.0;\n    float _8790 = 0.0;\n    float _8791 = 0.0;\n    float _8793 = 1.0;\n    bool _8794 = false;\n    float3 _8795 = float3(0.0);\n    float _8796 = 1.0;\n    float _8797 = 1.0;\n    float _8798 = 1.0;\n    float _8799 = 0.0;\n    float _8800 = 0.0;\n    float3 _8801 = float3(1.0, 0.0, 0.0);\n    float3 _8802 = float3(0.0, 0.0, 1.0);\n    float _8803 = 1.0;\n    float _8804 = 1.0;\n    bool _8805 = false;\n    float _8806 = 0.0;\n    float3 _8807 = float3(1.0, 0.0, 0.0);\n    float _8808 = 0.0;\n    float _8809 = 0.0;\n    float3 _8810 = float3(1.0);\n    float _8811 = 0.0;\n    float _4929 = fast::clamp(s.specular, 0.0, 1.0);\n    float _4933 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _4938 = (_4929 != 1.0) || (_4933 != 1.5);\n    bool _4947;\n    if (!_4938)\n    {\n        _4947 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _4947 = _4938;\n    }\n    if (_4947)\n    {\n        float _4955 = (_4933 - 1.0) / (_4933 + 1.0);\n        f0 = mix(fast::min(float3(_4955 * _4955) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _4929, s.albedo, float3(metallic));\n        _8785 = mix(_4929, 1.0, metallic);\n        _8784 = true;\n    }\n    float _4982 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_4982 > 0.0)\n    {\n        float _4990 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _8788 = _4982;\n        _8789 = _4990;\n        float _4997 = _4990 * _4990;\n        _8790 = _4997;\n        _8791 = _4997 * _4997;\n        float _5009 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _8793 = _5009;\n        _8786 = 1.0 - (_4982 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5009, 0.0, 1.0), 5.0))));\n        _8784 = true;\n    }\n    float3 _5028 = fast::max(s.sheen_color, float3(0.0));\n    float _5037 = fast::max(_5028.x, fast::max(_5028.y, _5028.z));\n    if (_5037 > 0.0)\n    {\n        float _5045 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _8794 = true;\n        _8795 = _5028;\n        _8796 = _5045;\n        _8797 = _5045 * _5045;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5045;\n        float _5062 = fa_sheen_albedo(param, param_1);\n        _8799 = _5062;\n        _8798 = 1.0 - fast::min(_5037 * _5062, 1.0);\n        _8784 = true;\n    }\n    _8787 = _8786 * _8798;\n    float _5081 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5081 != 0.0)\n    {\n        float3 _5096 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5096;\n        if (dot(_5096, _5096) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5112 = t;\n        float3 _5113 = fast::normalize(_5112);\n        t = _5113;\n        float3 _5138 = fast::normalize((_5113 * cos(s.anisotropy_rotation)) + ((cross(n, _5113) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _8801 = _5138;\n        _8802 = cross(n, _5138);\n        float _5148 = roughness * roughness;\n        float _5154 = mix(_5148, 1.0, _5081 * _5081);\n        bool _5156 = _5081 > 0.0;\n        _8803 = _5156 ? _5154 : _5148;\n        _8804 = _5156 ? _5148 : _5154;\n        _8800 = _5081;\n        _8784 = true;\n    }\n    float _5173 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5173 > 0.0)\n    {\n        float3 _5188 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5188;\n        if (dot(_5188, _5188) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5203 = t_1;\n        float3 _5204 = fast::normalize(_5203);\n        t_1 = _5204;\n        float3 _5213 = cross(n, _5204) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _8807 = fast::normalize((t_1 * s.hair_flow.x) + (_5213 * s.hair_flow.y));\n        }\n        else\n        {\n            _8807 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5213 * sin(s.anisotropy_rotation)));\n        }\n        _8805 = true;\n        _8806 = _5173;\n        _8808 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _8809 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _8810 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _8811 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5173;\n        _8784 = true;\n    }\n    return FaLayers{ short(_8784), _8785, _8786, _8787, _8788, _8789, _8790, _8791, i.world_normal, _8793, short(_8794), _8795, _8796, _8797, _8798, _8799, _8800, _8801, _8802, _8803, _8804, short(_8805), _8806, _8807, _8808, _8809, _8810, _8811 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4734 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4737 = _4734.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4737 * _4737, exp2((-9.27999973297119140625) * ndv)) * _4737) + _4734.y)) + _4734.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4165 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4172 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4179 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4185 = dot(bx.xyz, d);\n    float _4189 = dot(by.xyz, d);\n    float _4193 = dot(bz.xyz, d);\n    float _4199;\n    if (_4185 > 9.9999999747524270787835121154785e-07)\n    {\n        _4199 = (1.0 - _4165) / _4185;\n    }\n    else\n    {\n        float _4213;\n        if (_4185 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4213 = ((-1.0) - _4165) / _4185;\n        }\n        else\n        {\n            _4213 = 1000000015047466219876688855040.0;\n        }\n        _4199 = _4213;\n    }\n    float tx = _4199;\n    float _4230;\n    if (_4189 > 9.9999999747524270787835121154785e-07)\n    {\n        _4230 = (1.0 - _4172) / _4189;\n    }\n    else\n    {\n        float _4243;\n        if (_4189 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4243 = ((-1.0) - _4172) / _4189;\n        }\n        else\n        {\n            _4243 = 1000000015047466219876688855040.0;\n        }\n        _4230 = _4243;\n    }\n    float ty = _4230;\n    float _4259;\n    if (_4193 > 9.9999999747524270787835121154785e-07)\n    {\n        _4259 = (1.0 - _4179) / _4193;\n    }\n    else\n    {\n        float _4272;\n        if (_4193 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4272 = ((-1.0) - _4179) / _4193;\n        }\n        else\n        {\n            _4272 = 1000000015047466219876688855040.0;\n        }\n        _4259 = _4272;\n    }\n    float _4284 = tx;\n    float _4287 = (_4284 > 0.0) ? _4284 : 1000000015047466219876688855040.0;\n    tx = _4287;\n    float _4288 = ty;\n    float _4291 = (_4288 > 0.0) ? _4288 : 1000000015047466219876688855040.0;\n    ty = _4291;\n    float _4301 = fast::min(_4287, fast::min(_4291, (_4259 > 0.0) ? _4259 : 1000000015047466219876688855040.0));\n    if (_4301 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4317 = (fa_world_pos + (d * _4301)) - posw.xyz;\n    float3 _4322;\n    if (dot(_4317, _4317) > 1.0000000133514319600180897396058e-10)\n    {\n        _4322 = fast::normalize(_4317);\n    }\n    else\n    {\n        _4322 = d;\n    }\n    return _4322;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _3997;\n    if (lv == 0)\n    {\n        _3997 = 0.0;\n    }\n    else\n    {\n        _3997 = res + 2.0;\n    }\n    float _4007;\n    if (lv == 0)\n    {\n        _4007 = 0.0;\n    }\n    else\n    {\n        _4007 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_3997, _4007)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4053;\n    if (res > 64.5)\n    {\n        _4053 = 5.0;\n    }\n    else\n    {\n        _4053 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4068 = fast::clamp(rough, 0.0, 1.0) * (_4053 - 1.0);\n    int _4075 = int(fast::min(floor(_4068), _4053 - 2.0));\n    float _4080 = _4068 - float(_4075);\n    float3 param = d;\n    float2 _4084 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4075;\n    float2 param_4 = _4084;\n    float3 _4094 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4080 < 0.00200000009499490261077880859375)\n    {\n        return _4094;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4075 + 1;\n    float2 param_8 = _4084;\n    return mix(_4094, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4080));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _548, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4348 = (1.0 - _548.fa_rpa_tile.w) - _548.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4352 = _4348 > 0.0005000000237487256526947021484375;\n    bool _4359;\n    if (_4352)\n    {\n        _4359 = _548.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4359 = _4352;\n    }\n    if (_4359)\n    {\n        float _4365 = rough * rough;\n        float _4396 = 0.60000002384185791015625 * _4365;\n        outc = mix(mix(_548.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_548.fa_env_horizon.xyz, _548.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4365)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4396, 0.0500000007450580596923828125 + _4396, d.y))), ((_548.fa_env_sky.xyz + _548.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4365 * 0.60000002384185791015625)) * _4348;\n    }\n    float4 _4460;\n    float4 _4481;\n    float4 _4495;\n    float4 _4509;\n    float4 _4523;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _548.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4348;\n        bool _4450;\n        if (_4352)\n        {\n            _4450 = _548.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4450 = _4352;\n        }\n        bool run = _4450;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4460 = _548.fa_rpa_tile;\n            }\n            else\n            {\n                _4460 = _548.fa_rpb_tile;\n            }\n            origin = _4460.xy;\n            res = _4460.z;\n            wgt = _4460.w;\n            run = _4460.w > 0.0;\n            if (t == 1)\n            {\n                _4481 = _548.fa_rpa_pos;\n            }\n            else\n            {\n                _4481 = _548.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4495 = _548.fa_rpa_bx;\n            }\n            else\n            {\n                _4495 = _548.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4509 = _548.fa_rpa_by;\n            }\n            else\n            {\n                _4509 = _548.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4523 = _548.fa_rpa_bz;\n            }\n            else\n            {\n                _4523 = _548.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4481;\n                float4 param_2 = _4495;\n                float4 param_3 = _4509;\n                float4 param_4 = _4523;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_548);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _548, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5292 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5292, _5292) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5292), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5320;\n            if (L.aniso >= 0.0)\n            {\n                _5320 = L.b;\n            }\n            else\n            {\n                _5320 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5320, v), _5320), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5351 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5351.x) + (float3(L.f90) * _5351.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5421 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5421.x) + _5421.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _548, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _548, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _5472 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _5476 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _5487 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _5487;\n    float3 param_3 = i.view_dir;\n    float param_4 = _5472;\n    float param_5 = _5476;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_5472));\n    FaLayers _5504 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5504;\n    float3 param_8 = _5487;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _5476;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _548, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 ambient(thread const SurfaceInput& i, thread const Surface& s, thread const float3& ambientColor, constant fa_mesh_fs_params& _548, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1, _548, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_548.fa_cl_info.x) + int(_548.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _548, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _548)\n{\n    return li * ((_548.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _548) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _5798;\n    if (fa_lm.z > 0.5)\n    {\n        _5798 = 0.0;\n    }\n    else\n    {\n        _5798 = 1.0 - fast::clamp(_548.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _5809 = _5798 < 1.0;\n    bool _5815;\n    if (_5809)\n    {\n        int param = li;\n        _5815 = fa_light_baked(param, _548, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _5815 = _5809;\n    }\n    return _5815 ? _5798 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _548) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _726 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _739 = (c - (ru * hx)) - p;\n        float3 _745 = ru * (2.0 * hx);\n        float _751 = fast::max(dot(_745, _745), 9.9999999392252902907785028219223e-09);\n        float _755 = dot(_739, _745);\n        float t = fast::clamp((-_755) / _751, 0.0, 1.0);\n        if (_726)\n        {\n            float _770 = dot(r, _745);\n            float _776 = _751 - (_770 * _770);\n            if (abs(_776) > (9.9999997473787516355514526367188e-06 * _751))\n            {\n                t = fast::clamp(((dot(r, _739) * _770) - _755) / _776, 0.0, 1.0);\n            }\n        }\n        return (p + _739) + (_745 * t);\n    }\n    float3 q = p;\n    float _808 = dot(r, axis);\n    bool _816;\n    if (_726)\n    {\n        _816 = abs(_808) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _816 = _726;\n    }\n    if (_816)\n    {\n        float _826 = dot(c - p, axis) / _808;\n        if (_826 > 0.0)\n        {\n            q = p + (r * _826);\n        }\n    }\n    float3 _839 = q - c;\n    float2 xy = float2(dot(_839, ru), dot(_839, uu));\n    if (shape > 0.5)\n    {\n        float _854 = length(xy);\n        if (_854 > hx)\n        {\n            xy *= (hx / _854);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _646 = dot(d, right);\n    float _650 = dot(d, up);\n    float _661;\n    if (((_646 * _646) + (_650 * _650)) > 1.0000000133514319600180897396058e-10)\n    {\n        _661 = precise::atan2(_650, _646) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _661 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_661 - floor(_661)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _497 = abs(d);\n    float _499 = _497.x;\n    float _501 = _497.y;\n    bool _502 = _499 >= _501;\n    bool _510;\n    if (_502)\n    {\n        _510 = _499 >= _497.z;\n    }\n    else\n    {\n        _510 = _502;\n    }\n    int _511;\n    if (_510)\n    {\n        _511 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _525;\n        if (_501 >= _497.z)\n        {\n            _525 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _525 = (d.z > 0.0) ? 4 : 5;\n        }\n        _511 = _525;\n    }\n    return _511;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _892 = fa_light_base(param, _548);\n    bool _896 = _548.fa_ambient.w > 4.5;\n    int param_1 = _892;\n    float4 _900 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _892 + 1;\n    float4 _905 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _908 = _905.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _920 = _896 && (_908 > 2.5);\n    fa_light_is_area = _920;\n    bool _922 = _908 < 0.5;\n    float3 l;\n    if (_922)\n    {\n        l = fast::normalize(_900.xyz);\n        if (_896)\n        {\n            int param_3 = _892 + 6;\n            float4 _936 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_936.z > 0.5)\n            {\n                int param_4 = _892 + 4;\n                float4 _946 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _892 + 5;\n                float4 _951 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _936.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _946.xyz) * _946.w, (-dot(world_pos, _951.xyz)) * _951.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _981 = _900.xyz;\n        float3 _983 = _981 - world_pos;\n        float3 to_light = _983;\n        float _986 = length(_983);\n        float reach = _986;\n        bool front = true;\n        if (_920)\n        {\n            int param_8 = _892 + 7;\n            reach = fast::max(_986 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _892 + 4;\n            float4 _1010 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _892 + 5;\n            float4 _1015 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _892 + 6;\n            float4 _1020 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1021 = _1020.w;\n            int param_12 = _892 + 2;\n            float3 _1028 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1030 = _1021 > 1.5;\n            bool _1038;\n            if (!_1030)\n            {\n                _1038 = dot(_1028, to_light) < 0.0;\n            }\n            else\n            {\n                _1038 = _1030;\n            }\n            front = _1038;\n            float3 r = float3(0.0);\n            bool _1045 = _548.fa_stereo_px.x > 0.0;\n            bool _1056;\n            if (_1045)\n            {\n                _1056 = gl_FragCoord.x >= _548.fa_stereo_px.x;\n            }\n            else\n            {\n                _1056 = _1045;\n            }\n            float4 _1057;\n            if (_1056)\n            {\n                _1057 = _548.fa_camera_pos_r;\n            }\n            else\n            {\n                _1057 = _548.fa_camera_pos;\n            }\n            float3 _1070 = _1057.xyz - world_pos;\n            bool _1074 = dot(n, n) > 0.5;\n            bool _1082;\n            if (_1074)\n            {\n                _1082 = dot(_1070, _1070) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1082 = _1074;\n            }\n            if (_1082)\n            {\n                r = reflect(-fast::normalize(_1070), fast::normalize(n));\n            }\n            float3 param_13 = _981;\n            float3 param_14 = _1028;\n            float3 param_15 = _1010.xyz;\n            float3 param_16 = _1015.xyz;\n            float param_17 = _1010.w;\n            float param_18 = _1015.w;\n            float param_19 = _1021;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1118 = length(to_light);\n        dist = _1118;\n        l = to_light / float3(fast::max(_1118, 9.9999997473787516355514526367188e-05));\n        float _1132 = reach / fast::max(_900.w, 0.001000000047497451305389404296875);\n        float _1138 = fast::clamp(1.0 - (_1132 * _1132), 0.0, 1.0);\n        float _1140;\n        if (front)\n        {\n            _1140 = _1138 * _1138;\n        }\n        else\n        {\n            _1140 = 0.0;\n        }\n        atten = _1140;\n        bool _1151 = _908 < 2.5;\n        if ((_908 > 1.5) && _1151)\n        {\n            int param_22 = _892 + 2;\n            float4 _1159 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1169 = _1159.w;\n            int param_23 = _892 + 3;\n            float4 _1174 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1175 = _1174.x;\n            float cos_inner = _1175;\n            if (_1175 > 1.5)\n            {\n                cos_inner = mix(_1169, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1169, cos_inner, dot(-l, fast::normalize(_1159.xyz)));\n        }\n        if (_896 && (_908 < 1.5))\n        {\n            int param_24 = _892 + 6;\n            float4 _1199 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1199.z > 0.5)\n            {\n                float3 _1207 = -to_light;\n                int param_25 = _892 + 4;\n                int param_26 = _892 + 5;\n                float3 _1221 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1225 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1234 = float3(dot(_1207, _1221), dot(_1207, _1225), dot(_1207, cross(_1221, _1225)));\n                float3 param_27 = _1234;\n                int _1238 = fa_cube_face(param_27);\n                int param_28 = _1238;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1265 = float2(dot(_1234, cross(param_29, param_30)), dot(_1234, param_30)) / float2(fast::max(dot(_1234, param_29), 9.9999997473787516355514526367188e-05));\n                int _1269 = _1238 / 3;\n                float2 param_31 = _1199.xy + (float2(float(_1238 - (_1269 * 3)), float(_1269)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1265.x), 0.5 - (0.5 * _1265.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _892 + 7;\n            float4 _1299 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1299.z > 0.5)\n            {\n                int param_34 = _892 + 2;\n                int param_35 = _892 + 4;\n                int param_36 = _892 + 5;\n                float2 param_37 = _1299.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_896 && _1151)\n            {\n                int param_42 = _892 + 6;\n                float4 _1346 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _892 + 7;\n                float4 _1351 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1354 = _1346.z > 0.5;\n                bool _1361;\n                if (!_1354)\n                {\n                    _1361 = _1351.z > 0.5;\n                }\n                else\n                {\n                    _1361 = _1354;\n                }\n                if (_1361)\n                {\n                    int param_44 = _892 + 2;\n                    float4 _1368 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1372 = fast::normalize(_1368.xyz);\n                    int param_45 = _892 + 4;\n                    float4 _1377 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _892 + 5;\n                    float4 _1382 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1354)\n                    {\n                        float3 _1390 = -to_light;\n                        float _1397 = _1368.w;\n                        float _1413 = 0.5 / fast::max(dot(_1390, _1372) * (sqrt(fast::max(1.0 - (_1397 * _1397), 0.0)) / fast::max(_1397, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1346.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1390, _1377.xyz) * _1413), 0.5 - (dot(_1390, _1382.xyz) * _1413));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1351.z > 0.5)\n                    {\n                        float2 param_49 = _1351.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1372;\n                        float3 param_52 = _1377.xyz;\n                        float3 param_53 = _1382.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _8772 = _905.xyz * atten;\n    if (_896)\n    {\n        _8772 *= fa_light_tint;\n    }\n    int _1481;\n    if (_922)\n    {\n        _1481 = 0;\n    }\n    else\n    {\n        _1481 = ((_908 > 1.5) && (_908 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _8772, atten, 1.0, dist, _1481 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3467 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3470 = _3467.w > 0.5;\n    bool _3480;\n    if (_3470)\n    {\n        _3480 = abs(d - _3467.x) <= tol;\n    }\n    else\n    {\n        _3480 = _3470;\n    }\n    if (_3480)\n    {\n        best = fast::min(best, mod(floor(_3467.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2282 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2286;\n    if (conv.x < 0.5)\n    {\n        _2286 = _2282;\n    }\n    else\n    {\n        _2286 = (conv.y * conv.z) / (conv.z - (_2282 * (conv.z - conv.y)));\n    }\n    return _2286;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _548, thread float4& gl_FragCoord)\n{\n    float _2186;\n    if (gl_FragCoord.x >= _548.fa_stereo_px.x)\n    {\n        _2186 = _548.fa_stereo_px.x;\n    }\n    else\n    {\n        _2186 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2186, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _548, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2235, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2332 = fa_shadow_noise(_548, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2338 = float2(cos(_2332), sin(_2332));\n    float2 dir = _2338;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2347;\n        if (k < 0.0)\n        {\n            _2347 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2347 = k;\n        }\n        float _2366 = fast::clamp((_2347 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2385 = sqrt((float(i) + 0.5) * 0.0625) * _2366;\n            float2 param_3 = uv + (dir * (_2235.fa_shadow_bias.zw * _2385));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2399 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2399 < (zr - (_2385 * plane)))\n            {\n                sum += _2399;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2427 = sum / cnt;\n        float _2437;\n        if (k < 0.0)\n        {\n            _2437 = (-k) / fast::max(_2427, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2437 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2427, 0.0) * unit) * _2437) / texel_m, 1.5, 16.0);\n        dir = _2338;\n    }\n    float lit = 0.0;\n    int _2463 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2463; i_1++)\n    {\n        float _2482 = sqrt((float(i_1) + 0.5) / float(_2463)) * radius;\n        float2 param_7 = uv + (dir * (_2235.fa_shadow_bias.zw * _2482));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2482 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2463);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2235, texture2d<float> fa_shadow_tex)\n{\n    bool _2687 = _548.fa_pbr.z < 0.5;\n    bool _2694;\n    if (!_2687)\n    {\n        _2694 = _2235.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2694 = _2687;\n    }\n    if (_2694)\n    {\n        return 1.0;\n    }\n    int param = (int(_2235.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2707 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2708 = _2707.x;\n    if (_2708 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2717 = int(_2708 + 0.5);\n    int param_1 = _2717;\n    float4 _2721 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2717 + 1;\n    float4 _2726 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2729 = _2721.y;\n    if (_2729 > 0.0)\n    {\n        float _2746 = 1.0 - smoothstep(0.75 * _2729, _2729, length(world - _2235.fa_shadow_eye.xyz));\n        fade = _2746;\n        if (_2746 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2721.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2770 = (_2717 + 2) + (face * 6);\n    int param_4 = _2770;\n    int param_5 = _2770 + 1;\n    int param_6 = _2770 + 3;\n    float4 _2784 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2770 + 4;\n    float4 _2789 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2770 + 5;\n    float4 _2794 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2806 = _2794.x * fast::max(dot(_2784, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2811 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2834 = fast::clamp(dot(n, _2784.xyz), -1.0, 1.0);\n    float _2853 = fast::min(sqrt(1.0 - (_2834 * _2834)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2784, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2856 = _2726.y;\n    float _2858;\n    if (_2856 > 0.0)\n    {\n        _2858 = _2856;\n    }\n    else\n    {\n        _2858 = 1.5 * _2806;\n    }\n    float4 _2878 = float4(world + (n * (_2858 * sqrt(1.0 - (_2811 * _2811)))), 1.0);\n    float _2882 = dot(_2784, _2878);\n    float _2885 = _2794.y;\n    if (_2882 < _2885)\n    {\n        return 1.0;\n    }\n    float2 _2900 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2878), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2878)) / float2(_2882);\n    float _2902 = _2900.x;\n    bool _2905 = _2902 < _2789.x;\n    bool _2914;\n    if (!_2905)\n    {\n        _2914 = _2902 > _2789.z;\n    }\n    else\n    {\n        _2914 = _2905;\n    }\n    bool _2923;\n    if (!_2914)\n    {\n        _2923 = _2900.y < _2789.y;\n    }\n    else\n    {\n        _2923 = _2914;\n    }\n    bool _2932;\n    if (!_2923)\n    {\n        _2932 = _2900.y > _2789.w;\n    }\n    else\n    {\n        _2932 = _2923;\n    }\n    if (_2932)\n    {\n        return 1.0;\n    }\n    float _2938 = _2726.x;\n    float _2940;\n    if (_2938 > 0.0)\n    {\n        _2940 = _2938;\n    }\n    else\n    {\n        _2940 = 1.5 * _2806;\n    }\n    float2 param_9 = _2900;\n    float4 param_10 = _2789;\n    float param_11 = _2882 - (_2940 * (1.0 + (0.5 * _2853)));\n    float param_12 = _2806;\n    float param_13 = 1.0;\n    float param_14 = _2794.z * 0.25;\n    float param_15 = (_2806 * fast::min(_2853, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2885, _2794.z);\n    int param_17 = int(_2721.z + 0.5);\n    float param_18 = _2721.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _548, fa_shadow_smp, gl_FragCoord, _2235, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2235, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3500 = _548.fa_ct_b.w > 0.5;\n    bool _3506;\n    if (_3500)\n    {\n        _3506 = _548.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3506 = _3500;\n    }\n    bool _3512;\n    if (_3506)\n    {\n        _3512 = _2235.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3512 = _3506;\n    }\n    if (_3512)\n    {\n        int param = (int(_2235.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3524 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3525 = _3524.z;\n        if (_3525 > 0.5)\n        {\n            traced = true;\n            float _3538 = dot(_548.fa_ct_fwd.xyz, world) + _548.fa_ct_fwd.w;\n            float _3544 = ((0.00200000009499490261077880859375 * _3538) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3550 = float4(world, 1.0);\n            float _3555 = dot(_548.fa_ct_vpw, _3550);\n            if (_3555 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3572 = float2(dot(_548.fa_ct_vpx, _3550), dot(_548.fa_ct_vpy, _3550)) / float2(_3555);\n                float _3577 = (_3572.x * 0.5) + 0.5;\n                float _3581;\n                if (_548.fa_ct_a.y > 0.5)\n                {\n                    _3581 = (_3572.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3581 = 0.5 - (_3572.y * 0.5);\n                }\n                bool _3597 = _3577 >= 0.0;\n                bool _3603;\n                if (_3597)\n                {\n                    _3603 = _3577 < 1.0;\n                }\n                else\n                {\n                    _3603 = _3597;\n                }\n                bool _3609;\n                if (_3603)\n                {\n                    _3609 = _3581 >= 0.0;\n                }\n                else\n                {\n                    _3609 = _3603;\n                }\n                bool _3615;\n                if (_3609)\n                {\n                    _3615 = _3581 < 1.0;\n                }\n                else\n                {\n                    _3615 = _3609;\n                }\n                if (_3615)\n                {\n                    int2 _3622 = int2(_548.fa_ct_a.zw);\n                    int2 _3633 = clamp(int2(float2(_3577, _3581) * _548.fa_ct_a.zw), int2(0), _3622 - int2(1));\n                    float _3637;\n                    if (_3525 < 1.5)\n                    {\n                        _3637 = 1.0;\n                    }\n                    else\n                    {\n                        _3637 = (_3525 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3652 = fa_screen_tex.read(uint2(_3633), 0);\n                    bool _3655 = _3652.w > 0.5;\n                    bool _3665;\n                    if (_3655)\n                    {\n                        _3665 = abs(_3538 - _3652.x) <= _3544;\n                    }\n                    else\n                    {\n                        _3665 = _3655;\n                    }\n                    if (_3665)\n                    {\n                        best = mod(floor(_3652.z / _3637), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3633 + int2(-1);\n                        int2 param_2 = _3622;\n                        float param_3 = _3538;\n                        float param_4 = _3544;\n                        float param_5 = _3637;\n                        float param_6 = best;\n                        float _3691 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3691;\n                        int2 param_7 = _3633 + int2(0, -1);\n                        int2 param_8 = _3622;\n                        float param_9 = _3538;\n                        float param_10 = _3544;\n                        float param_11 = _3637;\n                        float param_12 = _3691;\n                        float _3706 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3706;\n                        int2 param_13 = _3633 + int2(1, -1);\n                        int2 param_14 = _3622;\n                        float param_15 = _3538;\n                        float param_16 = _3544;\n                        float param_17 = _3637;\n                        float param_18 = _3706;\n                        float _3721 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3721;\n                        int2 param_19 = _3633 + int2(-1, 0);\n                        int2 param_20 = _3622;\n                        float param_21 = _3538;\n                        float param_22 = _3544;\n                        float param_23 = _3637;\n                        float param_24 = _3721;\n                        float _3736 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3736;\n                        int2 param_25 = _3633 + int2(1, 0);\n                        int2 param_26 = _3622;\n                        float param_27 = _3538;\n                        float param_28 = _3544;\n                        float param_29 = _3637;\n                        float param_30 = _3736;\n                        float _3751 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3751;\n                        int2 param_31 = _3633 + int2(-1, 1);\n                        int2 param_32 = _3622;\n                        float param_33 = _3538;\n                        float param_34 = _3544;\n                        float param_35 = _3637;\n                        float param_36 = _3751;\n                        float _3766 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3766;\n                        int2 param_37 = _3633 + int2(0, 1);\n                        int2 param_38 = _3622;\n                        float param_39 = _3538;\n                        float param_40 = _3544;\n                        float param_41 = _3637;\n                        float param_42 = _3766;\n                        float _3781 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3781;\n                        int2 param_43 = _3633 + int2(1);\n                        int2 param_44 = _3622;\n                        float param_45 = _3538;\n                        float param_46 = _3544;\n                        float param_47 = _3637;\n                        float param_48 = _3781;\n                        float _3796 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3796;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3799 = !traced;\n    bool _3806;\n    if (!_3799)\n    {\n        _3806 = _548.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3806 = _3799;\n    }\n    if (_3806)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _548, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2235, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2235)\n{\n    float _2225;\n    if (i == 0)\n    {\n        _2225 = _2235.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2241;\n        if (i == 1)\n        {\n            _2241 = _2235.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2249;\n            if (i == 2)\n            {\n                _2249 = _2235.fa_shadow_split.z;\n            }\n            else\n            {\n                _2249 = _2235.fa_shadow_split.w;\n            }\n            _2241 = _2249;\n        }\n        _2225 = _2241;\n    }\n    return _2225;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _548, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2235, texture2d<float> fa_shadow_tex)\n{\n    float _2528 = fast::max(_2235.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2533 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2539 = sqrt(1.0 - (_2533 * _2533));\n    float _2547 = fast::min(_2539 / fast::max(_2533, 0.20000000298023223876953125), 4.0);\n    float _2552;\n    if (_2235.fa_shadow_bias.y > 0.0)\n    {\n        _2552 = _2235.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2552 = 1.5 * _2235.fa_shadow_info[ci].x;\n    }\n    float4 _2577 = _2235.fa_shadow_mat[ci] * float4(world + (n * (_2552 * _2539)), 1.0);\n    float _2584 = _2577.x;\n    bool _2587 = _2584 < _2235.fa_shadow_rect[ci].x;\n    bool _2596;\n    if (!_2587)\n    {\n        _2596 = _2584 > _2235.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2596 = _2587;\n    }\n    bool _2605;\n    if (!_2596)\n    {\n        _2605 = _2577.y < _2235.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2605 = _2596;\n    }\n    bool _2614;\n    if (!_2605)\n    {\n        _2614 = _2577.y > _2235.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2614 = _2605;\n    }\n    bool _2621;\n    if (!_2614)\n    {\n        _2621 = _2577.z > 1.0;\n    }\n    else\n    {\n        _2621 = _2614;\n    }\n    if (_2621)\n    {\n        return -1.0;\n    }\n    float _2629;\n    if (_2235.fa_shadow_bias.x > 0.0)\n    {\n        _2629 = _2235.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2629 = 1.5 * _2235.fa_shadow_info[ci].x;\n    }\n    float2 param = _2577.xy;\n    float4 param_1 = _2235.fa_shadow_rect[ci];\n    float param_2 = _2577.z - ((_2629 * (1.0 + (0.5 * _2547))) / _2528);\n    float param_3 = _2235.fa_shadow_info[ci].x;\n    float param_4 = _2528;\n    float param_5 = _2528 * 0.25;\n    float param_6 = ((_2235.fa_shadow_info[ci].x * fast::min(_2547, 3.0)) * 0.5) / _2528;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2235.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2235.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _548, fa_shadow_smp, gl_FragCoord, _2235, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _548, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2235, texture2d<float> fa_shadow_tex)\n{\n    if (_548.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3007 = int(_2235.fa_shadow_cfg.x + 0.5);\n    if (_3007 < 1)\n    {\n        return 1.0;\n    }\n    float _3022 = dot(world - _2235.fa_shadow_eye.xyz, _2235.fa_shadow_fwd.xyz);\n    int param = _3007 - 1;\n    if (_3022 > fa_shadow_split_at(param, _2235))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3034 = _3007 > 1;\n    bool _3041;\n    if (_3034)\n    {\n        _3041 = _3022 > _2235.fa_shadow_split.x;\n    }\n    else\n    {\n        _3041 = _3034;\n    }\n    if (_3041)\n    {\n        ci = 1;\n    }\n    bool _3045 = _3007 > 2;\n    bool _3052;\n    if (_3045)\n    {\n        _3052 = _3022 > _2235.fa_shadow_split.y;\n    }\n    else\n    {\n        _3052 = _3045;\n    }\n    if (_3052)\n    {\n        ci = 2;\n    }\n    bool _3056 = _3007 > 3;\n    bool _3063;\n    if (_3056)\n    {\n        _3063 = _3022 > _2235.fa_shadow_split.z;\n    }\n    else\n    {\n        _3063 = _3056;\n    }\n    if (_3063)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3074 = min(_3007, 4);\n    float _3115;\n    for (int c = ci; c < _3074; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3094 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _548, fa_shadow_smp, gl_FragCoord, _2235, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3094;\n            break;\n        }\n        if (_3094 < 0.0)\n        {\n            continue;\n        }\n        s = _3094;\n        ci = c;\n        if (_2235.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3115 = fa_shadow_split_at(param_5, _2235);\n            }\n            else\n            {\n                _3115 = _2235.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3134 = _2235.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2235) - _3115, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3022 - (fa_shadow_split_at(param_7, _2235) - _3134)) / _3134, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3166;\n        if ((ci + 1) < _3007)\n        {\n            _3166 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3166 = 1.0;\n        }\n        s = mix(s, _3166, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _548, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2235, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3274 = _548.fa_ct_b.y > 0.5;\n    bool _3280;\n    if (_3274)\n    {\n        _3280 = _548.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3280 = _3274;\n    }\n    if (_3280)\n    {\n        float _3294 = dot(_548.fa_ct_fwd.xyz, fa_world_pos) + _548.fa_ct_fwd.w;\n        float4 _3302 = float4(fa_world_pos, 1.0);\n        float _3308 = dot(_548.fa_ct_vpw, _3302);\n        if (_3308 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3327 = float2(dot(_548.fa_ct_vpx, _3302), dot(_548.fa_ct_vpy, _3302)) / float2(_3308);\n            float _3332 = (_3327.x * 0.5) + 0.5;\n            float _3336;\n            if (_548.fa_ct_a.y > 0.5)\n            {\n                _3336 = (_3327.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3336 = 0.5 - (_3327.y * 0.5);\n            }\n            bool _3352 = _3332 >= 0.0;\n            bool _3358;\n            if (_3352)\n            {\n                _3358 = _3332 < 1.0;\n            }\n            else\n            {\n                _3358 = _3352;\n            }\n            bool _3364;\n            if (_3358)\n            {\n                _3364 = _3336 >= 0.0;\n            }\n            else\n            {\n                _3364 = _3358;\n            }\n            bool _3370;\n            if (_3364)\n            {\n                _3370 = _3336 < 1.0;\n            }\n            else\n            {\n                _3370 = _3364;\n            }\n            if (_3370)\n            {\n                float4 _3395 = fa_screen_tex.read(uint2(clamp(int2(float2(_3332, _3336) * _548.fa_ct_a.zw), int2(0), int2(_548.fa_ct_a.zw) - int2(1))), 0);\n                bool _3398 = _3395.w > 0.5;\n                bool _3414;\n                if (_3398)\n                {\n                    _3414 = abs(_3294 - _3395.x) <= (((0.00200000009499490261077880859375 * _3294) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3414 = _3398;\n                }\n                if (_3414)\n                {\n                    rt_hit = true;\n                    rt_vis = _3395.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3421 = !rt_hit;\n    bool _3428;\n    if (!_3421)\n    {\n        _3428 = _548.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3428 = _3421;\n    }\n    if (_3428)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _548, fa_shadow_smp, gl_FragCoord, _2235, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3444;\n        if (_548.fa_ct_b.z > 0.5)\n        {\n            _3444 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3444 = rt_vis;\n        }\n        return _3444;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2235, texture2d<float> fa_screen_tex)\n{\n    bool _5525 = _548.fa_ct_a.x < 0.5;\n    bool _5532;\n    if (!_5525)\n    {\n        _5532 = _2235.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5532 = _5525;\n    }\n    if (_5532)\n    {\n        return 1.0;\n    }\n    int param = (int(_2235.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5545 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5546 = _5545.y;\n    float len = _5546;\n    if (_5546 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5556 = _548.fa_stereo_px.x > 0.0;\n    bool _5564;\n    if (_5556)\n    {\n        _5564 = gl_FragCoord.x >= _548.fa_stereo_px.x;\n    }\n    else\n    {\n        _5564 = _5556;\n    }\n    float4 _5565;\n    if (_5564)\n    {\n        _5565 = _548.fa_camera_pos_r;\n    }\n    else\n    {\n        _5565 = _548.fa_camera_pos;\n    }\n    float _5576 = length(world - _5565.xyz);\n    float _5585 = 1.0 - smoothstep(0.5 * _548.fa_ct_b.x, _548.fa_ct_b.x, _5576);\n    if (_5585 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5591 = len;\n    float _5594 = fast::min(_5591, 0.89999997615814208984375 * dist);\n    len = _5594;\n    float _5599 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5576);\n    float _5604 = _5599 + (0.5 * _5594);\n    float3 _5610 = world + (gn * _5599);\n    float _5612 = fa_shadow_noise(_548, gl_FragCoord);\n    float occ = 0.0;\n    float _5673;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5627 = (float(k) + _5612) * 0.083333335816860198974609375;\n        float3 _5635 = _5610 + (l * (_5627 * len));\n        float4 _5641 = float4(_5635, 1.0);\n        float _5646 = dot(_548.fa_ct_vpw, _5641);\n        if (_5646 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5664 = float2(dot(_548.fa_ct_vpx, _5641), dot(_548.fa_ct_vpy, _5641)) / float2(_5646);\n        float _5668 = _5664.x * 0.5;\n        float _5669 = _5668 + 0.5;\n        if (_548.fa_ct_a.y > 0.5)\n        {\n            _5673 = (_5664.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5673 = 0.5 - (_5664.y * 0.5);\n        }\n        bool _5689 = _5669 < 0.0;\n        bool _5696;\n        if (!_5689)\n        {\n            _5696 = _5669 >= 1.0;\n        }\n        else\n        {\n            _5696 = _5689;\n        }\n        bool _5703;\n        if (!_5696)\n        {\n            _5703 = _5673 < 0.0;\n        }\n        else\n        {\n            _5703 = _5696;\n        }\n        bool _5710;\n        if (!_5703)\n        {\n            _5710 = _5673 >= 1.0;\n        }\n        else\n        {\n            _5710 = _5703;\n        }\n        if (_5710)\n        {\n            break;\n        }\n        float4 _5734 = fa_screen_tex.read(uint2(clamp(int2(float2(_5669, _5673) * _548.fa_ct_a.zw), int2(0), int2(_548.fa_ct_a.zw) - int2(1))), 0);\n        if (_5734.w < 0.5)\n        {\n            continue;\n        }\n        float _5752 = (dot(_548.fa_ct_fwd.xyz, _5635) + _548.fa_ct_fwd.w) - _5734.x;\n        if ((_5752 > _5599) && (_5752 < _5604))\n        {\n            occ = fast::max(occ, (1.0 - (_5627 * _5627)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5669, 0.5 - _5668), fast::min(_5673, 1.0 - _5673))));\n        }\n    }\n    return 1.0 - (occ * _5585);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2235, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _5883 = fa_baked_keep(param, _548, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_5883 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _548, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _5909 = fa_light_sample_n(param_2, param_3, param_4, _548, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _8940 = _5909.color;\n    float _8941 = _5909.attenuation;\n    float _8942 = _5909.shadow;\n    bool _5912 = _5909.type == 0;\n    if (_5912 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _5909.direction;\n        float _5923 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _548, fa_shadow_smp, gl_FragCoord, _2235, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _8942 = _5923;\n        _8940 *= _5923;\n    }\n    else\n    {\n        bool _5934 = _5909.type != 0;\n        bool _5940;\n        if (_5934)\n        {\n            _5940 = _8941 > 0.0;\n        }\n        else\n        {\n            _5940 = _5934;\n        }\n        if (_5940)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _548);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _5909.direction;\n            float _5959 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _548, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2235, fa_shadow_tex, fa_screen_tex);\n            _8942 = _5959;\n            _8940 *= _5959;\n        }\n    }\n    bool _5969 = _548.fa_ct_a.x > 0.5;\n    bool _5975;\n    if (_5969)\n    {\n        _5975 = _8941 > 0.0;\n    }\n    else\n    {\n        _5975 = _5969;\n    }\n    if (_5975)\n    {\n        float _5982;\n        if (_5912)\n        {\n            _5982 = 1000000000.0;\n        }\n        else\n        {\n            _5982 = _5909._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _5909.direction;\n        float param_18 = _5982;\n        float _6000 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _548, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2235, fa_screen_tex);\n        _8942 *= _6000;\n        _8940 *= _6000;\n    }\n    float _6013 = _8941;\n    float _6014 = _6013 * _5883;\n    _8941 = _6014;\n    float3 _6018 = _8940;\n    float3 _6019 = _6018 * _5883;\n    _8940 = _6019;\n    return LightSample{ _5909.direction, _6019, _6014, _8942, _5909._distance, _5909.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l)\n{\n    return float3(0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2235)\n{\n    if (_2235.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3194 = int(_2235.fa_shadow_cfg.x + 0.5);\n    float _3204 = dot(world - _2235.fa_shadow_eye.xyz, _2235.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3209 = _3194 > 0;\n    bool _3218;\n    if (_3209)\n    {\n        int param = _3194 - 1;\n        _3218 = _3204 <= fa_shadow_split_at(param, _2235);\n    }\n    else\n    {\n        _3218 = _3209;\n    }\n    if (_3218)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3224 = _3194 > 1;\n        bool _3231;\n        if (_3224)\n        {\n            _3231 = _3204 > _2235.fa_shadow_split.x;\n        }\n        else\n        {\n            _3231 = _3224;\n        }\n        if (_3231)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3237 = _3194 > 2;\n        bool _3244;\n        if (_3237)\n        {\n            _3244 = _3204 > _2235.fa_shadow_split.y;\n        }\n        else\n        {\n            _3244 = _3237;\n        }\n        if (_3244)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3250 = _3194 > 3;\n        bool _3257;\n        if (_3250)\n        {\n            _3257 = _3204 > _2235.fa_shadow_split.z;\n        }\n        else\n        {\n            _3257 = _3250;\n        }\n        if (_3257)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _6101 = int2(frag) & int2(3);\n    int _6104 = _6101.x;\n    int _6107 = _6101.y;\n    int _6108 = _6107 & 1;\n    int _6121 = _6107 >> 1;\n    return (float((4 * ((2 * ((_6104 & 1) ^ _6108)) + _6108)) + ((2 * ((_6104 >> 1) ^ _6121)) + _6121)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _548, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _6144 = _548.fa_retro.z > 0.5;\n    if (_6144)\n    {\n        float3 param = c;\n        float3 _6149 = fa_linear_to_srgb(param);\n        c = _6149;\n    }\n    float _6154 = exp2(_548.fa_retro.x) - 1.0;\n    float _6159;\n    if (_548.fa_retro.y > 0.5)\n    {\n        float _6169;\n        if (gl_FragCoord.x >= _548.fa_stereo_px.x)\n        {\n            _6169 = _548.fa_stereo_px.x;\n        }\n        else\n        {\n            _6169 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6169, 0.0);\n        _6159 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6159 = 0.5;\n    }\n    c = floor((c * _6154) + float3(_6159)) / float3(_6154);\n    if (_6144)\n    {\n        float3 param_2 = c;\n        float3 _6199 = fa_srgb_to_linear(param_2);\n        c = _6199;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _548 [[buffer(1)]], constant fa_shadows& _2235 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _8501 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _8501 = -_8501;\n    }\n    float2 param = in.fa_uv;\n    float2 _8022 = fa_retro_uv(param, _548, gl_FragCoord);\n    bool _8029 = _548.fa_stereo_px.x > 0.0;\n    bool _8037;\n    if (_8029)\n    {\n        _8037 = gl_FragCoord.x >= _548.fa_stereo_px.x;\n    }\n    else\n    {\n        _8037 = _8029;\n    }\n    float4 _8038;\n    if (_8037)\n    {\n        _8038 = _548.fa_camera_pos_r;\n    }\n    else\n    {\n        _8038 = _548.fa_camera_pos;\n    }\n    float3 _8050 = fast::normalize(_8038.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _548, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _8501, in.fa_world_tangent, _8022, in.fa_vertex_color, _8050, short(gl_FrontFacing) };\n    Surface _8058 = fa_standard_surface(param_2, _548, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _8540 = _8058.albedo;\n    float _8541 = _8058.alpha;\n    float3 _8542 = _8058.normal;\n    float _8543 = _8058.metallic;\n    float _8544 = _8058.roughness;\n    float _8545 = _8058.occlusion;\n    float3 _8546 = _8058.emission;\n    float _8547 = _8058.clearcoat;\n    float _8548 = _8058.clearcoat_roughness;\n    float3 _8549 = _8058.sheen_color;\n    float _8550 = _8058.sheen_roughness;\n    float _8551 = _8058.anisotropy;\n    float _8552 = _8058.anisotropy_rotation;\n    float _8553 = _8058.specular;\n    float _8554 = _8058.ior;\n    float3 _8555 = _8058.specular_color;\n    float _8556 = _8058.transmission;\n    float _8557 = _8058.thickness;\n    float3 _8558 = _8058.attenuation_color;\n    float _8559 = _8058.attenuation_distance;\n    float _8560 = _8058.hair;\n    float _8561 = _8058.hair_shift;\n    float _8562 = _8058.hair_secondary_shift;\n    float3 _8563 = _8058.hair_secondary_color;\n    float _8564 = _8058.hair_wrap;\n    float2 _8565 = _8058.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _8501, in.fa_world_tangent, _8022, in.fa_vertex_color, _8050, short(gl_FrontFacing) };\n    Surface param_4 = _8058;\n    surface(param_3, param_4);\n    _8540 = param_4.albedo;\n    _8541 = param_4.alpha;\n    _8542 = param_4.normal;\n    _8543 = param_4.metallic;\n    _8544 = param_4.roughness;\n    _8545 = param_4.occlusion;\n    _8546 = param_4.emission;\n    _8547 = param_4.clearcoat;\n    _8548 = param_4.clearcoat_roughness;\n    _8549 = param_4.sheen_color;\n    _8550 = param_4.sheen_roughness;\n    _8551 = param_4.anisotropy;\n    _8552 = param_4.anisotropy_rotation;\n    _8553 = param_4.specular;\n    _8554 = param_4.ior;\n    _8555 = param_4.specular_color;\n    _8556 = param_4.transmission;\n    _8557 = param_4.thickness;\n    _8558 = param_4.attenuation_color;\n    _8559 = param_4.attenuation_distance;\n    _8560 = param_4.hair;\n    _8561 = param_4.hair_shift;\n    _8562 = param_4.hair_secondary_shift;\n    _8563 = param_4.hair_secondary_color;\n    _8564 = param_4.hair_wrap;\n    _8565 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _8501;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _548, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _8540 = param_7;\n    _8542 = param_8;\n    if (_548.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _8540, _8541, _8542, _8543, _8544, _8545, _8546, _8547, _8548, _8549, _8550, _8551, _8552, _8553, _8554, _8555, _8556, _8557, _8558, _8559, _8560, _8561, _8562, _8563, _8564, _8565 };\n        float3 param_10 = _8501;\n        fa_apply_weather(param_9, param_10, fa_footprint, _548, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _8540 = param_9.albedo;\n        _8541 = param_9.alpha;\n        _8542 = param_9.normal;\n        _8543 = param_9.metallic;\n        _8544 = param_9.roughness;\n        _8545 = param_9.occlusion;\n        _8546 = param_9.emission;\n        _8547 = param_9.clearcoat;\n        _8548 = param_9.clearcoat_roughness;\n        _8549 = param_9.sheen_color;\n        _8550 = param_9.sheen_roughness;\n        _8551 = param_9.anisotropy;\n        _8552 = param_9.anisotropy_rotation;\n        _8553 = param_9.specular;\n        _8554 = param_9.ior;\n        _8555 = param_9.specular_color;\n        _8556 = param_9.transmission;\n        _8557 = param_9.thickness;\n        _8558 = param_9.attenuation_color;\n        _8559 = param_9.attenuation_distance;\n        _8560 = param_9.hair;\n        _8561 = param_9.hair_shift;\n        _8562 = param_9.hair_secondary_shift;\n        _8563 = param_9.hair_secondary_color;\n        _8564 = param_9.hair_wrap;\n        _8565 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_548.fa_emissive.w > 0.5)\n    {\n        result = _8540;\n    }\n    else\n    {\n        float3 _8109 = _8542;\n        float3 _8110 = fast::normalize(_8109);\n        _8542 = _8110;\n        float3 param_11 = _8110;\n        SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _8501, in.fa_world_tangent, _8022, in.fa_vertex_color, _8050, short(gl_FrontFacing) };\n        Surface param_13 = Surface{ _8540, _8541, _8542, _8543, _8544, _8545, _8546, _8547, _8548, _8549, _8550, _8551, _8552, _8553, _8554, _8555, _8556, _8557, _8558, _8559, _8560, _8561, _8562, _8563, _8564, _8565 };\n        float3 param_14 = fa_indirect_diffuse(param_11, _548, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap);\n        float3 lit = ambient(param_12, param_13, param_14, _548, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        int _8129 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _8129; ln++)\n        {\n            int param_15 = ln;\n            int _8142 = fa_cl_light(param_15, _548, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_16 = _8142;\n            if (fa_baked_keep(param_16, _548, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_17 = _8142;\n            float3 param_18 = in.fa_world_pos;\n            float3 param_19 = _8501;\n            LightSample _8158 = fa_light_shadowed(param_17, param_18, param_19, fa_rt_slope, _548, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2235, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            SurfaceInput param_20 = SurfaceInput{ in.fa_world_pos, _8501, in.fa_world_tangent, _8022, in.fa_vertex_color, _8050, short(gl_FrontFacing) };\n            Surface param_21 = Surface{ _8540, _8541, _8542, _8543, _8544, _8545, _8546, _8547, _8548, _8549, _8550, _8551, _8552, _8553, _8554, _8555, _8556, _8557, _8558, _8559, _8560, _8561, _8562, _8563, _8564, _8565 };\n            LightSample param_22 = _8158;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    float3 _8173 = result;\n    float3 _8174 = _8173 + _8546;\n    result = _8174;\n    float3 param_23 = _8174;\n    float3 param_24 = in.fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24, _2235);\n    bool _8183 = _548.fa_fog.w > 0.0;\n    bool _8190;\n    if (!_8183)\n    {\n        _8190 = _548.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _8190 = _8183;\n    }\n    if (_8190)\n    {\n        bool _8206;\n        if (_8029)\n        {\n            _8206 = gl_FragCoord.x >= _548.fa_stereo_px.x;\n        }\n        else\n        {\n            _8206 = _8029;\n        }\n        float4 _8207;\n        if (_8206)\n        {\n            _8207 = _548.fa_camera_pos_r;\n        }\n        else\n        {\n            _8207 = _548.fa_camera_pos;\n        }\n        float3 _8217 = in.fa_world_pos - _8207.xyz;\n        float _8223 = dot(_8217, _548.fa_fog_c.xyz);\n        bool _8227 = _548.fa_fog_c.w > 0.5;\n        float _8228;\n        if (_8227)\n        {\n            _8228 = _8223;\n        }\n        else\n        {\n            _8228 = length(_8217);\n        }\n        float _8240 = _8228 - _548.fa_fog_b.x;\n        if (_8240 > 0.0)\n        {\n            float _8249 = _548.fa_fog.w * _8240;\n            float tau = _8249 * _8249;\n            if (_548.fa_fog_b.y > 0.0)\n            {\n                float _8265;\n                if (_8227)\n                {\n                    _8265 = in.fa_world_pos.y - (_548.fa_fog_c.y * _8223);\n                }\n                else\n                {\n                    bool _8285;\n                    if (_8029)\n                    {\n                        _8285 = gl_FragCoord.x >= _548.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _8285 = _8029;\n                    }\n                    float4 _8286;\n                    if (_8285)\n                    {\n                        _8286 = _548.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _8286 = _548.fa_camera_pos;\n                    }\n                    _8265 = _8286.y;\n                }\n                float _8305 = mix(_8265, in.fa_world_pos.y, fast::clamp(_548.fa_fog_b.x / _8228, 0.0, 1.0));\n                float _8309 = in.fa_world_pos.y - _8305;\n                float _8314 = _8305 - _548.fa_fog_b.z;\n                float _8319 = in.fa_world_pos.y - _548.fa_fog_b.z;\n                bool _8322 = _8314 <= 0.0;\n                bool _8323 = !_8322;\n                bool _8329;\n                if (_8323)\n                {\n                    _8329 = _548.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8329 = _8322;\n                }\n                float _8330;\n                if (_8329)\n                {\n                    _8330 = _548.fa_fog_b.y;\n                }\n                else\n                {\n                    _8330 = _548.fa_fog_b.y * exp(-fast::min(_548.fa_fog_b.w * _8314, 80.0));\n                }\n                bool _8357;\n                if (_8323)\n                {\n                    _8357 = _548.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8357 = _8322;\n                }\n                float _8358;\n                if (_8357)\n                {\n                    _8358 = _548.fa_fog_b.y * _8314;\n                }\n                else\n                {\n                    _8358 = (_548.fa_fog_b.y * (1.0 - exp(-fast::min(_548.fa_fog_b.w * _8314, 80.0)))) / _548.fa_fog_b.w;\n                }\n                bool _8383 = _8319 <= 0.0;\n                bool _8390;\n                if (!_8383)\n                {\n                    _8390 = _548.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8390 = _8383;\n                }\n                float _8391;\n                if (_8390)\n                {\n                    _8391 = _548.fa_fog_b.y * _8319;\n                }\n                else\n                {\n                    _8391 = (_548.fa_fog_b.y * (1.0 - exp(-fast::min(_548.fa_fog_b.w * _8319, 80.0)))) / _548.fa_fog_b.w;\n                }\n                float _8418;\n                if (abs(_8309) < 0.001000000047497451305389404296875)\n                {\n                    _8418 = _8330;\n                }\n                else\n                {\n                    _8418 = (_8391 - _8358) / _8309;\n                }\n                tau += (_8240 * fast::max(_8418, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_548.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_8228 - _548.fa_retro_b.x) / fast::max(_548.fa_retro_b.y - _548.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _548.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_548.fa_retro.x > 0.0)\n    {\n        float3 param_25 = result;\n        float3 _8488 = fa_retro_depth(param_25, _548, gl_FragCoord);\n        result = _8488;\n    }\n    out.fa_frag_color = float4(result, _8541);\n    return out;\n}\n\n",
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
            "inst_name": "_548",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2235",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _335)\n{\n    int _338 = int(_335.fa_skin_info.y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _335, thread uint& gl_VertexIndex)\n{\n    int _348 = fa_morph_header(fa_anim_header, _335);\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    float4 _357 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _367)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        float4 _419 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + int(gl_VertexIndex)) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _501 = tangent;\n    float3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(_335.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            float4 _533 = tangent;\n            float4 _535 = tangent;\n            float4 _540 = tangent;\n            float3 _542 = _540.xyz * rsqrt(fast::max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _335, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _335, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _97 = _89.fa_retro.x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        float2 _118 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        float2 _134 = (floor(((_119.xy / float2(_122)) * _118) + float2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _146;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread uint& gl_InstanceIndex, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float3 _785 = _574.world_pos;\n    fa_world_pos = _785;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    bool _600 = _89.fa_stereo.x > 0.5;\n    int _601;\n    if (_600)\n    {\n        _601 = int(gl_InstanceIndex) & 1;\n    }\n    else\n    {\n        _601 = 0;\n    }\n    bool _611 = _601 == 1;\n    float4x4 _612;\n    if (_611)\n    {\n        _612 = _89.fa_view_proj_r;\n    }\n    else\n    {\n        _612 = _89.fa_view_proj;\n    }\n    float4 _623 = _612 * float4(_785, 1.0);\n    float4 clip = _623;\n    float4 param_6 = _623;\n    float4 _626 = fa_retro_snap(param_6, _89);\n    clip = _626;\n    float2 param_7 = _574.uv;\n    float4 param_8 = _626;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _89);\n    float inside = 1.0;\n    if (_600)\n    {\n        float _644 = _611 ? 1.0 : (-1.0);\n        float4 _798 = clip;\n        inside = _798.w + (_644 * _798.x);\n        _798.x = (0.5 * _798.x) + ((0.5 * _644) * _798.w);\n        clip = _798;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_skin& _335 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _335, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _89, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, gl_InstanceIndex, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_548",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2235",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _346)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_346.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _359 = int(_346.fa_skin_layout.x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = as_type<float>(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            float4 _492 = float4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _79)\n{\n    float3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * _79.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _79)\n{\n    bool _86 = _79.fa_retro.x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        float2 _107 = float2(_79.fa_retro.x * _79.fa_retro.y, _79.fa_retro.x) * 0.5;\n        float4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        float2 _123 = (floor(((_108.xy / float2(_111)) * _107) + float2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _79)\n{\n    float2 _135;\n    if (_79.fa_retro.z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _79, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread uint& gl_InstanceIndex, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _79);\n    float3 _773 = _566.world_pos;\n    fa_world_pos = _773;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    bool _592 = _79.fa_stereo.x > 0.5;\n    int _593;\n    if (_592)\n    {\n        _593 = int(gl_InstanceIndex) & 1;\n    }\n    else\n    {\n        _593 = 0;\n    }\n    bool _604 = _593 == 1;\n    float4x4 _605;\n    if (_604)\n    {\n        _605 = _79.fa_view_proj_r;\n    }\n    else\n    {\n        _605 = _79.fa_view_proj;\n    }\n    float4 _616 = _605 * float4(_773, 1.0);\n    float4 clip = _616;\n    float4 param_6 = _616;\n    float4 _619 = fa_retro_snap(param_6, _79);\n    clip = _619;\n    float2 param_7 = _566.uv;\n    float4 param_8 = _619;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _79);\n    float inside = 1.0;\n    if (_592)\n    {\n        float _637 = _604 ? 1.0 : (-1.0);\n        float4 _790 = clip;\n        inside = _790.w + (_637 * _790.x);\n        _790.x = (0.5 * _790.x) + ((0.5 * _637) * _790.w);\n        clip = _790;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _79 [[buffer(0)]], constant fa_skin& _346 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _731 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _346);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _731;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _79, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, gl_InstanceIndex, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_548",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2235",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _372)\n{\n    int _597 = int(_372.fa_skin_info.y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _372, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _607 = fa_morph_header(fa_anim_header, _372);\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    float4 _616 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _626)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        float4 _678 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + int(gl_VertexIndex)) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _760 = tangent;\n    float3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(_372.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            float4 _792 = tangent;\n            float4 _794 = tangent;\n            float4 _799 = tangent;\n            float3 _801 = _799.xyz * rsqrt(fast::max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _372, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _372, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _372)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_372.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _385 = int(_372.fa_skin_layout.x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = as_type<float>(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            float4 _518 = float4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105)\n{\n    float3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * _105.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _105)\n{\n    bool _112 = _105.fa_retro.x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        float2 _133 = float2(_105.fa_retro.x * _105.fa_retro.y, _105.fa_retro.x) * 0.5;\n        float4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        float2 _149 = (floor(((_134.xy / float2(_137)) * _133) + float2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _105)\n{\n    float2 _161;\n    if (_105.fa_retro.z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread uint& gl_InstanceIndex, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _105);\n    float3 _1054 = _833.world_pos;\n    fa_world_pos = _1054;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    bool _859 = _105.fa_stereo.x > 0.5;\n    int _860;\n    if (_859)\n    {\n        _860 = int(gl_InstanceIndex) & 1;\n    }\n    else\n    {\n        _860 = 0;\n    }\n    bool _870 = _860 == 1;\n    float4x4 _871;\n    if (_870)\n    {\n        _871 = _105.fa_view_proj_r;\n    }\n    else\n    {\n        _871 = _105.fa_view_proj;\n    }\n    float4 _882 = _871 * float4(_1054, 1.0);\n    float4 clip = _882;\n    float4 param_6 = _882;\n    float4 _885 = fa_retro_snap(param_6, _105);\n    clip = _885;\n    float2 param_7 = _833.uv;\n    float4 param_8 = _885;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _105);\n    float inside = 1.0;\n    if (_859)\n    {\n        float _903 = _870 ? 1.0 : (-1.0);\n        float4 _1079 = clip;\n        inside = _1079.w + (_903 * _1079.x);\n        _1079.x = (0.5 * _1079.x) + ((0.5 * _903) * _1079.w);\n        clip = _1079;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _105 [[buffer(0)]], constant fa_skin& _372 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _372, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1017 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _372);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1017;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _105, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, gl_InstanceIndex, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_548",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2235",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _75)\n{\n    return _75.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _75)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _75)\n{\n    bool _83 = _75.fa_retro.x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75.fa_retro.x * _75.fa_retro.y, _75.fa_retro.x) * 0.5;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / float2(_108)) * _104) + float2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _75)\n{\n    float2 _132;\n    if (_75.fa_retro.z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _75, constant fa_vel_params& _343, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now(_75);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _75);\n    float3 _612 = _362.world_pos;\n    float4 _373 = float4(_612, 1.0);\n    fa_world_pos = _612;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 _392 = _75.fa_view_proj * _373;\n    float4 clip = _392;\n    float4 param_6 = _392;\n    float4 _398 = fa_retro_snap(param_6, _75);\n    clip = _398;\n    float2 param_7 = _362.uv;\n    float4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _75);\n    fa_pre_depth = -(_75.fa_light_vp * _373).z;\n    fa_pre_r0 = float3(_75.fa_light_vp[0].x, _75.fa_light_vp[1].x, _75.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75.fa_light_vp[0].y, _75.fa_light_vp[1].y, _75.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75.fa_light_vp[0].z, _75.fa_light_vp[1].z, _75.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_347)\n    {\n        float4 _462 = float4(position, 1.0);\n        fa_vel_cur = float3((_343.fa_vel_vp * _373).xyw);\n        fa_vel_prev = float3((_343.fa_vel_prev_vp * float4((_612 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _75 [[buffer(0)]], constant fa_vel_params& _343 [[buffer(2)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _75, _343, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _361)\n{\n    int _364 = int(_361.fa_skin_info.y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex)\n{\n    int _374 = fa_morph_header(fa_anim_header, _361);\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    float4 _383 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _393)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        float4 _445 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + int(gl_VertexIndex)) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _527 = tangent;\n    float3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(_361.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            float4 _559 = tangent;\n            float4 _561 = tangent;\n            float4 _566 = tangent;\n            float3 _568 = _566.xyz * rsqrt(fast::max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _112)\n{\n    return _112.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _112)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _112.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _112)\n{\n    bool _119 = _112.fa_retro.x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        float2 _140 = float2(_112.fa_retro.x * _112.fa_retro.y, _112.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _112)\n{\n    float2 _168;\n    if (_112.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _595 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _604)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _647 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + int(gl_VertexIndex)) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _652.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex)\n{\n    int _688 = int(_361.fa_skin_info.z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _361);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _112, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex, constant fa_vel_params& _797, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = _797.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now(_112);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _112);\n    float3 _1088 = _816.world_pos;\n    float4 _827 = float4(_1088, 1.0);\n    fa_world_pos = _1088;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    float4 _846 = _112.fa_view_proj * _827;\n    float4 clip = _846;\n    float4 param_6 = _846;\n    float4 _852 = fa_retro_snap(param_6, _112);\n    clip = _852;\n    float2 param_7 = _816.uv;\n    float4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _112);\n    fa_pre_depth = -(_112.fa_light_vp * _827).z;\n    fa_pre_r0 = float3(_112.fa_light_vp[0].x, _112.fa_light_vp[1].x, _112.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_112.fa_light_vp[0].y, _112.fa_light_vp[1].y, _112.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_112.fa_light_vp[0].z, _112.fa_light_vp[1].z, _112.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_801)\n    {\n        float4 _915 = float4(position, 1.0);\n        fa_vel_cur = float3((_797.fa_vel_vp * _827).xyw);\n        fa_vel_prev = float3((_797.fa_vel_prev_vp * float4((_1088 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _112 [[buffer(0)]], constant fa_vel_params& _797 [[buffer(2)]], constant fa_skin& _361 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _112, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex, _797, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _375)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_375.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _387 = int(_375.fa_skin_layout.x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = as_type<float>(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            float4 _520 = float4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _105)\n{\n    return _105.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _105.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _105)\n{\n    bool _111 = _105.fa_retro.x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        float2 _132 = float2(_105.fa_retro.x * _105.fa_retro.y, _105.fa_retro.x) * 0.5;\n        float4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        float2 _148 = (floor(((_133.xy / float2(_136)) * _132) + float2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _105)\n{\n    float2 _160;\n    if (_105.fa_retro.z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _375, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_375.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _605 = int(_375.fa_skin_layout.x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = as_type<float>(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            float4 _737 = float4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _375, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _375, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _105, sampler fa_pal_smp, constant fa_skin& _375, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _855, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = _855.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now(_105);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _105);\n    float3 _1150 = _874.world_pos;\n    float4 _885 = float4(_1150, 1.0);\n    fa_world_pos = _1150;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    float4 _904 = _105.fa_view_proj * _885;\n    float4 clip = _904;\n    float4 param_6 = _904;\n    float4 _910 = fa_retro_snap(param_6, _105);\n    clip = _910;\n    float2 param_7 = _874.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _105);\n    fa_pre_depth = -(_105.fa_light_vp * _885).z;\n    fa_pre_r0 = float3(_105.fa_light_vp[0].x, _105.fa_light_vp[1].x, _105.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_105.fa_light_vp[0].y, _105.fa_light_vp[1].y, _105.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_105.fa_light_vp[0].z, _105.fa_light_vp[1].z, _105.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_859)\n    {\n        float4 _974 = float4(position, 1.0);\n        fa_vel_cur = float3((_855.fa_vel_vp * _885).xyw);\n        fa_vel_prev = float3((_855.fa_vel_prev_vp * float4((_1150 + (fa_prev_model(fa_pal_smp, _375, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _105 [[buffer(0)]], constant fa_vel_params& _855 [[buffer(2)]], constant fa_skin& _375 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1105 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _375);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1105;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _105, fa_pal_smp, _375, fa_prev_pal_tex, _855, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _406)\n{\n    int _847 = int(_406.fa_skin_info.y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _857 = fa_morph_header(fa_anim_header, _406);\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    float4 _866 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _876)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        float4 _928 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + int(gl_VertexIndex)) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1010 = tangent;\n    float3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(_406.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            float4 _1042 = tangent;\n            float4 _1044 = tangent;\n            float4 _1049 = tangent;\n            float3 _1051 = _1049.xyz * rsqrt(fast::max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _406, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_406.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _418 = int(_406.fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = as_type<float>(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            float4 _551 = float4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _136)\n{\n    return _136.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _136)\n{\n    float3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * _136.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _136)\n{\n    bool _142 = _136.fa_retro.x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        float2 _163 = float2(_136.fa_retro.x * _136.fa_retro.y, _136.fa_retro.x) * 0.5;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / float2(_167)) * _163) + float2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _136)\n{\n    float2 _191;\n    if (_136.fa_retro.z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_406.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _636 = int(_406.fa_skin_layout.x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = as_type<float>(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            float4 _768 = float4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1078 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1087)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1130 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + int(gl_VertexIndex)) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1135.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1171 = int(_406.fa_skin_info.z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _406);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _406, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _406, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _136, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1275, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = _1275.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now(_136);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _136);\n    float3 _1587 = _1294.world_pos;\n    float4 _1305 = float4(_1587, 1.0);\n    fa_world_pos = _1587;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    float4 _1324 = _136.fa_view_proj * _1305;\n    float4 clip = _1324;\n    float4 param_6 = _1324;\n    float4 _1330 = fa_retro_snap(param_6, _136);\n    clip = _1330;\n    float2 param_7 = _1294.uv;\n    float4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _136);\n    fa_pre_depth = -(_136.fa_light_vp * _1305).z;\n    fa_pre_r0 = float3(_136.fa_light_vp[0].x, _136.fa_light_vp[1].x, _136.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_136.fa_light_vp[0].y, _136.fa_light_vp[1].y, _136.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_136.fa_light_vp[0].z, _136.fa_light_vp[1].z, _136.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1279)\n    {\n        float4 _1393 = float4(position, 1.0);\n        fa_vel_cur = float3((_1275.fa_vel_vp * _1305).xyw);\n        fa_vel_prev = float3((_1275.fa_vel_prev_vp * float4((_1587 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _406, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _136 [[buffer(0)]], constant fa_vel_params& _1275 [[buffer(2)]], constant fa_skin& _406 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _406, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1546 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _406);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1546;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _136, fa_pal_tex, fa_pal_smp, _406, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1275, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
