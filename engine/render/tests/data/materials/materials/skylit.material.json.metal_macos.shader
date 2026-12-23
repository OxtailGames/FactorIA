{
  "format": "factoria.shader/1",
  "engine": "0.74.0",
  "template": "2296aa5d66b287d845de1a76cda01973759855897a2d3fd9f243df1a0b72dc1f",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _57)\n{\n    bool _66 = _57.fa_retro.x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57.fa_retro.x * _57.fa_retro.y, _57.fa_retro.x) * 0.5;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / float2(_91)) * _87) + float2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _57)\n{\n    float2 _115;\n    if (_57.fa_retro.z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57);\n    float3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 _305 = _57.fa_view_proj * float4(_419, 1.0);\n    float4 clip = _305;\n    float4 param_6 = _305;\n    float4 _308 = fa_retro_snap(param_6, _57);\n    clip = _308;\n    float2 param_7 = _278.uv;\n    float4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _57);\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _57 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _4810 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _548, thread float4& gl_FragCoord)\n{\n    float2 _6033;\n    if (_548.fa_retro_b.z > 0.5)\n    {\n        _6033 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6033 = uv;\n    }\n    return _6033;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1476 = _548.fa_cl_info.x < 0.0;\n    bool _1483;\n    if (!_1476)\n    {\n        _1483 = _548.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1483 = _1476;\n    }\n    bool _1491;\n    if (!_1483)\n    {\n        _1491 = _548.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1491 = _1483;\n    }\n    bool _1498;\n    if (!_1491)\n    {\n        _1498 = _548.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1498 = _1491;\n    }\n    bool _1505;\n    if (!_1498)\n    {\n        _1505 = _548.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1505 = _1498;\n    }\n    if (_1505)\n    {\n        return float4(0.0);\n    }\n    float4 _1515 = float4(world_pos, 1.0);\n    float _1521 = dot(_548.fa_cl_vpw, _1515);\n    if (!(_1521 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1543 = float2(dot(_548.fa_cl_vpx, _1515), dot(_548.fa_cl_vpy, _1515)) / float2(_1521);\n    int _1547 = int(_548.fa_cl_grid.x);\n    int _1551 = int(_548.fa_cl_grid.y);\n    int param = (int(_548.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_548.fa_cl_fwd.xyz, world_pos) + _548.fa_cl_fwd.w, _548.fa_cl_grid.w) / _548.fa_cl_grid.w) * _548.fa_cl_grid.z)), 0, int(_548.fa_cl_info.y) - 1) * _1551) + clamp(int(floor(((_1543.y * 0.5) + 0.5) * _548.fa_cl_grid.y)), 0, _1551 - 1)) * _1547)) + clamp(int(floor(((_1543.x * 0.5) + 0.5) * _548.fa_cl_grid.x)), 0, _1547 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1627 = fa_cluster_texel(param, _548, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1627.x), int(_1627.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _5776 = dot(_548.fa_ct_fwd.xyz, world_pos) + _548.fa_ct_fwd.w;\n    float _5779 = fwidth(_5776);\n    bool _5782 = _548.fa_ct_b.y > 0.5;\n    bool _5789;\n    if (!_5782)\n    {\n        _5789 = _548.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _5789 = _5782;\n    }\n    if (_5789)\n    {\n        fa_rt_slope = fast::min(1.5 * _5779, 0.100000001490116119384765625 * _5776);\n    }\n    fa_cl_ndir = int(_548.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5805 = fa_cluster_lookup(param, _548, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _5805.x;\n    fa_cl_local = _5805.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _6017 = fa_linear_to_srgb(param);\n        c = _6017;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _6025 = fa_srgb_to_linear(param_1);\n            c = _6025;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _431;\n    if (bool(i.front_facing))\n    {\n        _431 = i.world_normal;\n    }\n    else\n    {\n        _431 = -i.world_normal;\n    }\n    float3 _455 = fast::normalize(i.world_tangent.xyz - (_431 * dot(_431, i.world_tangent.xyz)));\n    float3 _482 = fast::normalize(((_455 * m.x) + ((cross(_431, _455) * i.world_tangent.w) * m.y)) + (_431 * m.z));\n    float3 _485;\n    if (bool(i.front_facing))\n    {\n        _485 = _482;\n    }\n    else\n    {\n        _485 = -_482;\n    }\n    return _485;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _548, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_548.fa_env_horizon.w));\n    float param = _548.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6165 = fa_tex_fix(param_2, param_3);\n    float4 _9059 = base_t;\n    _9059.x = _6165.x;\n    _9059.y = _6165.y;\n    _9059.z = _6165.z;\n    base_t = _9059;\n    float4 _6179 = (_9059 * _548.fa_base_color) * i.vertex_color;\n    float3 _8821 = i.world_normal;\n    float2 _8844 = float2(0.0);\n    if (_548.fa_maps.z > 0.5)\n    {\n        float param_4 = _548.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_548.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6215 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6215 * 2.0) - float3(1.0);\n        bool _6222 = _548.fa_layers_f.w > 0.5;\n        bool _6229;\n        if (_6222)\n        {\n            _6229 = _548.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _6229 = _6222;\n        }\n        if (_6229)\n        {\n            _8844 = m.xy;\n        }\n        else\n        {\n            float3 _6238 = m;\n            float2 _6240 = _6238.xy * _548.fa_maps.x;\n            float3 _9067 = _6238;\n            _9067.x = _6240.x;\n            _9067.y = _6240.y;\n            m = _9067;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _9067;\n            _8821 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_548.fa_env_horizon.w));\n    float param_10 = _548.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6270 = fa_tex_fix(param_12, param_13);\n    float4 _9070 = mrt;\n    _9070.x = _6270.x;\n    _9070.y = _6270.y;\n    _9070.z = _6270.z;\n    mrt = _9070;\n    float4 _6300 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_548.fa_env_horizon.w));\n    float param_14 = _548.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _6300.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6311 = fa_tex_fix(param_16, param_17);\n    float param_18 = _548.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_548.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6343 = fa_tex_fix(param_20, param_21);\n    float _8826 = _548.fa_layers_a.x;\n    float _8827 = _548.fa_layers_a.y;\n    float _8830 = _548.fa_layers_a.z;\n    float _8829 = _548.fa_layers_b.w;\n    float _8832 = _548.fa_layers_c.x;\n    if (_548.fa_layers_c.z > 0.5)\n    {\n        if (mod(_548.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _8826 *= _6311.y;\n            _8827 *= _6311.z;\n            _8829 *= _6300.w;\n        }\n        if (_548.fa_layers_c.z > 1.5)\n        {\n            _8830 *= mrt.x;\n            _8832 *= mrt.w;\n        }\n    }\n    return Surface{ _6179.xyz, _6179.w, _8821, fast::clamp(_548.fa_pbr.x * _6270.z, 0.0, 1.0), fast::clamp(_548.fa_pbr.y * _6270.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_548.fa_maps.y * (_6311.x - 1.0)), _548.fa_emissive.xyz + (_548.fa_model_emissive.xyz * _6343), _8826, _8827, _548.fa_layers_b.xyz, _8829, _8830, _548.fa_layers_a.w, _8832, _548.fa_layers_c.y, _548.fa_layers_d.xyz, _548.fa_tr_a.x, _548.fa_tr_a.y, _548.fa_tr_b.xyz, _548.fa_tr_a.z, _548.fa_layers_e.x, _548.fa_layers_e.y, _548.fa_layers_e.z, _548.fa_layers_f.xyz, _548.fa_layers_e.w, _8844 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1707 = rect.zw - rect.xy;\n    float2 _1711 = _1707 * atlas;\n    float2 _1715 = ddx * _1711;\n    float2 _1719 = ddy * _1711;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1707)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1715, _1715), dot(_1719, _1719)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1752 = _548.fa_counts.y < 0.5;\n    bool _1759;\n    if (!_1752)\n    {\n        _1759 = _548.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1759 = _1752;\n    }\n    if (_1759)\n    {\n        return;\n    }\n    float3 _1765 = dfdx(world_pos);\n    float3 _1768 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1772 = fa_cluster_texel(param, _548, fa_light_tex, fa_shadow_smp);\n    int _1776 = int(_1772.w);\n    if (_1776 < 1)\n    {\n        return;\n    }\n    int _1786 = int(_548.fa_counts.y + 0.5);\n    int param_1 = _1786;\n    float4 _1790 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1793 = _1790.yz;\n    int _1797 = int(_1790.w);\n    int param_2 = _1786 + 1;\n    float4 _1802 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1803 = _1802.x;\n    int _1809 = int(_548.fa_counts.w + 0.5) - 1;\n    int _1813 = int(_1772.z);\n    float3 _2078;\n    for (int k = 0; k < _1776; k++)\n    {\n        int _1826 = _1813 + k;\n        int param_3 = _1797 + (_1826 >> 2);\n        int _1843 = (_1786 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1826 & 3]) * 7);\n        int param_4 = _1843 + 6;\n        float4 _1848 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1848.w + 0.5) >> _1809) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1843;\n        float4 _1863 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1843 + 1;\n        float4 _1868 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1843 + 2;\n        float4 _1873 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _1876 = _1863.xyz;\n        float _1881 = dot(_1876, world_pos) + _1863.w;\n        float3 _1883 = _1868.xyz;\n        float _1888 = dot(_1883, world_pos) + _1868.w;\n        float3 _1890 = _1873.xyz;\n        float _1895 = dot(_1890, world_pos) + _1873.w;\n        bool _1900 = abs(_1881) > 0.5;\n        bool _1908;\n        if (!_1900)\n        {\n            _1908 = abs(_1888) > 0.5;\n        }\n        else\n        {\n            _1908 = _1900;\n        }\n        bool _1916;\n        if (!_1908)\n        {\n            _1916 = abs(_1895) > 0.5;\n        }\n        else\n        {\n            _1916 = _1908;\n        }\n        if (_1916)\n        {\n            continue;\n        }\n        float _1931 = fast::clamp(dot(geo_normal, fast::normalize(_1890)) * _1848.z, 0.0, 1.0);\n        if (_1931 <= 0.0)\n        {\n            continue;\n        }\n        float _1951 = (fast::clamp((0.5 - abs(_1895)) * 10.0, 0.0, 1.0) * _1931) * _1848.x;\n        float2 _1959 = float2(_1881 + 0.5, 0.5 - _1888);\n        float2 _1969 = float2(dot(_1876, _1765), dot(_1883, _1765));\n        float2 _1979 = float2(dot(_1876, _1768), dot(_1883, _1768));\n        int param_8 = _1843 + 5;\n        float4 _1984 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1843 + 3;\n        float4 _1989 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1843 + 4;\n        float4 _1994 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _1984.xyz;\n        bool _2004 = _1989.z > _1989.x;\n        if (_2004)\n        {\n            float4 param_11 = _1989;\n            float2 param_12 = _1959;\n            float2 param_13 = _1793;\n            float2 param_14 = _1969;\n            float2 param_15 = _1979;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1803 > 0.5) && (_1803 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2030 = fa_dc_to_linear(param_16);\n                float4 _8921 = tx;\n                _8921.x = _2030.x;\n                _8921.y = _2030.y;\n                _8921.z = _2030.z;\n                tx = _8921;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_1951 * tex_a) * _1984.w, 0.0, 1.0)));\n        if (_1994.z > _1994.x)\n        {\n            float4 param_17 = _1994;\n            float2 param_18 = _1959;\n            float2 param_19 = _1793;\n            float2 param_20 = _1969;\n            float2 param_21 = _1979;\n            float4 _2074 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1803 > 1.5)\n            {\n                float3 param_22 = _2074.xyz;\n                float3 _2084 = fa_dc_to_srgb(param_22);\n                _2078 = _2084;\n            }\n            else\n            {\n                _2078 = _2074.xyz;\n            }\n            float3 _2093 = (_2078 * 2.0) - float3(1.0);\n            float2 _2098 = _2093.xy * _1848.y;\n            float3 _2120 = (fast::normalize(_1876) * _2098.x) + (fast::normalize(_1883) * _2098.y);\n            float3 _2123 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2123, fast::normalize((_2123 * fast::max(_2093.z, 0.0500000007450580596923828125)) + (_2120 - (_2123 * dot(_2123, _2120)))), float3(fast::clamp(_1951 * (_2004 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _6674 = ix < org.x;\n    bool _6683;\n    if (!_6674)\n    {\n        _6683 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6683 = _6674;\n    }\n    bool _6691;\n    if (!_6683)\n    {\n        _6691 = iz < org.y;\n    }\n    else\n    {\n        _6691 = _6683;\n    }\n    bool _6700;\n    if (!_6691)\n    {\n        _6700 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6700 = _6691;\n    }\n    if (_6700)\n    {\n        return 0.0;\n    }\n    int _6710 = ((ix & 31) * 32) + (iz & 31);\n    int _6715 = base + (_6710 >> 2);\n    float4 _6726 = fa_light_tex.read(uint2(int2(_6715 & 1023, _6715 >> 10)), 0);\n    int _6729 = _6710 & 3;\n    float _6733;\n    if (_6729 == 0)\n    {\n        _6733 = _6726.x;\n    }\n    else\n    {\n        float _6741;\n        if (_6729 == 1)\n        {\n            _6741 = _6726.y;\n        }\n        else\n        {\n            float _6749;\n            if (_6729 == 2)\n            {\n                _6749 = _6726.z;\n            }\n            else\n            {\n                _6749 = _6726.w;\n            }\n            _6741 = _6749;\n        }\n        _6733 = _6741;\n    }\n    return float(y < (_6733 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_548.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _6779 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _6784 = _6779.xz - float2(0.5);\n    float2 _6787 = floor(_6784);\n    float2 _6791 = _6784 - _6787;\n    int _6795 = int(_6787.x);\n    int _6799 = int(_6787.y);\n    int _6803 = int(_548.fa_weather3.x);\n    int2 _6811 = int2(int(_548.fa_weather3.y), int(_548.fa_weather3.z));\n    int param = _6795;\n    int param_1 = _6799;\n    float _6819 = _6779.y;\n    float param_2 = _6819;\n    int param_3 = _6803;\n    int2 param_4 = _6811;\n    int _6827 = _6795 + 1;\n    int param_5 = _6827;\n    int param_6 = _6799;\n    float param_7 = _6819;\n    int param_8 = _6803;\n    int2 param_9 = _6811;\n    int _6841 = _6799 + 1;\n    int param_10 = _6795;\n    int param_11 = _6841;\n    float param_12 = _6819;\n    int param_13 = _6803;\n    int2 param_14 = _6811;\n    int param_15 = _6827;\n    int param_16 = _6841;\n    float param_17 = _6819;\n    int param_18 = _6803;\n    int2 param_19 = _6811;\n    float _6871 = _6791.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _6871), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _6871), _6791.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _548)\n{\n    return _548.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _6461 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _6471 = _6461 + float3(dot(_6461, _6461.yzx + float3(33.3300018310546875)));\n    return fract((_6471.x + _6471.y) * _6471.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _6485 = floor(p);\n    float2 _6488 = fract(p);\n    float2 _6496 = (_6488 * _6488) * (float2(3.0) - (_6488 * 2.0));\n    float2 _6501 = mod(_6485, float2(period));\n    float2 _6508 = mod(_6485 + float2(1.0), float2(period));\n    float2 param = _6501;\n    float2 param_1 = float2(_6508.x, _6501.y);\n    float _6520 = _6496.x;\n    float2 param_2 = float2(_6501.x, _6508.y);\n    float2 param_3 = _6508;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6520), mix(fa_hash21(param_2), fa_hash21(param_3), _6520), _6496.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _548)\n{\n    float _6563 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6563 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _6571 = xz * 3.0;\n    float2 _6577 = mod(floor(_6571), float2(3840.0));\n    float2 param = _6577 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _6595 = fract(_6571) - float2(0.5);\n    float2 param_1 = _6577 + float2(3.0);\n    float2 param_2 = _6577 + float2(29.0);\n    float2 _6613 = _6595 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _6577 + float2(17.0);\n    float _6625 = fract((_548.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _6628 = length(_6613);\n    float _6633 = _6628 - (_6625 * 0.3499999940395355224609375);\n    return (_6613 / float2(fast::max(_6628, 9.9999997473787516355514526367188e-05))) * ((sin(_6633 * 70.0) * (((1.0 - _6625) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6633)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_6595.x), abs(_6595.y))))) * _6563);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _6887 = fast::clamp(_548.fa_weather.x, 0.0, 1.0);\n    float wet = _6887;\n    float _6891 = fast::clamp(_548.fa_weather.y, 0.0, 1.0);\n    float snow = _6891;\n    float _6895 = fast::clamp(_548.fa_weather.w, 0.0, 1.0);\n    float pud = _6895;\n    if (((_6887 <= 0.0) && (_6891 <= 0.0)) && (_6895 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _6913 = 1.0 - fa_shelter(param, _548, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _6915 = wet;\n    float _6916 = _6915 * _6913;\n    wet = _6916;\n    float _6918 = snow;\n    float _6919 = _6918 * _6913;\n    snow = _6919;\n    float _6921 = pud;\n    float _6922 = _6921 * _6913;\n    pud = _6922;\n    if (((_6916 <= 0.0) && (_6919 <= 0.0)) && (_6922 <= 0.0))\n    {\n        return;\n    }\n    float3 _6937 = s.normal;\n    float _6941 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_6937).y);\n    float _6944 = s.metallic;\n    float _6946 = 1.0 - fast::clamp(_6944, 0.0, 1.0);\n    float _6950 = 1.0 - _6941;\n    float _6951 = wet * _6950;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _6951) * _6946));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _6951);\n    float _6974 = (0.300000011920928955078125 * _6951) * _6946;\n    if (_6974 > s.clearcoat)\n    {\n        s.clearcoat = _6974;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _6987;\n    if (pud > 0.0)\n    {\n        _6987 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _6987 = 0.0;\n    }\n    if (_6987 > 0.0)\n    {\n        float2 _7005 = fa_world_pos.xz + fa_weather_origin(_548);\n        float2 param_1 = _7005 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_7005 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7039 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _6987) * _6950;\n        if (_7039 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_7039));\n            float _7054 = fast::clamp(_548.fa_weather2.x, 0.0, 1.0);\n            if (_7054 > 0.0)\n            {\n                float2 param_5 = _7005;\n                float param_6 = _7054;\n                float param_7 = fa_footprint;\n                float2 _7066 = fa_ripples(param_5, param_6, param_7, _548);\n                n += (float3(_7066.x, 0.0, _7066.y) * _7039);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7039));\n            s.metallic *= (1.0 - _7039);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7039);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7039);\n            s.clearcoat = fast::max(s.clearcoat, _7039);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_548.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_6941 * 0.949999988079071044921875));\n    s.metallic *= _6950;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _6941);\n    s.clearcoat *= _6950;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _548, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_548.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _3890 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _3890;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _548)\n{\n    return 1.0 + (3.0 * fast::clamp(_548.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _548, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4546 = (1.0 - _548.fa_rpa_tile.w) - _548.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4551 = _548.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4546 > 0.0005000000237487256526947021484375)\n    {\n        if (_4551)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _548.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _548, fa_env_smp, fa_probe_atlas) * _4546;\n            }\n        }\n        else\n        {\n            amb = _548.fa_ambient.xyz * _4546;\n        }\n    }\n    bool _4602 = _548.fa_rpa_tile.w > 0.0;\n    if (_4602)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _548.fa_rpa_tile.xy;\n            float param_4 = _548.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _548, fa_env_smp, fa_probe_atlas) * _548.fa_rpa_tile.w);\n        }\n    }\n    bool _4633 = _548.fa_rpb_tile.w > 0.0;\n    if (_4633)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _548.fa_rpb_tile.xy;\n            float param_7 = _548.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _548, fa_env_smp, fa_probe_atlas) * _548.fa_rpb_tile.w);\n        }\n    }\n    if ((_4551 || _4602) || _4633)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_548);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _3910 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3913 = _3910.x;\n    float _3915 = _3910.z;\n    float2 e = float2(_3913, _3915);\n    if (_3910.y < 0.0)\n    {\n        e = float2((1.0 - abs(_3915)) * ((_3913 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3913)) * ((_3915 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _7156 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _7161 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _7166 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _7171 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _7174 = _7171.z < 0.5;\n    bool _7182;\n    if (!_7174)\n    {\n        _7182 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _7182 = _7174;\n    }\n    if (_7182)\n    {\n        return float3(0.0);\n    }\n    float _7189 = fast::max(_7156.w, 9.9999997473787516355514526367188e-05);\n    float3 _7192 = _7161.xyz;\n    float3 _7196 = _7156.xyz;\n    float3 _7200 = (fa_world_pos - _7196) / float3(_7189);\n    float3 _7209 = fast::min(_7200 + float3(0.5), (_7192 - float3(0.5)) - _7200);\n    float _7218 = fast::min(_7209.x, fast::min(_7209.y, _7209.z));\n    if (!(_7218 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _7233 = _7192 - float3(1.0);\n    float3 _7234 = fast::clamp(_7200, float3(0.0), _7233);\n    float3 _7242 = fast::min(floor(_7234), fast::max(_7192 - float3(2.0), float3(0.0)));\n    float3 _7246 = _7234 - _7242;\n    float3 _7257 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7189));\n    int _7262 = int(_7166.y + 0.5);\n    float _7267 = 0.3257350027561187744140625 * n.y;\n    float _7271 = 0.3257350027561187744140625 * n.z;\n    float _7275 = 0.3257350027561187744140625 * n.x;\n    float _7282 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7289 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7298 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7305 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7318 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _7325 = 8 + int(_7171.w);\n    float _7352;\n    float _7365;\n    float _7379;\n    for (int k = 0; k < _7325; k++)\n    {\n        float _7338 = float(k & 1);\n        float _7342 = float((k >> 1) & 1);\n        float _7346 = float((k >> 2) & 1);\n        if (_7338 > 0.5)\n        {\n            _7352 = _7246.x;\n        }\n        else\n        {\n            _7352 = 1.0 - _7246.x;\n        }\n        if (_7342 > 0.5)\n        {\n            _7365 = _7246.y;\n        }\n        else\n        {\n            _7365 = 1.0 - _7246.y;\n        }\n        if (_7346 > 0.5)\n        {\n            _7379 = _7246.z;\n        }\n        else\n        {\n            _7379 = 1.0 - _7246.z;\n        }\n        float _7389 = (_7352 * _7365) * _7379;\n        if (!(_7389 > 0.0))\n        {\n            continue;\n        }\n        float3 _7402 = fast::min(_7242 + float3(_7338, _7342, _7346), _7233);\n        int _7422 = int(((_7166.x + _7402.x) + (_7161.x * (_7402.y + (_7161.y * _7402.z)))) + 0.5);\n        float2 _7437 = float2(float(_7422 % _7262) * 10.0, 1024.0 + (float(_7422 / _7262) * 11.0));\n        float2 param_4 = _7437 + float2(9.5, 10.5);\n        float4 _7445 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _7448 = _7445.y < 0.5;\n        bool _7457;\n        if (!_7448)\n        {\n            _7457 = _7445.x > _7171.y;\n        }\n        else\n        {\n            _7457 = _7448;\n        }\n        if (_7457)\n        {\n            continue;\n        }\n        float3 _7469 = _7257 - (_7196 + (_7402 * _7189));\n        float _7472 = length(_7469);\n        float3 _7478 = _7469 / float3(fast::max(_7472, 9.9999997473787516355514526367188e-05));\n        float _7488 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_7478, n) + 1.0) * 0.5);\n        float w = _7389 * (_7488 * _7488);\n        float3 param_5 = _7478;\n        float2 param_6 = (_7437 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _7507 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _7514 = _7472 / fast::max(_7166.z, 9.9999997473787516355514526367188e-05);\n        float _7517 = _7507.x;\n        if (_7514 > _7517)\n        {\n            float _7530 = fast::max(_7507.y - (_7517 * _7517), 0.0);\n            float _7535 = _7514 - _7517;\n            float _7544 = _7530 / fast::max(_7530 + (_7535 * _7535), 9.9999999600419720025001879548654e-13);\n            w *= ((_7544 * _7544) * _7544);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _7437 + float2(0.5, 10.5);\n        float2 param_8 = _7437 + float2(1.5, 10.5);\n        float2 param_9 = _7437 + float2(2.5, 10.5);\n        float2 param_10 = _7437 + float2(3.5, 10.5);\n        float2 param_11 = _7437 + float2(4.5, 10.5);\n        float2 param_12 = _7437 + float2(5.5, 10.5);\n        float2 param_13 = _7437 + float2(6.5, 10.5);\n        float2 param_14 = _7437 + float2(7.5, 10.5);\n        float2 param_15 = _7437 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _7267)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _7271)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _7275)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _7282)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _7289)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _7298)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _7305)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _7318)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_7218 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _7669;\n    if (_548.fa_gi.z > 0.5)\n    {\n        _7669 = _7171.x;\n    }\n    else\n    {\n        _7669 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_7166.w * _7669);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _7693 = fast::normalize(_548.fa_camera_pos.xyz - fa_world_pos);\n    int _7698 = int(_548.fa_gi.x + 0.5);\n    int _7703 = int(_548.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _7703) && (k < 8); k++)\n    {\n        int param = _7698 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _7693;\n        float3 _7728 = fa_gi_grid(param, param_1, param_2, param_3, _548, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _7733 = param_3 * left;\n        acc += (_7728 * _7733);\n        left -= _7733;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_548.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _7762 = fa_gi_light(param, param_1, _548, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _7762;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _548, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_548.fa_gi_px.x > 0.5)\n    {\n        float4 _7804 = float4(fa_world_pos, 1.0);\n        float2 _7823 = float2(dot(_548.fa_ct_vpx, _7804), dot(_548.fa_ct_vpy, _7804)) / float2(fast::max(dot(_548.fa_ct_vpw, _7804), 9.9999997473787516355514526367188e-05));\n        float _7832;\n        if (_548.fa_ct_a.y > 0.5)\n        {\n            _7832 = (_7823.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7832 = 0.5 - (_7823.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_7823.x * 0.5) + 0.5, _7832) * _548.fa_ct_a.zw), int2(0), int2(_548.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_548.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _548.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _548, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_548.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _548, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4735 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4743 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4746 = int(_4735);\n    int _4749 = int(_4743);\n    float _4759 = _4743 - float(_4749);\n    int _4814 = (_4746 * 9) + _4749;\n    int _4834 = ((_4746 + 1) * 9) + _4749;\n    return mix(mix(_4810[_4814], _4810[_4814 + 1], _4759), mix(_4810[_4834], _4810[_4834 + 1], _4759), _4735 - float(_4746));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _8645 = false;\n    float _8646 = 1.0;\n    float _8647 = 1.0;\n    float _8648 = 1.0;\n    float _8649 = 0.0;\n    float _8650 = 0.0;\n    float _8651 = 0.0;\n    float _8652 = 0.0;\n    float _8654 = 1.0;\n    bool _8655 = false;\n    float3 _8656 = float3(0.0);\n    float _8657 = 1.0;\n    float _8658 = 1.0;\n    float _8659 = 1.0;\n    float _8660 = 0.0;\n    float _8661 = 0.0;\n    float3 _8662 = float3(1.0, 0.0, 0.0);\n    float3 _8663 = float3(0.0, 0.0, 1.0);\n    float _8664 = 1.0;\n    float _8665 = 1.0;\n    bool _8666 = false;\n    float _8667 = 0.0;\n    float3 _8668 = float3(1.0, 0.0, 0.0);\n    float _8669 = 0.0;\n    float _8670 = 0.0;\n    float3 _8671 = float3(1.0);\n    float _8672 = 0.0;\n    float _4894 = fast::clamp(s.specular, 0.0, 1.0);\n    float _4898 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _4903 = (_4894 != 1.0) || (_4898 != 1.5);\n    bool _4912;\n    if (!_4903)\n    {\n        _4912 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _4912 = _4903;\n    }\n    if (_4912)\n    {\n        float _4920 = (_4898 - 1.0) / (_4898 + 1.0);\n        f0 = mix(fast::min(float3(_4920 * _4920) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _4894, s.albedo, float3(metallic));\n        _8646 = mix(_4894, 1.0, metallic);\n        _8645 = true;\n    }\n    float _4947 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_4947 > 0.0)\n    {\n        float _4955 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _8649 = _4947;\n        _8650 = _4955;\n        float _4962 = _4955 * _4955;\n        _8651 = _4962;\n        _8652 = _4962 * _4962;\n        float _4974 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _8654 = _4974;\n        _8647 = 1.0 - (_4947 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _4974, 0.0, 1.0), 5.0))));\n        _8645 = true;\n    }\n    float3 _4993 = fast::max(s.sheen_color, float3(0.0));\n    float _5002 = fast::max(_4993.x, fast::max(_4993.y, _4993.z));\n    if (_5002 > 0.0)\n    {\n        float _5010 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _8655 = true;\n        _8656 = _4993;\n        _8657 = _5010;\n        _8658 = _5010 * _5010;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5010;\n        float _5027 = fa_sheen_albedo(param, param_1);\n        _8660 = _5027;\n        _8659 = 1.0 - fast::min(_5002 * _5027, 1.0);\n        _8645 = true;\n    }\n    _8648 = _8647 * _8659;\n    float _5046 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5046 != 0.0)\n    {\n        float3 _5061 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5061;\n        if (dot(_5061, _5061) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5077 = t;\n        float3 _5078 = fast::normalize(_5077);\n        t = _5078;\n        float3 _5103 = fast::normalize((_5078 * cos(s.anisotropy_rotation)) + ((cross(n, _5078) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _8662 = _5103;\n        _8663 = cross(n, _5103);\n        float _5113 = roughness * roughness;\n        float _5119 = mix(_5113, 1.0, _5046 * _5046);\n        bool _5121 = _5046 > 0.0;\n        _8664 = _5121 ? _5119 : _5113;\n        _8665 = _5121 ? _5113 : _5119;\n        _8661 = _5046;\n        _8645 = true;\n    }\n    float _5138 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5138 > 0.0)\n    {\n        float3 _5153 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5153;\n        if (dot(_5153, _5153) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5168 = t_1;\n        float3 _5169 = fast::normalize(_5168);\n        t_1 = _5169;\n        float3 _5178 = cross(n, _5169) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _8668 = fast::normalize((t_1 * s.hair_flow.x) + (_5178 * s.hair_flow.y));\n        }\n        else\n        {\n            _8668 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5178 * sin(s.anisotropy_rotation)));\n        }\n        _8666 = true;\n        _8667 = _5138;\n        _8669 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _8670 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _8671 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _8672 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5138;\n        _8645 = true;\n    }\n    return FaLayers{ short(_8645), _8646, _8647, _8648, _8649, _8650, _8651, _8652, i.world_normal, _8654, short(_8655), _8656, _8657, _8658, _8659, _8660, _8661, _8662, _8663, _8664, _8665, short(_8666), _8667, _8668, _8669, _8670, _8671, _8672 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4699 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4702 = _4699.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4702 * _4702, exp2((-9.27999973297119140625) * ndv)) * _4702) + _4699.y)) + _4699.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4130 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4137 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4144 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4150 = dot(bx.xyz, d);\n    float _4154 = dot(by.xyz, d);\n    float _4158 = dot(bz.xyz, d);\n    float _4164;\n    if (_4150 > 9.9999999747524270787835121154785e-07)\n    {\n        _4164 = (1.0 - _4130) / _4150;\n    }\n    else\n    {\n        float _4178;\n        if (_4150 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4178 = ((-1.0) - _4130) / _4150;\n        }\n        else\n        {\n            _4178 = 1000000015047466219876688855040.0;\n        }\n        _4164 = _4178;\n    }\n    float tx = _4164;\n    float _4195;\n    if (_4154 > 9.9999999747524270787835121154785e-07)\n    {\n        _4195 = (1.0 - _4137) / _4154;\n    }\n    else\n    {\n        float _4208;\n        if (_4154 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4208 = ((-1.0) - _4137) / _4154;\n        }\n        else\n        {\n            _4208 = 1000000015047466219876688855040.0;\n        }\n        _4195 = _4208;\n    }\n    float ty = _4195;\n    float _4224;\n    if (_4158 > 9.9999999747524270787835121154785e-07)\n    {\n        _4224 = (1.0 - _4144) / _4158;\n    }\n    else\n    {\n        float _4237;\n        if (_4158 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4237 = ((-1.0) - _4144) / _4158;\n        }\n        else\n        {\n            _4237 = 1000000015047466219876688855040.0;\n        }\n        _4224 = _4237;\n    }\n    float _4249 = tx;\n    float _4252 = (_4249 > 0.0) ? _4249 : 1000000015047466219876688855040.0;\n    tx = _4252;\n    float _4253 = ty;\n    float _4256 = (_4253 > 0.0) ? _4253 : 1000000015047466219876688855040.0;\n    ty = _4256;\n    float _4266 = fast::min(_4252, fast::min(_4256, (_4224 > 0.0) ? _4224 : 1000000015047466219876688855040.0));\n    if (_4266 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4282 = (fa_world_pos + (d * _4266)) - posw.xyz;\n    float3 _4287;\n    if (dot(_4282, _4282) > 1.0000000133514319600180897396058e-10)\n    {\n        _4287 = fast::normalize(_4282);\n    }\n    else\n    {\n        _4287 = d;\n    }\n    return _4287;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _3962;\n    if (lv == 0)\n    {\n        _3962 = 0.0;\n    }\n    else\n    {\n        _3962 = res + 2.0;\n    }\n    float _3972;\n    if (lv == 0)\n    {\n        _3972 = 0.0;\n    }\n    else\n    {\n        _3972 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_3962, _3972)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4018;\n    if (res > 64.5)\n    {\n        _4018 = 5.0;\n    }\n    else\n    {\n        _4018 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4033 = fast::clamp(rough, 0.0, 1.0) * (_4018 - 1.0);\n    int _4040 = int(fast::min(floor(_4033), _4018 - 2.0));\n    float _4045 = _4033 - float(_4040);\n    float3 param = d;\n    float2 _4049 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4040;\n    float2 param_4 = _4049;\n    float3 _4059 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4045 < 0.00200000009499490261077880859375)\n    {\n        return _4059;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4040 + 1;\n    float2 param_8 = _4049;\n    return mix(_4059, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4045));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _548, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4313 = (1.0 - _548.fa_rpa_tile.w) - _548.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4317 = _4313 > 0.0005000000237487256526947021484375;\n    bool _4324;\n    if (_4317)\n    {\n        _4324 = _548.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4324 = _4317;\n    }\n    if (_4324)\n    {\n        float _4330 = rough * rough;\n        float _4361 = 0.60000002384185791015625 * _4330;\n        outc = mix(mix(_548.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_548.fa_env_horizon.xyz, _548.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4330)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4361, 0.0500000007450580596923828125 + _4361, d.y))), ((_548.fa_env_sky.xyz + _548.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4330 * 0.60000002384185791015625)) * _4313;\n    }\n    float4 _4425;\n    float4 _4446;\n    float4 _4460;\n    float4 _4474;\n    float4 _4488;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _548.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4313;\n        bool _4415;\n        if (_4317)\n        {\n            _4415 = _548.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4415 = _4317;\n        }\n        bool run = _4415;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4425 = _548.fa_rpa_tile;\n            }\n            else\n            {\n                _4425 = _548.fa_rpb_tile;\n            }\n            origin = _4425.xy;\n            res = _4425.z;\n            wgt = _4425.w;\n            run = _4425.w > 0.0;\n            if (t == 1)\n            {\n                _4446 = _548.fa_rpa_pos;\n            }\n            else\n            {\n                _4446 = _548.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4460 = _548.fa_rpa_bx;\n            }\n            else\n            {\n                _4460 = _548.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4474 = _548.fa_rpa_by;\n            }\n            else\n            {\n                _4474 = _548.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4488 = _548.fa_rpa_bz;\n            }\n            else\n            {\n                _4488 = _548.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4446;\n                float4 param_2 = _4460;\n                float4 param_3 = _4474;\n                float4 param_4 = _4488;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_548);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _548, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5257 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5257, _5257) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5257), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5285;\n            if (L.aniso >= 0.0)\n            {\n                _5285 = L.b;\n            }\n            else\n            {\n                _5285 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5285, v), _5285), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5316 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5316.x) + (float3(L.f90) * _5316.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5386 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5386.x) + _5386.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _548, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _548, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _5437 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _5441 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _5452 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _5452;\n    float3 param_3 = i.view_dir;\n    float param_4 = _5437;\n    float param_5 = _5441;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_5437));\n    FaLayers _5469 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5469;\n    float3 param_8 = _5452;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _5441;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _548, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 ambient(thread const SurfaceInput& i, thread const Surface& s, thread const float3& ambientColor, constant fa_mesh_fs_params& _548, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1, _548, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_548.fa_cl_info.x) + int(_548.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _548, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _548)\n{\n    return li * ((_548.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _548) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _5746;\n    if (fa_lm.z > 0.5)\n    {\n        _5746 = 0.0;\n    }\n    else\n    {\n        _5746 = 1.0 - fast::clamp(_548.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _5757 = _5746 < 1.0;\n    bool _5763;\n    if (_5757)\n    {\n        int param = li;\n        _5763 = fa_light_baked(param, _548, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _5763 = _5757;\n    }\n    return _5763 ? _5746 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _548) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _726 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _739 = (c - (ru * hx)) - p;\n        float3 _745 = ru * (2.0 * hx);\n        float _751 = fast::max(dot(_745, _745), 9.9999999392252902907785028219223e-09);\n        float _755 = dot(_739, _745);\n        float t = fast::clamp((-_755) / _751, 0.0, 1.0);\n        if (_726)\n        {\n            float _770 = dot(r, _745);\n            float _776 = _751 - (_770 * _770);\n            if (abs(_776) > (9.9999997473787516355514526367188e-06 * _751))\n            {\n                t = fast::clamp(((dot(r, _739) * _770) - _755) / _776, 0.0, 1.0);\n            }\n        }\n        return (p + _739) + (_745 * t);\n    }\n    float3 q = p;\n    float _808 = dot(r, axis);\n    bool _816;\n    if (_726)\n    {\n        _816 = abs(_808) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _816 = _726;\n    }\n    if (_816)\n    {\n        float _826 = dot(c - p, axis) / _808;\n        if (_826 > 0.0)\n        {\n            q = p + (r * _826);\n        }\n    }\n    float3 _839 = q - c;\n    float2 xy = float2(dot(_839, ru), dot(_839, uu));\n    if (shape > 0.5)\n    {\n        float _854 = length(xy);\n        if (_854 > hx)\n        {\n            xy *= (hx / _854);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _646 = dot(d, right);\n    float _650 = dot(d, up);\n    float _661;\n    if (((_646 * _646) + (_650 * _650)) > 1.0000000133514319600180897396058e-10)\n    {\n        _661 = precise::atan2(_650, _646) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _661 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_661 - floor(_661)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _497 = abs(d);\n    float _499 = _497.x;\n    float _501 = _497.y;\n    bool _502 = _499 >= _501;\n    bool _510;\n    if (_502)\n    {\n        _510 = _499 >= _497.z;\n    }\n    else\n    {\n        _510 = _502;\n    }\n    int _511;\n    if (_510)\n    {\n        _511 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _525;\n        if (_501 >= _497.z)\n        {\n            _525 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _525 = (d.z > 0.0) ? 4 : 5;\n        }\n        _511 = _525;\n    }\n    return _511;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _892 = fa_light_base(param, _548);\n    bool _896 = _548.fa_ambient.w > 4.5;\n    int param_1 = _892;\n    float4 _900 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _892 + 1;\n    float4 _905 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _908 = _905.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _920 = _896 && (_908 > 2.5);\n    fa_light_is_area = _920;\n    bool _922 = _908 < 0.5;\n    float3 l;\n    if (_922)\n    {\n        l = fast::normalize(_900.xyz);\n        if (_896)\n        {\n            int param_3 = _892 + 6;\n            float4 _936 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_936.z > 0.5)\n            {\n                int param_4 = _892 + 4;\n                float4 _946 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _892 + 5;\n                float4 _951 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _936.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _946.xyz) * _946.w, (-dot(world_pos, _951.xyz)) * _951.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _981 = _900.xyz;\n        float3 _983 = _981 - world_pos;\n        float3 to_light = _983;\n        float _986 = length(_983);\n        float reach = _986;\n        bool front = true;\n        if (_920)\n        {\n            int param_8 = _892 + 7;\n            reach = fast::max(_986 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _892 + 4;\n            float4 _1010 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _892 + 5;\n            float4 _1015 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _892 + 6;\n            float4 _1020 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1021 = _1020.w;\n            int param_12 = _892 + 2;\n            float3 _1028 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1030 = _1021 > 1.5;\n            bool _1038;\n            if (!_1030)\n            {\n                _1038 = dot(_1028, to_light) < 0.0;\n            }\n            else\n            {\n                _1038 = _1030;\n            }\n            front = _1038;\n            float3 r = float3(0.0);\n            float3 _1047 = _548.fa_camera_pos.xyz - world_pos;\n            bool _1051 = dot(n, n) > 0.5;\n            bool _1059;\n            if (_1051)\n            {\n                _1059 = dot(_1047, _1047) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1059 = _1051;\n            }\n            if (_1059)\n            {\n                r = reflect(-fast::normalize(_1047), fast::normalize(n));\n            }\n            float3 param_13 = _981;\n            float3 param_14 = _1028;\n            float3 param_15 = _1010.xyz;\n            float3 param_16 = _1015.xyz;\n            float param_17 = _1010.w;\n            float param_18 = _1015.w;\n            float param_19 = _1021;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1095 = length(to_light);\n        dist = _1095;\n        l = to_light / float3(fast::max(_1095, 9.9999997473787516355514526367188e-05));\n        float _1109 = reach / fast::max(_900.w, 0.001000000047497451305389404296875);\n        float _1115 = fast::clamp(1.0 - (_1109 * _1109), 0.0, 1.0);\n        float _1117;\n        if (front)\n        {\n            _1117 = _1115 * _1115;\n        }\n        else\n        {\n            _1117 = 0.0;\n        }\n        atten = _1117;\n        bool _1128 = _908 < 2.5;\n        if ((_908 > 1.5) && _1128)\n        {\n            int param_22 = _892 + 2;\n            float4 _1136 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1146 = _1136.w;\n            int param_23 = _892 + 3;\n            float4 _1151 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1152 = _1151.x;\n            float cos_inner = _1152;\n            if (_1152 > 1.5)\n            {\n                cos_inner = mix(_1146, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1146, cos_inner, dot(-l, fast::normalize(_1136.xyz)));\n        }\n        if (_896 && (_908 < 1.5))\n        {\n            int param_24 = _892 + 6;\n            float4 _1176 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1176.z > 0.5)\n            {\n                float3 _1184 = -to_light;\n                int param_25 = _892 + 4;\n                int param_26 = _892 + 5;\n                float3 _1198 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1202 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1211 = float3(dot(_1184, _1198), dot(_1184, _1202), dot(_1184, cross(_1198, _1202)));\n                float3 param_27 = _1211;\n                int _1215 = fa_cube_face(param_27);\n                int param_28 = _1215;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1242 = float2(dot(_1211, cross(param_29, param_30)), dot(_1211, param_30)) / float2(fast::max(dot(_1211, param_29), 9.9999997473787516355514526367188e-05));\n                int _1246 = _1215 / 3;\n                float2 param_31 = _1176.xy + (float2(float(_1215 - (_1246 * 3)), float(_1246)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1242.x), 0.5 - (0.5 * _1242.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _892 + 7;\n            float4 _1276 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1276.z > 0.5)\n            {\n                int param_34 = _892 + 2;\n                int param_35 = _892 + 4;\n                int param_36 = _892 + 5;\n                float2 param_37 = _1276.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_896 && _1128)\n            {\n                int param_42 = _892 + 6;\n                float4 _1323 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _892 + 7;\n                float4 _1328 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1331 = _1323.z > 0.5;\n                bool _1338;\n                if (!_1331)\n                {\n                    _1338 = _1328.z > 0.5;\n                }\n                else\n                {\n                    _1338 = _1331;\n                }\n                if (_1338)\n                {\n                    int param_44 = _892 + 2;\n                    float4 _1345 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1349 = fast::normalize(_1345.xyz);\n                    int param_45 = _892 + 4;\n                    float4 _1354 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _892 + 5;\n                    float4 _1359 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1331)\n                    {\n                        float3 _1367 = -to_light;\n                        float _1374 = _1345.w;\n                        float _1390 = 0.5 / fast::max(dot(_1367, _1349) * (sqrt(fast::max(1.0 - (_1374 * _1374), 0.0)) / fast::max(_1374, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1323.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1367, _1354.xyz) * _1390), 0.5 - (dot(_1367, _1359.xyz) * _1390));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1328.z > 0.5)\n                    {\n                        float2 param_49 = _1328.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1349;\n                        float3 param_52 = _1354.xyz;\n                        float3 param_53 = _1359.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _8633 = _905.xyz * atten;\n    if (_896)\n    {\n        _8633 *= fa_light_tint;\n    }\n    int _1458;\n    if (_922)\n    {\n        _1458 = 0;\n    }\n    else\n    {\n        _1458 = ((_908 > 1.5) && (_908 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _8633, atten, 1.0, dist, _1458 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3432 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3435 = _3432.w > 0.5;\n    bool _3445;\n    if (_3435)\n    {\n        _3445 = abs(d - _3432.x) <= tol;\n    }\n    else\n    {\n        _3445 = _3435;\n    }\n    if (_3445)\n    {\n        best = fast::min(best, mod(floor(_3432.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2247 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2251;\n    if (conv.x < 0.5)\n    {\n        _2251 = _2247;\n    }\n    else\n    {\n        _2251 = (conv.y * conv.z) / (conv.z - (_2247 * (conv.z - conv.y)));\n    }\n    return _2251;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2200, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2297 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2303 = float2(cos(_2297), sin(_2297));\n    float2 dir = _2303;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2312;\n        if (k < 0.0)\n        {\n            _2312 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2312 = k;\n        }\n        float _2331 = fast::clamp((_2312 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2350 = sqrt((float(i) + 0.5) * 0.0625) * _2331;\n            float2 param_3 = uv + (dir * (_2200.fa_shadow_bias.zw * _2350));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2364 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2364 < (zr - (_2350 * plane)))\n            {\n                sum += _2364;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2392 = sum / cnt;\n        float _2402;\n        if (k < 0.0)\n        {\n            _2402 = (-k) / fast::max(_2392, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2402 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2392, 0.0) * unit) * _2402) / texel_m, 1.5, 16.0);\n        dir = _2303;\n    }\n    float lit = 0.0;\n    int _2428 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2428; i_1++)\n    {\n        float _2447 = sqrt((float(i_1) + 0.5) / float(_2428)) * radius;\n        float2 param_7 = uv + (dir * (_2200.fa_shadow_bias.zw * _2447));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2447 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2428);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2200, texture2d<float> fa_shadow_tex)\n{\n    bool _2652 = _548.fa_pbr.z < 0.5;\n    bool _2659;\n    if (!_2652)\n    {\n        _2659 = _2200.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2659 = _2652;\n    }\n    if (_2659)\n    {\n        return 1.0;\n    }\n    int param = (int(_2200.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2672 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2673 = _2672.x;\n    if (_2673 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2682 = int(_2673 + 0.5);\n    int param_1 = _2682;\n    float4 _2686 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2682 + 1;\n    float4 _2691 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2694 = _2686.y;\n    if (_2694 > 0.0)\n    {\n        float _2711 = 1.0 - smoothstep(0.75 * _2694, _2694, length(world - _2200.fa_shadow_eye.xyz));\n        fade = _2711;\n        if (_2711 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2686.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2735 = (_2682 + 2) + (face * 6);\n    int param_4 = _2735;\n    int param_5 = _2735 + 1;\n    int param_6 = _2735 + 3;\n    float4 _2749 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2735 + 4;\n    float4 _2754 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2735 + 5;\n    float4 _2759 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2771 = _2759.x * fast::max(dot(_2749, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2776 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2799 = fast::clamp(dot(n, _2749.xyz), -1.0, 1.0);\n    float _2818 = fast::min(sqrt(1.0 - (_2799 * _2799)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2749, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2821 = _2691.y;\n    float _2823;\n    if (_2821 > 0.0)\n    {\n        _2823 = _2821;\n    }\n    else\n    {\n        _2823 = 1.5 * _2771;\n    }\n    float4 _2843 = float4(world + (n * (_2823 * sqrt(1.0 - (_2776 * _2776)))), 1.0);\n    float _2847 = dot(_2749, _2843);\n    float _2850 = _2759.y;\n    if (_2847 < _2850)\n    {\n        return 1.0;\n    }\n    float2 _2865 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2843), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2843)) / float2(_2847);\n    float _2867 = _2865.x;\n    bool _2870 = _2867 < _2754.x;\n    bool _2879;\n    if (!_2870)\n    {\n        _2879 = _2867 > _2754.z;\n    }\n    else\n    {\n        _2879 = _2870;\n    }\n    bool _2888;\n    if (!_2879)\n    {\n        _2888 = _2865.y < _2754.y;\n    }\n    else\n    {\n        _2888 = _2879;\n    }\n    bool _2897;\n    if (!_2888)\n    {\n        _2897 = _2865.y > _2754.w;\n    }\n    else\n    {\n        _2897 = _2888;\n    }\n    if (_2897)\n    {\n        return 1.0;\n    }\n    float _2903 = _2691.x;\n    float _2905;\n    if (_2903 > 0.0)\n    {\n        _2905 = _2903;\n    }\n    else\n    {\n        _2905 = 1.5 * _2771;\n    }\n    float2 param_9 = _2865;\n    float4 param_10 = _2754;\n    float param_11 = _2847 - (_2905 * (1.0 + (0.5 * _2818)));\n    float param_12 = _2771;\n    float param_13 = 1.0;\n    float param_14 = _2759.z * 0.25;\n    float param_15 = (_2771 * fast::min(_2818, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2850, _2759.z);\n    int param_17 = int(_2686.z + 0.5);\n    float param_18 = _2686.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2200, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2200, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3465 = _548.fa_ct_b.w > 0.5;\n    bool _3471;\n    if (_3465)\n    {\n        _3471 = _548.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3471 = _3465;\n    }\n    bool _3477;\n    if (_3471)\n    {\n        _3477 = _2200.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3477 = _3471;\n    }\n    if (_3477)\n    {\n        int param = (int(_2200.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3489 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3490 = _3489.z;\n        if (_3490 > 0.5)\n        {\n            traced = true;\n            float _3503 = dot(_548.fa_ct_fwd.xyz, world) + _548.fa_ct_fwd.w;\n            float _3509 = ((0.00200000009499490261077880859375 * _3503) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3515 = float4(world, 1.0);\n            float _3520 = dot(_548.fa_ct_vpw, _3515);\n            if (_3520 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3537 = float2(dot(_548.fa_ct_vpx, _3515), dot(_548.fa_ct_vpy, _3515)) / float2(_3520);\n                float _3542 = (_3537.x * 0.5) + 0.5;\n                float _3546;\n                if (_548.fa_ct_a.y > 0.5)\n                {\n                    _3546 = (_3537.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3546 = 0.5 - (_3537.y * 0.5);\n                }\n                bool _3562 = _3542 >= 0.0;\n                bool _3568;\n                if (_3562)\n                {\n                    _3568 = _3542 < 1.0;\n                }\n                else\n                {\n                    _3568 = _3562;\n                }\n                bool _3574;\n                if (_3568)\n                {\n                    _3574 = _3546 >= 0.0;\n                }\n                else\n                {\n                    _3574 = _3568;\n                }\n                bool _3580;\n                if (_3574)\n                {\n                    _3580 = _3546 < 1.0;\n                }\n                else\n                {\n                    _3580 = _3574;\n                }\n                if (_3580)\n                {\n                    int2 _3587 = int2(_548.fa_ct_a.zw);\n                    int2 _3598 = clamp(int2(float2(_3542, _3546) * _548.fa_ct_a.zw), int2(0), _3587 - int2(1));\n                    float _3602;\n                    if (_3490 < 1.5)\n                    {\n                        _3602 = 1.0;\n                    }\n                    else\n                    {\n                        _3602 = (_3490 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3617 = fa_screen_tex.read(uint2(_3598), 0);\n                    bool _3620 = _3617.w > 0.5;\n                    bool _3630;\n                    if (_3620)\n                    {\n                        _3630 = abs(_3503 - _3617.x) <= _3509;\n                    }\n                    else\n                    {\n                        _3630 = _3620;\n                    }\n                    if (_3630)\n                    {\n                        best = mod(floor(_3617.z / _3602), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3598 + int2(-1);\n                        int2 param_2 = _3587;\n                        float param_3 = _3503;\n                        float param_4 = _3509;\n                        float param_5 = _3602;\n                        float param_6 = best;\n                        float _3656 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3656;\n                        int2 param_7 = _3598 + int2(0, -1);\n                        int2 param_8 = _3587;\n                        float param_9 = _3503;\n                        float param_10 = _3509;\n                        float param_11 = _3602;\n                        float param_12 = _3656;\n                        float _3671 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3671;\n                        int2 param_13 = _3598 + int2(1, -1);\n                        int2 param_14 = _3587;\n                        float param_15 = _3503;\n                        float param_16 = _3509;\n                        float param_17 = _3602;\n                        float param_18 = _3671;\n                        float _3686 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3686;\n                        int2 param_19 = _3598 + int2(-1, 0);\n                        int2 param_20 = _3587;\n                        float param_21 = _3503;\n                        float param_22 = _3509;\n                        float param_23 = _3602;\n                        float param_24 = _3686;\n                        float _3701 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3701;\n                        int2 param_25 = _3598 + int2(1, 0);\n                        int2 param_26 = _3587;\n                        float param_27 = _3503;\n                        float param_28 = _3509;\n                        float param_29 = _3602;\n                        float param_30 = _3701;\n                        float _3716 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3716;\n                        int2 param_31 = _3598 + int2(-1, 1);\n                        int2 param_32 = _3587;\n                        float param_33 = _3503;\n                        float param_34 = _3509;\n                        float param_35 = _3602;\n                        float param_36 = _3716;\n                        float _3731 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3731;\n                        int2 param_37 = _3598 + int2(0, 1);\n                        int2 param_38 = _3587;\n                        float param_39 = _3503;\n                        float param_40 = _3509;\n                        float param_41 = _3602;\n                        float param_42 = _3731;\n                        float _3746 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3746;\n                        int2 param_43 = _3598 + int2(1);\n                        int2 param_44 = _3587;\n                        float param_45 = _3503;\n                        float param_46 = _3509;\n                        float param_47 = _3602;\n                        float param_48 = _3746;\n                        float _3761 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3761;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3764 = !traced;\n    bool _3771;\n    if (!_3764)\n    {\n        _3771 = _548.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3771 = _3764;\n    }\n    if (_3771)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _548, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2200, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2200)\n{\n    float _2190;\n    if (i == 0)\n    {\n        _2190 = _2200.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2206;\n        if (i == 1)\n        {\n            _2206 = _2200.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2214;\n            if (i == 2)\n            {\n                _2214 = _2200.fa_shadow_split.z;\n            }\n            else\n            {\n                _2214 = _2200.fa_shadow_split.w;\n            }\n            _2206 = _2214;\n        }\n        _2190 = _2206;\n    }\n    return _2190;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2200, texture2d<float> fa_shadow_tex)\n{\n    float _2493 = fast::max(_2200.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2498 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2504 = sqrt(1.0 - (_2498 * _2498));\n    float _2512 = fast::min(_2504 / fast::max(_2498, 0.20000000298023223876953125), 4.0);\n    float _2517;\n    if (_2200.fa_shadow_bias.y > 0.0)\n    {\n        _2517 = _2200.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2517 = 1.5 * _2200.fa_shadow_info[ci].x;\n    }\n    float4 _2542 = _2200.fa_shadow_mat[ci] * float4(world + (n * (_2517 * _2504)), 1.0);\n    float _2549 = _2542.x;\n    bool _2552 = _2549 < _2200.fa_shadow_rect[ci].x;\n    bool _2561;\n    if (!_2552)\n    {\n        _2561 = _2549 > _2200.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2561 = _2552;\n    }\n    bool _2570;\n    if (!_2561)\n    {\n        _2570 = _2542.y < _2200.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2570 = _2561;\n    }\n    bool _2579;\n    if (!_2570)\n    {\n        _2579 = _2542.y > _2200.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2579 = _2570;\n    }\n    bool _2586;\n    if (!_2579)\n    {\n        _2586 = _2542.z > 1.0;\n    }\n    else\n    {\n        _2586 = _2579;\n    }\n    if (_2586)\n    {\n        return -1.0;\n    }\n    float _2594;\n    if (_2200.fa_shadow_bias.x > 0.0)\n    {\n        _2594 = _2200.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2594 = 1.5 * _2200.fa_shadow_info[ci].x;\n    }\n    float2 param = _2542.xy;\n    float4 param_1 = _2200.fa_shadow_rect[ci];\n    float param_2 = _2542.z - ((_2594 * (1.0 + (0.5 * _2512))) / _2493);\n    float param_3 = _2200.fa_shadow_info[ci].x;\n    float param_4 = _2493;\n    float param_5 = _2493 * 0.25;\n    float param_6 = ((_2200.fa_shadow_info[ci].x * fast::min(_2512, 3.0)) * 0.5) / _2493;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2200.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2200.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2200, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _548, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2200, texture2d<float> fa_shadow_tex)\n{\n    if (_548.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2972 = int(_2200.fa_shadow_cfg.x + 0.5);\n    if (_2972 < 1)\n    {\n        return 1.0;\n    }\n    float _2987 = dot(world - _2200.fa_shadow_eye.xyz, _2200.fa_shadow_fwd.xyz);\n    int param = _2972 - 1;\n    if (_2987 > fa_shadow_split_at(param, _2200))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2999 = _2972 > 1;\n    bool _3006;\n    if (_2999)\n    {\n        _3006 = _2987 > _2200.fa_shadow_split.x;\n    }\n    else\n    {\n        _3006 = _2999;\n    }\n    if (_3006)\n    {\n        ci = 1;\n    }\n    bool _3010 = _2972 > 2;\n    bool _3017;\n    if (_3010)\n    {\n        _3017 = _2987 > _2200.fa_shadow_split.y;\n    }\n    else\n    {\n        _3017 = _3010;\n    }\n    if (_3017)\n    {\n        ci = 2;\n    }\n    bool _3021 = _2972 > 3;\n    bool _3028;\n    if (_3021)\n    {\n        _3028 = _2987 > _2200.fa_shadow_split.z;\n    }\n    else\n    {\n        _3028 = _3021;\n    }\n    if (_3028)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3039 = min(_2972, 4);\n    float _3080;\n    for (int c = ci; c < _3039; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3059 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2200, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3059;\n            break;\n        }\n        if (_3059 < 0.0)\n        {\n            continue;\n        }\n        s = _3059;\n        ci = c;\n        if (_2200.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3080 = fa_shadow_split_at(param_5, _2200);\n            }\n            else\n            {\n                _3080 = _2200.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3099 = _2200.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2200) - _3080, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_2987 - (fa_shadow_split_at(param_7, _2200) - _3099)) / _3099, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3131;\n        if ((ci + 1) < _2972)\n        {\n            _3131 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3131 = 1.0;\n        }\n        s = mix(s, _3131, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _548, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2200, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3239 = _548.fa_ct_b.y > 0.5;\n    bool _3245;\n    if (_3239)\n    {\n        _3245 = _548.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3245 = _3239;\n    }\n    if (_3245)\n    {\n        float _3259 = dot(_548.fa_ct_fwd.xyz, fa_world_pos) + _548.fa_ct_fwd.w;\n        float4 _3267 = float4(fa_world_pos, 1.0);\n        float _3273 = dot(_548.fa_ct_vpw, _3267);\n        if (_3273 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3292 = float2(dot(_548.fa_ct_vpx, _3267), dot(_548.fa_ct_vpy, _3267)) / float2(_3273);\n            float _3297 = (_3292.x * 0.5) + 0.5;\n            float _3301;\n            if (_548.fa_ct_a.y > 0.5)\n            {\n                _3301 = (_3292.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3301 = 0.5 - (_3292.y * 0.5);\n            }\n            bool _3317 = _3297 >= 0.0;\n            bool _3323;\n            if (_3317)\n            {\n                _3323 = _3297 < 1.0;\n            }\n            else\n            {\n                _3323 = _3317;\n            }\n            bool _3329;\n            if (_3323)\n            {\n                _3329 = _3301 >= 0.0;\n            }\n            else\n            {\n                _3329 = _3323;\n            }\n            bool _3335;\n            if (_3329)\n            {\n                _3335 = _3301 < 1.0;\n            }\n            else\n            {\n                _3335 = _3329;\n            }\n            if (_3335)\n            {\n                float4 _3360 = fa_screen_tex.read(uint2(clamp(int2(float2(_3297, _3301) * _548.fa_ct_a.zw), int2(0), int2(_548.fa_ct_a.zw) - int2(1))), 0);\n                bool _3363 = _3360.w > 0.5;\n                bool _3379;\n                if (_3363)\n                {\n                    _3379 = abs(_3259 - _3360.x) <= (((0.00200000009499490261077880859375 * _3259) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3379 = _3363;\n                }\n                if (_3379)\n                {\n                    rt_hit = true;\n                    rt_vis = _3360.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3386 = !rt_hit;\n    bool _3393;\n    if (!_3386)\n    {\n        _3393 = _548.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3393 = _3386;\n    }\n    if (_3393)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _548, fa_shadow_smp, gl_FragCoord, _2200, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3409;\n        if (_548.fa_ct_b.z > 0.5)\n        {\n            _3409 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3409 = rt_vis;\n        }\n        return _3409;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2200, texture2d<float> fa_screen_tex)\n{\n    bool _5490 = _548.fa_ct_a.x < 0.5;\n    bool _5497;\n    if (!_5490)\n    {\n        _5497 = _2200.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5497 = _5490;\n    }\n    if (_5497)\n    {\n        return 1.0;\n    }\n    int param = (int(_2200.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5510 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5511 = _5510.y;\n    float len = _5511;\n    if (_5511 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5523 = length(world - _548.fa_camera_pos.xyz);\n    float _5532 = 1.0 - smoothstep(0.5 * _548.fa_ct_b.x, _548.fa_ct_b.x, _5523);\n    if (_5532 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5538 = len;\n    float _5541 = fast::min(_5538, 0.89999997615814208984375 * dist);\n    len = _5541;\n    float _5546 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5523);\n    float _5551 = _5546 + (0.5 * _5541);\n    float3 _5557 = world + (gn * _5546);\n    float _5559 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _5620;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5574 = (float(k) + _5559) * 0.083333335816860198974609375;\n        float3 _5582 = _5557 + (l * (_5574 * len));\n        float4 _5588 = float4(_5582, 1.0);\n        float _5593 = dot(_548.fa_ct_vpw, _5588);\n        if (_5593 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5611 = float2(dot(_548.fa_ct_vpx, _5588), dot(_548.fa_ct_vpy, _5588)) / float2(_5593);\n        float _5615 = _5611.x * 0.5;\n        float _5616 = _5615 + 0.5;\n        if (_548.fa_ct_a.y > 0.5)\n        {\n            _5620 = (_5611.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5620 = 0.5 - (_5611.y * 0.5);\n        }\n        bool _5636 = _5616 < 0.0;\n        bool _5643;\n        if (!_5636)\n        {\n            _5643 = _5616 >= 1.0;\n        }\n        else\n        {\n            _5643 = _5636;\n        }\n        bool _5650;\n        if (!_5643)\n        {\n            _5650 = _5620 < 0.0;\n        }\n        else\n        {\n            _5650 = _5643;\n        }\n        bool _5657;\n        if (!_5650)\n        {\n            _5657 = _5620 >= 1.0;\n        }\n        else\n        {\n            _5657 = _5650;\n        }\n        if (_5657)\n        {\n            break;\n        }\n        float4 _5681 = fa_screen_tex.read(uint2(clamp(int2(float2(_5616, _5620) * _548.fa_ct_a.zw), int2(0), int2(_548.fa_ct_a.zw) - int2(1))), 0);\n        if (_5681.w < 0.5)\n        {\n            continue;\n        }\n        float _5699 = (dot(_548.fa_ct_fwd.xyz, _5582) + _548.fa_ct_fwd.w) - _5681.x;\n        if ((_5699 > _5546) && (_5699 < _5551))\n        {\n            occ = fast::max(occ, (1.0 - (_5574 * _5574)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5616, 0.5 - _5615), fast::min(_5620, 1.0 - _5620))));\n        }\n    }\n    return 1.0 - (occ * _5532);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _548, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2200, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _5831 = fa_baked_keep(param, _548, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_5831 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _548, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _5857 = fa_light_sample_n(param_2, param_3, param_4, _548, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _8801 = _5857.color;\n    float _8802 = _5857.attenuation;\n    float _8803 = _5857.shadow;\n    bool _5860 = _5857.type == 0;\n    if (_5860 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _5857.direction;\n        float _5871 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _548, fa_shadow_smp, gl_FragCoord, _2200, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _8803 = _5871;\n        _8801 *= _5871;\n    }\n    else\n    {\n        bool _5882 = _5857.type != 0;\n        bool _5888;\n        if (_5882)\n        {\n            _5888 = _8802 > 0.0;\n        }\n        else\n        {\n            _5888 = _5882;\n        }\n        if (_5888)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _548);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _5857.direction;\n            float _5907 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _548, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2200, fa_shadow_tex, fa_screen_tex);\n            _8803 = _5907;\n            _8801 *= _5907;\n        }\n    }\n    bool _5917 = _548.fa_ct_a.x > 0.5;\n    bool _5923;\n    if (_5917)\n    {\n        _5923 = _8802 > 0.0;\n    }\n    else\n    {\n        _5923 = _5917;\n    }\n    if (_5923)\n    {\n        float _5930;\n        if (_5860)\n        {\n            _5930 = 1000000000.0;\n        }\n        else\n        {\n            _5930 = _5857._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _5857.direction;\n        float param_18 = _5930;\n        float _5948 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _548, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2200, fa_screen_tex);\n        _8803 *= _5948;\n        _8801 *= _5948;\n    }\n    float _5961 = _8802;\n    float _5962 = _5961 * _5831;\n    _8802 = _5962;\n    float3 _5966 = _8801;\n    float3 _5967 = _5966 * _5831;\n    _8801 = _5967;\n    return LightSample{ _5857.direction, _5967, _5962, _8803, _5857._distance, _5857.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l)\n{\n    return float3(0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2200)\n{\n    if (_2200.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3159 = int(_2200.fa_shadow_cfg.x + 0.5);\n    float _3169 = dot(world - _2200.fa_shadow_eye.xyz, _2200.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3174 = _3159 > 0;\n    bool _3183;\n    if (_3174)\n    {\n        int param = _3159 - 1;\n        _3183 = _3169 <= fa_shadow_split_at(param, _2200);\n    }\n    else\n    {\n        _3183 = _3174;\n    }\n    if (_3183)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3189 = _3159 > 1;\n        bool _3196;\n        if (_3189)\n        {\n            _3196 = _3169 > _2200.fa_shadow_split.x;\n        }\n        else\n        {\n            _3196 = _3189;\n        }\n        if (_3196)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3202 = _3159 > 2;\n        bool _3209;\n        if (_3202)\n        {\n            _3209 = _3169 > _2200.fa_shadow_split.y;\n        }\n        else\n        {\n            _3209 = _3202;\n        }\n        if (_3209)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3215 = _3159 > 3;\n        bool _3222;\n        if (_3215)\n        {\n            _3222 = _3169 > _2200.fa_shadow_split.z;\n        }\n        else\n        {\n            _3222 = _3215;\n        }\n        if (_3222)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _6049 = int2(frag) & int2(3);\n    int _6052 = _6049.x;\n    int _6055 = _6049.y;\n    int _6056 = _6055 & 1;\n    int _6069 = _6055 >> 1;\n    return (float((4 * ((2 * ((_6052 & 1) ^ _6056)) + _6056)) + ((2 * ((_6052 >> 1) ^ _6069)) + _6069)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _548, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _6092 = _548.fa_retro.z > 0.5;\n    if (_6092)\n    {\n        float3 param = c;\n        float3 _6097 = fa_linear_to_srgb(param);\n        c = _6097;\n    }\n    float _6102 = exp2(_548.fa_retro.x) - 1.0;\n    float _6107;\n    if (_548.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _6107 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6107 = 0.5;\n    }\n    c = floor((c * _6102) + float3(_6107)) / float3(_6102);\n    if (_6092)\n    {\n        float3 param_2 = c;\n        float3 _6133 = fa_srgb_to_linear(param_2);\n        c = _6133;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _548 [[buffer(1)]], constant fa_shadows& _2200 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _8362 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _8362 = -_8362;\n    }\n    float2 param = in.fa_uv;\n    float2 _7938 = fa_retro_uv(param, _548, gl_FragCoord);\n    float3 _7948 = fast::normalize(_548.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _548, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _8362, in.fa_world_tangent, _7938, in.fa_vertex_color, _7948, short(gl_FrontFacing) };\n    Surface _7956 = fa_standard_surface(param_2, _548, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _8401 = _7956.albedo;\n    float _8402 = _7956.alpha;\n    float3 _8403 = _7956.normal;\n    float _8404 = _7956.metallic;\n    float _8405 = _7956.roughness;\n    float _8406 = _7956.occlusion;\n    float3 _8407 = _7956.emission;\n    float _8408 = _7956.clearcoat;\n    float _8409 = _7956.clearcoat_roughness;\n    float3 _8410 = _7956.sheen_color;\n    float _8411 = _7956.sheen_roughness;\n    float _8412 = _7956.anisotropy;\n    float _8413 = _7956.anisotropy_rotation;\n    float _8414 = _7956.specular;\n    float _8415 = _7956.ior;\n    float3 _8416 = _7956.specular_color;\n    float _8417 = _7956.transmission;\n    float _8418 = _7956.thickness;\n    float3 _8419 = _7956.attenuation_color;\n    float _8420 = _7956.attenuation_distance;\n    float _8421 = _7956.hair;\n    float _8422 = _7956.hair_shift;\n    float _8423 = _7956.hair_secondary_shift;\n    float3 _8424 = _7956.hair_secondary_color;\n    float _8425 = _7956.hair_wrap;\n    float2 _8426 = _7956.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _8362, in.fa_world_tangent, _7938, in.fa_vertex_color, _7948, short(gl_FrontFacing) };\n    Surface param_4 = _7956;\n    surface(param_3, param_4);\n    _8401 = param_4.albedo;\n    _8402 = param_4.alpha;\n    _8403 = param_4.normal;\n    _8404 = param_4.metallic;\n    _8405 = param_4.roughness;\n    _8406 = param_4.occlusion;\n    _8407 = param_4.emission;\n    _8408 = param_4.clearcoat;\n    _8409 = param_4.clearcoat_roughness;\n    _8410 = param_4.sheen_color;\n    _8411 = param_4.sheen_roughness;\n    _8412 = param_4.anisotropy;\n    _8413 = param_4.anisotropy_rotation;\n    _8414 = param_4.specular;\n    _8415 = param_4.ior;\n    _8416 = param_4.specular_color;\n    _8417 = param_4.transmission;\n    _8418 = param_4.thickness;\n    _8419 = param_4.attenuation_color;\n    _8420 = param_4.attenuation_distance;\n    _8421 = param_4.hair;\n    _8422 = param_4.hair_shift;\n    _8423 = param_4.hair_secondary_shift;\n    _8424 = param_4.hair_secondary_color;\n    _8425 = param_4.hair_wrap;\n    _8426 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _8362;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _548, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _8401 = param_7;\n    _8403 = param_8;\n    if (_548.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _8401, _8402, _8403, _8404, _8405, _8406, _8407, _8408, _8409, _8410, _8411, _8412, _8413, _8414, _8415, _8416, _8417, _8418, _8419, _8420, _8421, _8422, _8423, _8424, _8425, _8426 };\n        float3 param_10 = _8362;\n        fa_apply_weather(param_9, param_10, fa_footprint, _548, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _8401 = param_9.albedo;\n        _8402 = param_9.alpha;\n        _8403 = param_9.normal;\n        _8404 = param_9.metallic;\n        _8405 = param_9.roughness;\n        _8406 = param_9.occlusion;\n        _8407 = param_9.emission;\n        _8408 = param_9.clearcoat;\n        _8409 = param_9.clearcoat_roughness;\n        _8410 = param_9.sheen_color;\n        _8411 = param_9.sheen_roughness;\n        _8412 = param_9.anisotropy;\n        _8413 = param_9.anisotropy_rotation;\n        _8414 = param_9.specular;\n        _8415 = param_9.ior;\n        _8416 = param_9.specular_color;\n        _8417 = param_9.transmission;\n        _8418 = param_9.thickness;\n        _8419 = param_9.attenuation_color;\n        _8420 = param_9.attenuation_distance;\n        _8421 = param_9.hair;\n        _8422 = param_9.hair_shift;\n        _8423 = param_9.hair_secondary_shift;\n        _8424 = param_9.hair_secondary_color;\n        _8425 = param_9.hair_wrap;\n        _8426 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_548.fa_emissive.w > 0.5)\n    {\n        result = _8401;\n    }\n    else\n    {\n        float3 _8007 = _8403;\n        float3 _8008 = fast::normalize(_8007);\n        _8403 = _8008;\n        float3 param_11 = _8008;\n        SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _8362, in.fa_world_tangent, _7938, in.fa_vertex_color, _7948, short(gl_FrontFacing) };\n        Surface param_13 = Surface{ _8401, _8402, _8403, _8404, _8405, _8406, _8407, _8408, _8409, _8410, _8411, _8412, _8413, _8414, _8415, _8416, _8417, _8418, _8419, _8420, _8421, _8422, _8423, _8424, _8425, _8426 };\n        float3 param_14 = fa_indirect_diffuse(param_11, _548, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap);\n        float3 lit = ambient(param_12, param_13, param_14, _548, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        int _8027 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _8027; ln++)\n        {\n            int param_15 = ln;\n            int _8040 = fa_cl_light(param_15, _548, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_16 = _8040;\n            if (fa_baked_keep(param_16, _548, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_17 = _8040;\n            float3 param_18 = in.fa_world_pos;\n            float3 param_19 = _8362;\n            LightSample _8056 = fa_light_shadowed(param_17, param_18, param_19, fa_rt_slope, _548, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2200, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            SurfaceInput param_20 = SurfaceInput{ in.fa_world_pos, _8362, in.fa_world_tangent, _7938, in.fa_vertex_color, _7948, short(gl_FrontFacing) };\n            Surface param_21 = Surface{ _8401, _8402, _8403, _8404, _8405, _8406, _8407, _8408, _8409, _8410, _8411, _8412, _8413, _8414, _8415, _8416, _8417, _8418, _8419, _8420, _8421, _8422, _8423, _8424, _8425, _8426 };\n            LightSample param_22 = _8056;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    float3 _8071 = result;\n    float3 _8072 = _8071 + _8407;\n    result = _8072;\n    float3 param_23 = _8072;\n    float3 param_24 = in.fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24, _2200);\n    bool _8081 = _548.fa_fog.w > 0.0;\n    bool _8088;\n    if (!_8081)\n    {\n        _8088 = _548.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _8088 = _8081;\n    }\n    if (_8088)\n    {\n        float3 _8097 = in.fa_world_pos - _548.fa_camera_pos.xyz;\n        float _8103 = dot(_8097, _548.fa_fog_c.xyz);\n        bool _8107 = _548.fa_fog_c.w > 0.5;\n        float _8108;\n        if (_8107)\n        {\n            _8108 = _8103;\n        }\n        else\n        {\n            _8108 = length(_8097);\n        }\n        float _8120 = _8108 - _548.fa_fog_b.x;\n        if (_8120 > 0.0)\n        {\n            float _8129 = _548.fa_fog.w * _8120;\n            float tau = _8129 * _8129;\n            if (_548.fa_fog_b.y > 0.0)\n            {\n                float _8145;\n                if (_8107)\n                {\n                    _8145 = in.fa_world_pos.y - (_548.fa_fog_c.y * _8103);\n                }\n                else\n                {\n                    _8145 = _548.fa_camera_pos.y;\n                }\n                float _8166 = mix(_8145, in.fa_world_pos.y, fast::clamp(_548.fa_fog_b.x / _8108, 0.0, 1.0));\n                float _8170 = in.fa_world_pos.y - _8166;\n                float _8175 = _8166 - _548.fa_fog_b.z;\n                float _8180 = in.fa_world_pos.y - _548.fa_fog_b.z;\n                bool _8183 = _8175 <= 0.0;\n                bool _8184 = !_8183;\n                bool _8190;\n                if (_8184)\n                {\n                    _8190 = _548.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8190 = _8183;\n                }\n                float _8191;\n                if (_8190)\n                {\n                    _8191 = _548.fa_fog_b.y;\n                }\n                else\n                {\n                    _8191 = _548.fa_fog_b.y * exp(-fast::min(_548.fa_fog_b.w * _8175, 80.0));\n                }\n                bool _8218;\n                if (_8184)\n                {\n                    _8218 = _548.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8218 = _8183;\n                }\n                float _8219;\n                if (_8218)\n                {\n                    _8219 = _548.fa_fog_b.y * _8175;\n                }\n                else\n                {\n                    _8219 = (_548.fa_fog_b.y * (1.0 - exp(-fast::min(_548.fa_fog_b.w * _8175, 80.0)))) / _548.fa_fog_b.w;\n                }\n                bool _8244 = _8180 <= 0.0;\n                bool _8251;\n                if (!_8244)\n                {\n                    _8251 = _548.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8251 = _8244;\n                }\n                float _8252;\n                if (_8251)\n                {\n                    _8252 = _548.fa_fog_b.y * _8180;\n                }\n                else\n                {\n                    _8252 = (_548.fa_fog_b.y * (1.0 - exp(-fast::min(_548.fa_fog_b.w * _8180, 80.0)))) / _548.fa_fog_b.w;\n                }\n                float _8279;\n                if (abs(_8170) < 0.001000000047497451305389404296875)\n                {\n                    _8279 = _8191;\n                }\n                else\n                {\n                    _8279 = (_8252 - _8219) / _8170;\n                }\n                tau += (_8120 * fast::max(_8279, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_548.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_8108 - _548.fa_retro_b.x) / fast::max(_548.fa_retro_b.y - _548.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _548.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_548.fa_retro.x > 0.0)\n    {\n        float3 param_25 = result;\n        float3 _8349 = fa_retro_depth(param_25, _548, gl_FragCoord);\n        result = _8349;\n    }\n    out.fa_frag_color = float4(result, _8402);\n    return out;\n}\n\n",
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
            "size": 256,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_548",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2200",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _335)\n{\n    int _338 = int(_335.fa_skin_info.y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _335, thread uint& gl_VertexIndex)\n{\n    int _348 = fa_morph_header(fa_anim_header, _335);\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    float4 _357 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _367)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        float4 _419 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + int(gl_VertexIndex)) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _501 = tangent;\n    float3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(_335.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            float4 _533 = tangent;\n            float4 _535 = tangent;\n            float4 _540 = tangent;\n            float3 _542 = _540.xyz * rsqrt(fast::max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _335, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _335, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _97 = _89.fa_retro.x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        float2 _118 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        float2 _134 = (floor(((_119.xy / float2(_122)) * _118) + float2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _146;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float3 _733 = _574.world_pos;\n    fa_world_pos = _733;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    float4 _601 = _89.fa_view_proj * float4(_733, 1.0);\n    float4 clip = _601;\n    float4 param_6 = _601;\n    float4 _604 = fa_retro_snap(param_6, _89);\n    clip = _604;\n    float2 param_7 = _574.uv;\n    float4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _89);\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_skin& _335 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _335, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _89, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_548",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2200",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _346)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_346.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _359 = int(_346.fa_skin_layout.x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = as_type<float>(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            float4 _492 = float4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _79)\n{\n    float3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * _79.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _79)\n{\n    bool _86 = _79.fa_retro.x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        float2 _107 = float2(_79.fa_retro.x * _79.fa_retro.y, _79.fa_retro.x) * 0.5;\n        float4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        float2 _123 = (floor(((_108.xy / float2(_111)) * _107) + float2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _79)\n{\n    float2 _135;\n    if (_79.fa_retro.z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _79, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _79);\n    float3 _720 = _566.world_pos;\n    fa_world_pos = _720;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    float4 _593 = _79.fa_view_proj * float4(_720, 1.0);\n    float4 clip = _593;\n    float4 param_6 = _593;\n    float4 _596 = fa_retro_snap(param_6, _79);\n    clip = _596;\n    float2 param_7 = _566.uv;\n    float4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _79);\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _79 [[buffer(0)]], constant fa_skin& _346 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _678 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _346);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _678;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _79, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_548",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2200",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _372)\n{\n    int _597 = int(_372.fa_skin_info.y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _372, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _607 = fa_morph_header(fa_anim_header, _372);\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    float4 _616 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _626)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        float4 _678 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + int(gl_VertexIndex)) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _760 = tangent;\n    float3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(_372.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            float4 _792 = tangent;\n            float4 _794 = tangent;\n            float4 _799 = tangent;\n            float3 _801 = _799.xyz * rsqrt(fast::max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _372, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _372, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _372)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_372.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _385 = int(_372.fa_skin_layout.x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = as_type<float>(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            float4 _518 = float4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105)\n{\n    float3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * _105.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _105)\n{\n    bool _112 = _105.fa_retro.x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        float2 _133 = float2(_105.fa_retro.x * _105.fa_retro.y, _105.fa_retro.x) * 0.5;\n        float4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        float2 _149 = (floor(((_134.xy / float2(_137)) * _133) + float2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _105)\n{\n    float2 _161;\n    if (_105.fa_retro.z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _105);\n    float3 _1002 = _833.world_pos;\n    fa_world_pos = _1002;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    float4 _860 = _105.fa_view_proj * float4(_1002, 1.0);\n    float4 clip = _860;\n    float4 param_6 = _860;\n    float4 _863 = fa_retro_snap(param_6, _105);\n    clip = _863;\n    float2 param_7 = _833.uv;\n    float4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _105);\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _105 [[buffer(0)]], constant fa_skin& _372 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _372, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _965 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _372);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _965;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _105, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 256,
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
            "size": 1024,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_548",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2200",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _75)\n{\n    return _75.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _75)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _75)\n{\n    bool _83 = _75.fa_retro.x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75.fa_retro.x * _75.fa_retro.y, _75.fa_retro.x) * 0.5;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / float2(_108)) * _104) + float2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _75)\n{\n    float2 _132;\n    if (_75.fa_retro.z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _75, constant fa_vel_params& _343, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now(_75);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _75);\n    float3 _612 = _362.world_pos;\n    float4 _373 = float4(_612, 1.0);\n    fa_world_pos = _612;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 _392 = _75.fa_view_proj * _373;\n    float4 clip = _392;\n    float4 param_6 = _392;\n    float4 _398 = fa_retro_snap(param_6, _75);\n    clip = _398;\n    float2 param_7 = _362.uv;\n    float4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _75);\n    fa_pre_depth = -(_75.fa_light_vp * _373).z;\n    fa_pre_r0 = float3(_75.fa_light_vp[0].x, _75.fa_light_vp[1].x, _75.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75.fa_light_vp[0].y, _75.fa_light_vp[1].y, _75.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75.fa_light_vp[0].z, _75.fa_light_vp[1].z, _75.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_347)\n    {\n        float4 _462 = float4(position, 1.0);\n        fa_vel_cur = float3((_343.fa_vel_vp * _373).xyw);\n        fa_vel_prev = float3((_343.fa_vel_prev_vp * float4((_612 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _75 [[buffer(0)]], constant fa_vel_params& _343 [[buffer(2)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _75, _343, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _199, thread float4& gl_FragCoord)\n{\n    float2 _205;\n    if (_199.fa_retro_b.z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _199, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param = _199.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _1000 = base_t;\n    _1000.x = _258.x;\n    _1000.y = _258.y;\n    _1000.z = _258.z;\n    base_t = _1000;\n    float4 _274 = (_1000 * _199.fa_base_color) * i.vertex_color;\n    float3 _943 = i.world_normal;\n    float2 _966 = float2(0.0);\n    if (_199.fa_maps.z > 0.5)\n    {\n        float param_4 = _199.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0) - float3(1.0);\n        bool _321 = _199.fa_layers_f.w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _966 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199.fa_maps.x;\n            float3 _1008 = _337;\n            _1008.x = _339.x;\n            _1008.y = _339.y;\n            m = _1008;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1008;\n            _943 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_10 = _199.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _1011 = mrt;\n    _1011.x = _370.x;\n    _1011.y = _370.y;\n    _1011.z = _370.z;\n    mrt = _1011;\n    float4 _402 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_14 = _199.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _948 = _199.fa_layers_a.x;\n    float _949 = _199.fa_layers_a.y;\n    float _952 = _199.fa_layers_a.z;\n    float _951 = _199.fa_layers_b.w;\n    float _954 = _199.fa_layers_c.x;\n    if (_199.fa_layers_c.z > 0.5)\n    {\n        if (mod(_199.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _948 *= _414.y;\n            _949 *= _414.z;\n            _951 *= _402.w;\n        }\n        if (_199.fa_layers_c.z > 1.5)\n        {\n            _952 *= mrt.x;\n            _954 *= mrt.w;\n        }\n    }\n    return Surface{ _274.xyz, _274.w, _943, fast::clamp(_199.fa_pbr.x * _370.z, 0.0, 1.0), fast::clamp(_199.fa_pbr.y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_199.fa_maps.y * (_414.x - 1.0)), _199.fa_emissive.xyz + (_199.fa_model_emissive.xyz * _446), _948, _949, _199.fa_layers_b.xyz, _951, _952, _199.fa_layers_a.w, _954, _199.fa_layers_c.y, _199.fa_layers_d.xyz, _199.fa_tr_a.x, _199.fa_tr_a.y, _199.fa_tr_b.xyz, _199.fa_tr_a.z, _199.fa_layers_e.x, _199.fa_layers_e.y, _199.fa_layers_e.z, _199.fa_layers_f.xyz, _199.fa_layers_e.w, _966 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _199 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _814 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _814 = -_814;\n    }\n    float2 param = in.fa_uv;\n    float2 _616 = fa_retro_uv(param, _199, gl_FragCoord);\n    float3 _626 = fast::normalize(_199.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _814, in.fa_world_tangent, _616, in.fa_vertex_color, _626, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _814, in.fa_world_tangent, _616, in.fa_vertex_color, _626, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _199, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _641 = fast::normalize(param_3.normal);\n    float3 _656 = fast::normalize(float3(dot(in.fa_pre_r0, _641), dot(in.fa_pre_r1, _641), dot(in.fa_pre_r2, _641)));\n    float _668 = _656.z;\n    float2 e = _656.xy / float2((abs(_656.x) + abs(_656.y)) + abs(_668));\n    if (_668 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _711 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _718;\n    if (_711)\n    {\n        _718 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 256,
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
            "size": 1024,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _361)\n{\n    int _364 = int(_361.fa_skin_info.y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex)\n{\n    int _374 = fa_morph_header(fa_anim_header, _361);\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    float4 _383 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _393)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        float4 _445 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + int(gl_VertexIndex)) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _527 = tangent;\n    float3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(_361.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            float4 _559 = tangent;\n            float4 _561 = tangent;\n            float4 _566 = tangent;\n            float3 _568 = _566.xyz * rsqrt(fast::max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _112)\n{\n    return _112.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _112)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _112.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _112)\n{\n    bool _119 = _112.fa_retro.x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        float2 _140 = float2(_112.fa_retro.x * _112.fa_retro.y, _112.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _112)\n{\n    float2 _168;\n    if (_112.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _595 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _604)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _647 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + int(gl_VertexIndex)) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _652.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex)\n{\n    int _688 = int(_361.fa_skin_info.z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _361);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _112, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _361, thread uint& gl_VertexIndex, constant fa_vel_params& _797, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = _797.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now(_112);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _112);\n    float3 _1088 = _816.world_pos;\n    float4 _827 = float4(_1088, 1.0);\n    fa_world_pos = _1088;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    float4 _846 = _112.fa_view_proj * _827;\n    float4 clip = _846;\n    float4 param_6 = _846;\n    float4 _852 = fa_retro_snap(param_6, _112);\n    clip = _852;\n    float2 param_7 = _816.uv;\n    float4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _112);\n    fa_pre_depth = -(_112.fa_light_vp * _827).z;\n    fa_pre_r0 = float3(_112.fa_light_vp[0].x, _112.fa_light_vp[1].x, _112.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_112.fa_light_vp[0].y, _112.fa_light_vp[1].y, _112.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_112.fa_light_vp[0].z, _112.fa_light_vp[1].z, _112.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_801)\n    {\n        float4 _915 = float4(position, 1.0);\n        fa_vel_cur = float3((_797.fa_vel_vp * _827).xyw);\n        fa_vel_prev = float3((_797.fa_vel_prev_vp * float4((_1088 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _112 [[buffer(0)]], constant fa_vel_params& _797 [[buffer(2)]], constant fa_skin& _361 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _112, fa_pal_tex, fa_pal_smp, fa_morph_tex, _361, gl_VertexIndex, _797, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 256,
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
            "size": 1024,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _375)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_375.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _387 = int(_375.fa_skin_layout.x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = as_type<float>(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            float4 _520 = float4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _105)\n{\n    return _105.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _105.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _105)\n{\n    bool _111 = _105.fa_retro.x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        float2 _132 = float2(_105.fa_retro.x * _105.fa_retro.y, _105.fa_retro.x) * 0.5;\n        float4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        float2 _148 = (floor(((_133.xy / float2(_136)) * _132) + float2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _105)\n{\n    float2 _160;\n    if (_105.fa_retro.z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _375, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_375.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _605 = int(_375.fa_skin_layout.x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = as_type<float>(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            float4 _737 = float4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _375, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _375, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _105, sampler fa_pal_smp, constant fa_skin& _375, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _855, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = _855.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now(_105);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _105);\n    float3 _1150 = _874.world_pos;\n    float4 _885 = float4(_1150, 1.0);\n    fa_world_pos = _1150;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    float4 _904 = _105.fa_view_proj * _885;\n    float4 clip = _904;\n    float4 param_6 = _904;\n    float4 _910 = fa_retro_snap(param_6, _105);\n    clip = _910;\n    float2 param_7 = _874.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _105);\n    fa_pre_depth = -(_105.fa_light_vp * _885).z;\n    fa_pre_r0 = float3(_105.fa_light_vp[0].x, _105.fa_light_vp[1].x, _105.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_105.fa_light_vp[0].y, _105.fa_light_vp[1].y, _105.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_105.fa_light_vp[0].z, _105.fa_light_vp[1].z, _105.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_859)\n    {\n        float4 _974 = float4(position, 1.0);\n        fa_vel_cur = float3((_855.fa_vel_vp * _885).xyw);\n        fa_vel_prev = float3((_855.fa_vel_prev_vp * float4((_1150 + (fa_prev_model(fa_pal_smp, _375, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _105 [[buffer(0)]], constant fa_vel_params& _855 [[buffer(2)]], constant fa_skin& _375 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1105 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _375);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1105;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _105, fa_pal_smp, _375, fa_prev_pal_tex, _855, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 256,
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
            "size": 1024,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _406)\n{\n    int _847 = int(_406.fa_skin_info.y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _857 = fa_morph_header(fa_anim_header, _406);\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    float4 _866 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _876)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        float4 _928 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + int(gl_VertexIndex)) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1010 = tangent;\n    float3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(_406.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            float4 _1042 = tangent;\n            float4 _1044 = tangent;\n            float4 _1049 = tangent;\n            float3 _1051 = _1049.xyz * rsqrt(fast::max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _406, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_406.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _418 = int(_406.fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = as_type<float>(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            float4 _551 = float4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _136)\n{\n    return _136.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _136)\n{\n    float3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * _136.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _136)\n{\n    bool _142 = _136.fa_retro.x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        float2 _163 = float2(_136.fa_retro.x * _136.fa_retro.y, _136.fa_retro.x) * 0.5;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / float2(_167)) * _163) + float2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _136)\n{\n    float2 _191;\n    if (_136.fa_retro.z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_406.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _636 = int(_406.fa_skin_layout.x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = as_type<float>(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            float4 _768 = float4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1078 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1087)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1130 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + int(gl_VertexIndex)) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1135.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1171 = int(_406.fa_skin_info.z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _406);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _406, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _406, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _136, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _406, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1275, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = _1275.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now(_136);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _136);\n    float3 _1587 = _1294.world_pos;\n    float4 _1305 = float4(_1587, 1.0);\n    fa_world_pos = _1587;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    float4 _1324 = _136.fa_view_proj * _1305;\n    float4 clip = _1324;\n    float4 param_6 = _1324;\n    float4 _1330 = fa_retro_snap(param_6, _136);\n    clip = _1330;\n    float2 param_7 = _1294.uv;\n    float4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _136);\n    fa_pre_depth = -(_136.fa_light_vp * _1305).z;\n    fa_pre_r0 = float3(_136.fa_light_vp[0].x, _136.fa_light_vp[1].x, _136.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_136.fa_light_vp[0].y, _136.fa_light_vp[1].y, _136.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_136.fa_light_vp[0].z, _136.fa_light_vp[1].z, _136.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1279)\n    {\n        float4 _1393 = float4(position, 1.0);\n        fa_vel_cur = float3((_1275.fa_vel_vp * _1305).xyw);\n        fa_vel_prev = float3((_1275.fa_vel_prev_vp * float4((_1587 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _406, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _136 [[buffer(0)]], constant fa_vel_params& _1275 [[buffer(2)]], constant fa_skin& _406 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _406, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1546 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _406);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1546;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _136, fa_pal_tex, fa_pal_smp, _406, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1275, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 256,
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
            "size": 1024,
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
