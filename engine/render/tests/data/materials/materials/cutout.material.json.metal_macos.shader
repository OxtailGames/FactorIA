{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "1dbad4e820db6524126c578bd9cbe142b867dd5035582af2455d70aa941db19e",
  "slang": "metal_macos",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _57)\n{\n    bool _66 = _57.fa_retro.x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57.fa_retro.x * _57.fa_retro.y, _57.fa_retro.x) * 0.5;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / float2(_91)) * _87) + float2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _57)\n{\n    float2 _115;\n    if (_57.fa_retro.z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57);\n    float3 _427 = _278.world_pos;\n    fa_world_pos = _427;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 param_6 = _57.fa_view_proj * float4(_427, 1.0);\n    float4 _307 = fa_retro_snap(param_6, _57);\n    float2 param_7 = _278.uv;\n    float4 param_8 = _307;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _57);\n    gl_Position = _307;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _57 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nconstant spvUnsafeArray<float, 63> _5005 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _663)\n{\n    float2 _8162;\n    if (_663.fa_retro_b.z > 0.5)\n    {\n        _8162 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8162 = uv;\n    }\n    return _8162;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1677 = _663.fa_cl_info.x < 0.0;\n    bool _1684;\n    if (!_1677)\n    {\n        _1684 = _663.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1684 = _1677;\n    }\n    bool _1692;\n    if (!_1684)\n    {\n        _1692 = _663.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1692 = _1684;\n    }\n    bool _1699;\n    if (!_1692)\n    {\n        _1699 = _663.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1699 = _1692;\n    }\n    bool _1706;\n    if (!_1699)\n    {\n        _1706 = _663.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1706 = _1699;\n    }\n    if (_1706)\n    {\n        return float4(0.0);\n    }\n    float4 _1716 = float4(world_pos, 1.0);\n    float _1722 = dot(_663.fa_cl_vpw, _1716);\n    if (!(_1722 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1744 = float2(dot(_663.fa_cl_vpx, _1716), dot(_663.fa_cl_vpy, _1716)) / float2(_1722);\n    int _1748 = int(_663.fa_cl_grid.x);\n    int _1752 = int(_663.fa_cl_grid.y);\n    int param = (int(_663.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_663.fa_cl_fwd.xyz, world_pos) + _663.fa_cl_fwd.w, _663.fa_cl_grid.w) / _663.fa_cl_grid.w) * _663.fa_cl_grid.z)), 0, int(_663.fa_cl_info.y) - 1) * _1752) + clamp(int(floor(((_1744.y * 0.5) + 0.5) * _663.fa_cl_grid.y)), 0, _1752 - 1)) * _1748)) + clamp(int(floor(((_1744.x * 0.5) + 0.5) * _663.fa_cl_grid.x)), 0, _1748 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1828 = fa_cluster_texel(param, _663, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1828.x), int(_1828.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6934 = dot(_663.fa_ct_fwd.xyz, world_pos) + _663.fa_ct_fwd.w;\n    float _6937 = fwidth(_6934);\n    bool _6940 = _663.fa_ct_b.y > 0.5;\n    bool _6947;\n    if (!_6940)\n    {\n        _6947 = _663.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6947 = _6940;\n    }\n    if (_6947)\n    {\n        fa_rt_slope = fast::min(1.5 * _6937, 0.100000001490116119384765625 * _6934);\n    }\n    fa_cl_ndir = int(_663.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6963 = fa_cluster_lookup(param, _663, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6963.x;\n    fa_cl_local = _6963.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8146 = fa_linear_to_srgb(param);\n        c = _8146;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8154 = fa_srgb_to_linear(param_1);\n            c = _8154;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _579;\n    if (bool(i.front_facing))\n    {\n        _579 = i.world_normal;\n    }\n    else\n    {\n        _579 = -i.world_normal;\n    }\n    float3 _603 = fast::normalize(i.world_tangent.xyz - (_579 * dot(_579, i.world_tangent.xyz)));\n    float3 _630 = fast::normalize(((_603 * m.x) + ((cross(_579, _603) * i.world_tangent.w) * m.y)) + (_579 * m.z));\n    float3 _633;\n    if (bool(i.front_facing))\n    {\n        _633 = _630;\n    }\n    else\n    {\n        _633 = -_630;\n    }\n    return _633;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _663, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    float param = _663.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8294 = fa_tex_fix(param_2, param_3);\n    float4 _11269 = base_t;\n    _11269.x = _8294.x;\n    _11269.y = _8294.y;\n    _11269.z = _8294.z;\n    base_t = _11269;\n    float4 _8308 = (_11269 * _663.fa_base_color) * i.vertex_color;\n    float3 _10996 = i.world_normal;\n    float2 _11019 = float2(0.0);\n    if (_663.fa_maps.z > 0.5)\n    {\n        float param_4 = _663.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8343 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8343 * 2.0) - float3(1.0);\n        bool _8350 = _663.fa_layers_f.w > 0.5;\n        bool _8357;\n        if (_8350)\n        {\n            _8357 = _663.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8357 = _8350;\n        }\n        if (_8357)\n        {\n            _11019 = m.xy;\n        }\n        else\n        {\n            float3 _8366 = m;\n            float2 _8368 = _8366.xy * _663.fa_maps.x;\n            float3 _11277 = _8366;\n            _11277.x = _8368.x;\n            _11277.y = _8368.y;\n            m = _11277;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _11277;\n            _10996 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    float param_10 = _663.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8398 = fa_tex_fix(param_12, param_13);\n    float4 _11280 = mrt;\n    _11280.x = _8398.x;\n    _11280.y = _8398.y;\n    _11280.z = _8398.z;\n    mrt = _11280;\n    float4 _8428 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    float param_14 = _663.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8428.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8439 = fa_tex_fix(param_16, param_17);\n    float param_18 = _663.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8471 = fa_tex_fix(param_20, param_21);\n    float _11001 = _663.fa_layers_a.x;\n    float _11002 = _663.fa_layers_a.y;\n    float _11005 = _663.fa_layers_a.z;\n    float _11004 = _663.fa_layers_b.w;\n    float _11007 = _663.fa_layers_c.x;\n    if (_663.fa_layers_c.z > 0.5)\n    {\n        if (mod(_663.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11001 *= _8439.y;\n            _11002 *= _8439.z;\n            _11004 *= _8428.w;\n        }\n        if (_663.fa_layers_c.z > 1.5)\n        {\n            _11005 *= mrt.x;\n            _11007 *= mrt.w;\n        }\n    }\n    return Surface{ _8308.xyz, _8308.w, _10996, fast::clamp(_663.fa_pbr.x * _8398.z, 0.0, 1.0), fast::clamp(_663.fa_pbr.y * _8398.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_663.fa_maps.y * (_8439.x - 1.0)), _663.fa_emissive.xyz + (_663.fa_model_emissive.xyz * _8471), _11001, _11002, _663.fa_layers_b.xyz, _11004, _11005, _663.fa_layers_a.w, _11007, _663.fa_layers_c.y, _663.fa_layers_d.xyz, _663.fa_tr_a.x, _663.fa_tr_a.y, _663.fa_tr_b.xyz, _663.fa_tr_a.z, _663.fa_layers_e.x, _663.fa_layers_e.y, _663.fa_layers_e.z, _663.fa_layers_f.xyz, _663.fa_layers_e.w, _11019 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1908 = rect.zw - rect.xy;\n    float2 _1912 = _1908 * atlas;\n    float2 _1916 = ddx * _1912;\n    float2 _1920 = ddy * _1912;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1908)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1916, _1916), dot(_1920, _1920)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1953 = _663.fa_counts.y < 0.5;\n    bool _1960;\n    if (!_1953)\n    {\n        _1960 = _663.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1960 = _1953;\n    }\n    if (_1960)\n    {\n        return;\n    }\n    float3 _1966 = dfdx(world_pos);\n    float3 _1969 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1973 = fa_cluster_texel(param, _663, fa_light_tex, fa_shadow_smp);\n    int _1977 = int(_1973.w);\n    if (_1977 < 1)\n    {\n        return;\n    }\n    int _1987 = int(_663.fa_counts.y + 0.5);\n    int param_1 = _1987;\n    float4 _1991 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1994 = _1991.yz;\n    int _1998 = int(_1991.w);\n    int param_2 = _1987 + 1;\n    float4 _2003 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2004 = _2003.x;\n    int _2010 = int(_663.fa_counts.w + 0.5) - 1;\n    int _2014 = int(_1973.z);\n    float3 _2279;\n    for (int k = 0; k < _1977; k++)\n    {\n        int _2027 = _2014 + k;\n        int param_3 = _1998 + (_2027 >> 2);\n        int _2044 = (_1987 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2027 & 3]) * 7);\n        int param_4 = _2044 + 6;\n        float4 _2049 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2049.w + 0.5) >> _2010) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2044;\n        float4 _2064 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2044 + 1;\n        float4 _2069 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2044 + 2;\n        float4 _2074 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2077 = _2064.xyz;\n        float _2082 = dot(_2077, world_pos) + _2064.w;\n        float3 _2084 = _2069.xyz;\n        float _2089 = dot(_2084, world_pos) + _2069.w;\n        float3 _2091 = _2074.xyz;\n        float _2096 = dot(_2091, world_pos) + _2074.w;\n        bool _2101 = abs(_2082) > 0.5;\n        bool _2109;\n        if (!_2101)\n        {\n            _2109 = abs(_2089) > 0.5;\n        }\n        else\n        {\n            _2109 = _2101;\n        }\n        bool _2117;\n        if (!_2109)\n        {\n            _2117 = abs(_2096) > 0.5;\n        }\n        else\n        {\n            _2117 = _2109;\n        }\n        if (_2117)\n        {\n            continue;\n        }\n        float _2132 = fast::clamp(dot(geo_normal, fast::normalize(_2091)) * _2049.z, 0.0, 1.0);\n        if (_2132 <= 0.0)\n        {\n            continue;\n        }\n        float _2152 = (fast::clamp((0.5 - abs(_2096)) * 10.0, 0.0, 1.0) * _2132) * _2049.x;\n        float2 _2160 = float2(_2082 + 0.5, 0.5 - _2089);\n        float2 _2170 = float2(dot(_2077, _1966), dot(_2084, _1966));\n        float2 _2180 = float2(dot(_2077, _1969), dot(_2084, _1969));\n        int param_8 = _2044 + 5;\n        float4 _2185 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2044 + 3;\n        float4 _2190 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2044 + 4;\n        float4 _2195 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2185.xyz;\n        bool _2205 = _2190.z > _2190.x;\n        if (_2205)\n        {\n            float4 param_11 = _2190;\n            float2 param_12 = _2160;\n            float2 param_13 = _1994;\n            float2 param_14 = _2170;\n            float2 param_15 = _2180;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2004 > 0.5) && (_2004 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2231 = fa_dc_to_linear(param_16);\n                float4 _11096 = tx;\n                _11096.x = _2231.x;\n                _11096.y = _2231.y;\n                _11096.z = _2231.z;\n                tx = _11096;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2152 * tex_a) * _2185.w, 0.0, 1.0)));\n        if (_2195.z > _2195.x)\n        {\n            float4 param_17 = _2195;\n            float2 param_18 = _2160;\n            float2 param_19 = _1994;\n            float2 param_20 = _2170;\n            float2 param_21 = _2180;\n            float4 _2275 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2004 > 1.5)\n            {\n                float3 param_22 = _2275.xyz;\n                float3 _2285 = fa_dc_to_srgb(param_22);\n                _2279 = _2285;\n            }\n            else\n            {\n                _2279 = _2275.xyz;\n            }\n            float3 _2294 = (_2279 * 2.0) - float3(1.0);\n            float2 _2299 = _2294.xy * _2049.y;\n            float3 _2321 = (fast::normalize(_2077) * _2299.x) + (fast::normalize(_2084) * _2299.y);\n            float3 _2324 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2324, fast::normalize((_2324 * fast::max(_2294.z, 0.0500000007450580596923828125)) + (_2321 - (_2324 * dot(_2324, _2321)))), float3(fast::clamp(_2152 * (_2205 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8587 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8597 = _8587 + float3(dot(_8587, _8587.yzx + float3(33.3300018310546875)));\n    return fract((_8597.x + _8597.y) * _8597.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p)\n{\n    float2 _8611 = floor(p);\n    float2 _8614 = fract(p);\n    float2 _8622 = (_8614 * _8614) * (float2(3.0) - (_8614 * 2.0));\n    float2 param = _8611;\n    float2 param_1 = _8611 + float2(1.0, 0.0);\n    float _8631 = _8622.x;\n    float2 param_2 = _8611 + float2(0.0, 1.0);\n    float2 param_3 = _8611 + float2(1.0);\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8631), mix(fa_hash21(param_2), fa_hash21(param_3), _8631), _8622.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, constant fa_mesh_fs_params& _663)\n{\n    float2 _8651 = xz * 3.0;\n    float2 _8654 = floor(_8651);\n    float2 param = _8654 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8672 = fract(_8651) - float2(0.5);\n    float2 param_1 = _8654 + float2(3.0);\n    float2 param_2 = _8654 + float2(29.0);\n    float2 _8690 = _8672 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8654 + float2(17.0);\n    float _8702 = fract((_663.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8705 = length(_8690);\n    float _8710 = _8705 - (_8702 * 0.3499999940395355224609375);\n    return (_8690 / float2(fast::max(_8705, 9.9999997473787516355514526367188e-05))) * (sin(_8710 * 70.0) * (((1.0 - _8702) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8710)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8672.x), abs(_8672.y)))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, constant fa_mesh_fs_params& _663, thread float3& fa_world_pos)\n{\n    float _8749 = fast::clamp(_663.fa_weather.x, 0.0, 1.0);\n    float _8753 = fast::clamp(_663.fa_weather.y, 0.0, 1.0);\n    float _8757 = fast::clamp(_663.fa_weather.w, 0.0, 1.0);\n    if (((_8749 <= 0.0) && (_8753 <= 0.0)) && (_8757 <= 0.0))\n    {\n        return;\n    }\n    float3 _8772 = s.normal;\n    float _8776 = _8753 * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8772).y);\n    float _8779 = s.metallic;\n    float _8781 = 1.0 - fast::clamp(_8779, 0.0, 1.0);\n    float _8785 = 1.0 - _8776;\n    float _8786 = _8749 * _8785;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8786) * _8781));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8786);\n    float _8809 = (0.300000011920928955078125 * _8786) * _8781;\n    if (_8809 > s.clearcoat)\n    {\n        s.clearcoat = _8809;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8822;\n    if (_8757 > 0.0)\n    {\n        _8822 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8822 = 0.0;\n    }\n    if (_8822 > 0.0)\n    {\n        float2 param = fa_world_pos.xz * 0.4000000059604644775390625;\n        float2 param_1 = (fa_world_pos.xz * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float _8868 = (smoothstep(0.0, 0.07999999821186065673828125, (_8757 * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param) * 0.64999997615814208984375) + (fa_vnoise(param_1) * 0.3499999940395355224609375))) * _8822) * _8785;\n        if (_8868 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_8868));\n            float _8883 = fast::clamp(_663.fa_weather2.x, 0.0, 1.0);\n            if (_8883 > 0.0)\n            {\n                float2 param_2 = fa_world_pos.xz;\n                float param_3 = _8883;\n                float2 _8893 = fa_ripples(param_2, param_3, _663);\n                n += (float3(_8893.x, 0.0, _8893.y) * _8868);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8868));\n            s.metallic *= (1.0 - _8868);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8868);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8868);\n            s.clearcoat = fast::max(s.clearcoat, _8868);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_663.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8776 * 0.949999988079071044921875));\n    s.metallic *= _8785;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8776);\n    s.clearcoat *= _8785;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _8100)\n{\n    if (alpha < _8100.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _663)\n{\n    if (_663.fa_gi.w != 0.0)\n    {\n        float _673 = fa_dither_noise(gl_FragCoord);\n        bool _676;\n        if (_663.fa_gi.w > 0.0)\n        {\n            _676 = _673 >= _663.fa_gi.w;\n        }\n        else\n        {\n            _676 = _673 < (-_663.fa_gi.w);\n        }\n        if (_676)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4930 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4938 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4941 = int(_4930);\n    int _4944 = int(_4938);\n    float _4954 = _4938 - float(_4944);\n    int _5009 = (_4941 * 9) + _4944;\n    int _5029 = ((_4941 + 1) * 9) + _4944;\n    return mix(mix(_5005[_5009], _5005[_5009 + 1], _4954), mix(_5005[_5029], _5005[_5029 + 1], _4954), _4930 - float(_4941));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _10905 = false;\n    float _10906 = 1.0;\n    float _10907 = 1.0;\n    float _10908 = 1.0;\n    float _10909 = 0.0;\n    float _10910 = 0.0;\n    float _10911 = 0.0;\n    float _10912 = 0.0;\n    float _10914 = 1.0;\n    bool _10915 = false;\n    float3 _10916 = float3(0.0);\n    float _10917 = 1.0;\n    float _10918 = 1.0;\n    float _10919 = 1.0;\n    float _10920 = 0.0;\n    float _10921 = 0.0;\n    float3 _10922 = float3(1.0, 0.0, 0.0);\n    float3 _10923 = float3(0.0, 0.0, 1.0);\n    float _10924 = 1.0;\n    float _10925 = 1.0;\n    bool _10926 = false;\n    float _10927 = 0.0;\n    float3 _10928 = float3(1.0, 0.0, 0.0);\n    float _10929 = 0.0;\n    float _10930 = 0.0;\n    float3 _10931 = float3(1.0);\n    float _10932 = 0.0;\n    float _5089 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5093 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5098 = (_5089 != 1.0) || (_5093 != 1.5);\n    bool _5107;\n    if (!_5098)\n    {\n        _5107 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5107 = _5098;\n    }\n    if (_5107)\n    {\n        float _5115 = (_5093 - 1.0) / (_5093 + 1.0);\n        f0 = mix(fast::min(float3(_5115 * _5115) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5089, s.albedo, float3(metallic));\n        _10906 = mix(_5089, 1.0, metallic);\n        _10905 = true;\n    }\n    float _5142 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5142 > 0.0)\n    {\n        float _5150 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10909 = _5142;\n        _10910 = _5150;\n        float _5157 = _5150 * _5150;\n        _10911 = _5157;\n        _10912 = _5157 * _5157;\n        float _5169 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10914 = _5169;\n        _10907 = 1.0 - (_5142 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5169, 0.0, 1.0), 5.0))));\n        _10905 = true;\n    }\n    float3 _5188 = fast::max(s.sheen_color, float3(0.0));\n    float _5197 = fast::max(_5188.x, fast::max(_5188.y, _5188.z));\n    if (_5197 > 0.0)\n    {\n        float _5205 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10915 = true;\n        _10916 = _5188;\n        _10917 = _5205;\n        _10918 = _5205 * _5205;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5205;\n        float _5222 = fa_sheen_albedo(param, param_1);\n        _10920 = _5222;\n        _10919 = 1.0 - fast::min(_5197 * _5222, 1.0);\n        _10905 = true;\n    }\n    _10908 = _10907 * _10919;\n    float _5241 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5241 != 0.0)\n    {\n        float3 _5256 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5256;\n        if (dot(_5256, _5256) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5272 = t;\n        float3 _5273 = fast::normalize(_5272);\n        t = _5273;\n        float3 _5298 = fast::normalize((_5273 * cos(s.anisotropy_rotation)) + ((cross(n, _5273) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10922 = _5298;\n        _10923 = cross(n, _5298);\n        float _5308 = roughness * roughness;\n        float _5314 = mix(_5308, 1.0, _5241 * _5241);\n        bool _5316 = _5241 > 0.0;\n        _10924 = _5316 ? _5314 : _5308;\n        _10925 = _5316 ? _5308 : _5314;\n        _10921 = _5241;\n        _10905 = true;\n    }\n    float _5333 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5333 > 0.0)\n    {\n        float3 _5348 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5348;\n        if (dot(_5348, _5348) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5363 = t_1;\n        float3 _5364 = fast::normalize(_5363);\n        t_1 = _5364;\n        float3 _5373 = cross(n, _5364) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10928 = fast::normalize((t_1 * s.hair_flow.x) + (_5373 * s.hair_flow.y));\n        }\n        else\n        {\n            _10928 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5373 * sin(s.anisotropy_rotation)));\n        }\n        _10926 = true;\n        _10927 = _5333;\n        _10929 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _10930 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10931 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _10932 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5333;\n        _10905 = true;\n    }\n    return FaLayers{ short(_10905), _10906, _10907, _10908, _10909, _10910, _10911, _10912, i.world_normal, _10914, short(_10915), _10916, _10917, _10918, _10919, _10920, _10921, _10922, _10923, _10924, _10925, short(_10926), _10927, _10928, _10929, _10930, _10931, _10932 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _663, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_663.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4085 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4085;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _663)\n{\n    return 1.0 + (3.0 * fast::clamp(_663.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _663, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4741 = (1.0 - _663.fa_rpa_tile.w) - _663.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4746 = _663.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4741 > 0.0005000000237487256526947021484375)\n    {\n        if (_4746)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _663.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _663, fa_env_smp, fa_probe_atlas) * _4741;\n            }\n        }\n        else\n        {\n            amb = _663.fa_ambient.xyz * _4741;\n        }\n    }\n    bool _4797 = _663.fa_rpa_tile.w > 0.0;\n    if (_4797)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _663.fa_rpa_tile.xy;\n            float param_4 = _663.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _663, fa_env_smp, fa_probe_atlas) * _663.fa_rpa_tile.w);\n        }\n    }\n    bool _4828 = _663.fa_rpb_tile.w > 0.0;\n    if (_4828)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _663.fa_rpb_tile.xy;\n            float param_7 = _663.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _663, fa_env_smp, fa_probe_atlas) * _663.fa_rpb_tile.w);\n        }\n    }\n    if ((_4746 || _4797) || _4828)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_663);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4105 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4108 = _4105.x;\n    float _4110 = _4105.z;\n    float2 e = float2(_4108, _4110);\n    if (_4105.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4110)) * ((_4108 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4108)) * ((_4110 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _8982 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _8987 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _8992 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _8997 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9000 = _8997.z < 0.5;\n    bool _9008;\n    if (!_9000)\n    {\n        _9008 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9008 = _9000;\n    }\n    if (_9008)\n    {\n        return float3(0.0);\n    }\n    float _9015 = fast::max(_8982.w, 9.9999997473787516355514526367188e-05);\n    float3 _9018 = _8987.xyz;\n    float3 _9022 = _8982.xyz;\n    float3 _9026 = (fa_world_pos - _9022) / float3(_9015);\n    float3 _9035 = fast::min(_9026 + float3(0.5), (_9018 - float3(0.5)) - _9026);\n    float _9044 = fast::min(_9035.x, fast::min(_9035.y, _9035.z));\n    if (!(_9044 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9059 = _9018 - float3(1.0);\n    float3 _9060 = fast::clamp(_9026, float3(0.0), _9059);\n    float3 _9068 = fast::min(floor(_9060), fast::max(_9018 - float3(2.0), float3(0.0)));\n    float3 _9072 = _9060 - _9068;\n    float3 _9083 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9015));\n    int _9088 = int(_8992.y + 0.5);\n    float _9093 = 0.3257350027561187744140625 * n.y;\n    float _9097 = 0.3257350027561187744140625 * n.z;\n    float _9101 = 0.3257350027561187744140625 * n.x;\n    float _9108 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9115 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9124 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9131 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9144 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9151 = 8 + int(_8997.w);\n    float _9178;\n    float _9191;\n    float _9205;\n    for (int k = 0; k < _9151; k++)\n    {\n        float _9164 = float(k & 1);\n        float _9168 = float((k >> 1) & 1);\n        float _9172 = float((k >> 2) & 1);\n        if (_9164 > 0.5)\n        {\n            _9178 = _9072.x;\n        }\n        else\n        {\n            _9178 = 1.0 - _9072.x;\n        }\n        if (_9168 > 0.5)\n        {\n            _9191 = _9072.y;\n        }\n        else\n        {\n            _9191 = 1.0 - _9072.y;\n        }\n        if (_9172 > 0.5)\n        {\n            _9205 = _9072.z;\n        }\n        else\n        {\n            _9205 = 1.0 - _9072.z;\n        }\n        float _9215 = (_9178 * _9191) * _9205;\n        if (!(_9215 > 0.0))\n        {\n            continue;\n        }\n        float3 _9228 = fast::min(_9068 + float3(_9164, _9168, _9172), _9059);\n        int _9248 = int(((_8992.x + _9228.x) + (_8987.x * (_9228.y + (_8987.y * _9228.z)))) + 0.5);\n        float2 _9263 = float2(float(_9248 % _9088) * 10.0, 1024.0 + (float(_9248 / _9088) * 11.0));\n        float2 param_4 = _9263 + float2(9.5, 10.5);\n        float4 _9271 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9274 = _9271.y < 0.5;\n        bool _9283;\n        if (!_9274)\n        {\n            _9283 = _9271.x > _8997.y;\n        }\n        else\n        {\n            _9283 = _9274;\n        }\n        if (_9283)\n        {\n            continue;\n        }\n        float3 _9295 = _9083 - (_9022 + (_9228 * _9015));\n        float _9298 = length(_9295);\n        float3 _9304 = _9295 / float3(fast::max(_9298, 9.9999997473787516355514526367188e-05));\n        float _9314 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9304, n) + 1.0) * 0.5);\n        float w = _9215 * (_9314 * _9314);\n        float3 param_5 = _9304;\n        float2 param_6 = (_9263 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9333 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9340 = _9298 / fast::max(_8992.z, 9.9999997473787516355514526367188e-05);\n        float _9343 = _9333.x;\n        if (_9340 > _9343)\n        {\n            float _9356 = fast::max(_9333.y - (_9343 * _9343), 0.0);\n            float _9361 = _9340 - _9343;\n            float _9370 = _9356 / fast::max(_9356 + (_9361 * _9361), 9.9999999600419720025001879548654e-13);\n            w *= ((_9370 * _9370) * _9370);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9263 + float2(0.5, 10.5);\n        float2 param_8 = _9263 + float2(1.5, 10.5);\n        float2 param_9 = _9263 + float2(2.5, 10.5);\n        float2 param_10 = _9263 + float2(3.5, 10.5);\n        float2 param_11 = _9263 + float2(4.5, 10.5);\n        float2 param_12 = _9263 + float2(5.5, 10.5);\n        float2 param_13 = _9263 + float2(6.5, 10.5);\n        float2 param_14 = _9263 + float2(7.5, 10.5);\n        float2 param_15 = _9263 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9093)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9097)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9101)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9108)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9115)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9124)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9131)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9144)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9044 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9493;\n    if (_663.fa_gi.z > 0.5)\n    {\n        _9493 = _8997.x;\n    }\n    else\n    {\n        _9493 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_8992.w * _9493);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _9517 = fast::normalize(_663.fa_camera_pos.xyz - fa_world_pos);\n    int _9522 = int(_663.fa_gi.x + 0.5);\n    int _9527 = int(_663.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9527) && (k < 8); k++)\n    {\n        int param = _9522 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9517;\n        float3 _9552 = fa_gi_grid(param, param_1, param_2, param_3, _663, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9557 = param_3 * left;\n        acc += (_9552 * _9557);\n        left -= _9557;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_663.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9586 = fa_gi_light(param, param_1, _663, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9586;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _663, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_663.fa_gi_px.x > 0.5)\n    {\n        float4 _9628 = float4(fa_world_pos, 1.0);\n        float2 _9647 = float2(dot(_663.fa_ct_vpx, _9628), dot(_663.fa_ct_vpy, _9628)) / float2(fast::max(dot(_663.fa_ct_vpw, _9628), 9.9999997473787516355514526367188e-05));\n        float _9656;\n        if (_663.fa_ct_a.y > 0.5)\n        {\n            _9656 = (_9647.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9656 = 0.5 - (_9647.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_9647.x * 0.5) + 0.5, _9656) * _663.fa_ct_a.zw), int2(0), int2(_663.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_663.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _663.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _663, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_663.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _663, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_663.fa_cl_info.x) + int(_663.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _663, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _663)\n{\n    return li * ((_663.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _663) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6904;\n    if (fa_lm.z > 0.5)\n    {\n        _6904 = 0.0;\n    }\n    else\n    {\n        _6904 = 1.0 - fast::clamp(_663.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6915 = _6904 < 1.0;\n    bool _6921;\n    if (_6915)\n    {\n        int param = li;\n        _6921 = fa_light_baked(param, _663, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6921 = _6915;\n    }\n    return _6921 ? _6904 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _663) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _926 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _939 = (c - (ru * hx)) - p;\n        float3 _945 = ru * (2.0 * hx);\n        float _951 = fast::max(dot(_945, _945), 9.9999999392252902907785028219223e-09);\n        float _955 = dot(_939, _945);\n        float t = fast::clamp((-_955) / _951, 0.0, 1.0);\n        if (_926)\n        {\n            float _970 = dot(r, _945);\n            float _976 = _951 - (_970 * _970);\n            if (abs(_976) > (9.9999997473787516355514526367188e-06 * _951))\n            {\n                t = fast::clamp(((dot(r, _939) * _970) - _955) / _976, 0.0, 1.0);\n            }\n        }\n        return (p + _939) + (_945 * t);\n    }\n    float3 q = p;\n    float _1008 = dot(r, axis);\n    bool _1016;\n    if (_926)\n    {\n        _1016 = abs(_1008) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1016 = _926;\n    }\n    if (_1016)\n    {\n        float _1026 = dot(c - p, axis) / _1008;\n        if (_1026 > 0.0)\n        {\n            q = p + (r * _1026);\n        }\n    }\n    float3 _1039 = q - c;\n    float2 xy = float2(dot(_1039, ru), dot(_1039, uu));\n    if (shape > 0.5)\n    {\n        float _1054 = length(xy);\n        if (_1054 > hx)\n        {\n            xy *= (hx / _1054);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _693 = abs(d);\n    float _695 = _693.x;\n    float _697 = _693.y;\n    bool _698 = _695 >= _697;\n    bool _706;\n    if (_698)\n    {\n        _706 = _695 >= _693.z;\n    }\n    else\n    {\n        _706 = _698;\n    }\n    int _707;\n    if (_706)\n    {\n        _707 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _721;\n        if (_697 >= _693.z)\n        {\n            _721 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _721 = (d.z > 0.0) ? 4 : 5;\n        }\n        _707 = _721;\n    }\n    return _707;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _846 = dot(d, right);\n    float _850 = dot(d, up);\n    float _861;\n    if (((_846 * _846) + (_850 * _850)) > 1.0000000133514319600180897396058e-10)\n    {\n        _861 = precise::atan2(_850, _846) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _861 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_861 - floor(_861)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1092 = fa_light_base(param, _663);\n    bool _1096 = _663.fa_ambient.w > 4.5;\n    int param_1 = _1092;\n    float4 _1100 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1092 + 1;\n    float4 _1105 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1108 = _1105.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1120 = _1096 && (_1108 > 2.5);\n    fa_light_is_area = _1120;\n    bool _1122 = _1108 < 0.5;\n    float3 l;\n    if (_1122)\n    {\n        l = fast::normalize(_1100.xyz);\n        if (_1096)\n        {\n            int param_3 = _1092 + 6;\n            float4 _1136 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1136.z > 0.5)\n            {\n                int param_4 = _1092 + 4;\n                float4 _1146 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1092 + 5;\n                float4 _1151 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1136.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1146.xyz) * _1146.w, (-dot(world_pos, _1151.xyz)) * _1151.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1181 = _1100.xyz;\n        float3 _1183 = _1181 - world_pos;\n        float3 to_light = _1183;\n        float _1186 = length(_1183);\n        float reach = _1186;\n        bool front = true;\n        if (_1120)\n        {\n            int param_8 = _1092 + 7;\n            reach = fast::max(_1186 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1092 + 4;\n            float4 _1210 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1092 + 5;\n            float4 _1215 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1092 + 6;\n            float4 _1220 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1221 = _1220.w;\n            int param_12 = _1092 + 2;\n            float3 _1228 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1230 = _1221 > 1.5;\n            bool _1238;\n            if (!_1230)\n            {\n                _1238 = dot(_1228, to_light) < 0.0;\n            }\n            else\n            {\n                _1238 = _1230;\n            }\n            front = _1238;\n            float3 r = float3(0.0);\n            float3 _1247 = _663.fa_camera_pos.xyz - world_pos;\n            bool _1251 = dot(n, n) > 0.5;\n            bool _1259;\n            if (_1251)\n            {\n                _1259 = dot(_1247, _1247) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1259 = _1251;\n            }\n            if (_1259)\n            {\n                r = reflect(-fast::normalize(_1247), fast::normalize(n));\n            }\n            float3 param_13 = _1181;\n            float3 param_14 = _1228;\n            float3 param_15 = _1210.xyz;\n            float3 param_16 = _1215.xyz;\n            float param_17 = _1210.w;\n            float param_18 = _1215.w;\n            float param_19 = _1221;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1295 = length(to_light);\n        dist = _1295;\n        l = to_light / float3(fast::max(_1295, 9.9999997473787516355514526367188e-05));\n        float _1309 = reach / fast::max(_1100.w, 0.001000000047497451305389404296875);\n        float _1315 = fast::clamp(1.0 - (_1309 * _1309), 0.0, 1.0);\n        float _1317;\n        if (front)\n        {\n            _1317 = _1315 * _1315;\n        }\n        else\n        {\n            _1317 = 0.0;\n        }\n        atten = _1317;\n        bool _1328 = _1108 < 2.5;\n        if ((_1108 > 1.5) && _1328)\n        {\n            int param_22 = _1092 + 2;\n            float4 _1336 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1346 = _1336.w;\n            int param_23 = _1092 + 3;\n            float4 _1351 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1352 = _1351.x;\n            float cos_inner = _1352;\n            if (_1352 > 1.5)\n            {\n                cos_inner = mix(_1346, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1346, cos_inner, dot(-l, fast::normalize(_1336.xyz)));\n        }\n        if (_1096 && (_1108 < 1.5))\n        {\n            int param_24 = _1092 + 6;\n            float4 _1376 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1376.z > 0.5)\n            {\n                float3 _1384 = -to_light;\n                int param_25 = _1092 + 4;\n                int param_26 = _1092 + 5;\n                float3 _1398 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1402 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1411 = float3(dot(_1384, _1398), dot(_1384, _1402), dot(_1384, cross(_1398, _1402)));\n                float3 param_27 = _1411;\n                int _1415 = fa_cube_face(param_27);\n                int param_28 = _1415;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1442 = float2(dot(_1411, cross(param_29, param_30)), dot(_1411, param_30)) / float2(fast::max(dot(_1411, param_29), 9.9999997473787516355514526367188e-05));\n                int _1446 = _1415 / 3;\n                float2 param_31 = _1376.xy + (float2(float(_1415 - (_1446 * 3)), float(_1446)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1442.x), 0.5 - (0.5 * _1442.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1092 + 7;\n            float4 _1476 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1476.z > 0.5)\n            {\n                int param_34 = _1092 + 2;\n                int param_35 = _1092 + 4;\n                int param_36 = _1092 + 5;\n                float2 param_37 = _1476.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1096 && _1328)\n            {\n                int param_42 = _1092 + 6;\n                float4 _1523 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1092 + 7;\n                float4 _1528 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1531 = _1523.z > 0.5;\n                bool _1538;\n                if (!_1531)\n                {\n                    _1538 = _1528.z > 0.5;\n                }\n                else\n                {\n                    _1538 = _1531;\n                }\n                if (_1538)\n                {\n                    int param_44 = _1092 + 2;\n                    float4 _1545 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1549 = fast::normalize(_1545.xyz);\n                    int param_45 = _1092 + 4;\n                    float4 _1554 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1092 + 5;\n                    float4 _1559 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1531)\n                    {\n                        float3 _1567 = -to_light;\n                        float _1574 = _1545.w;\n                        float _1590 = 0.5 / fast::max(dot(_1567, _1549) * (sqrt(fast::max(1.0 - (_1574 * _1574), 0.0)) / fast::max(_1574, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1523.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1567, _1554.xyz) * _1590), 0.5 - (dot(_1567, _1559.xyz) * _1590));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1528.z > 0.5)\n                    {\n                        float2 param_49 = _1528.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1549;\n                        float3 param_52 = _1554.xyz;\n                        float3 param_53 = _1559.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10893 = _1105.xyz * atten;\n    if (_1096)\n    {\n        _10893 *= fa_light_tint;\n    }\n    int _1659;\n    if (_1122)\n    {\n        _1659 = 0;\n    }\n    else\n    {\n        _1659 = ((_1108 > 1.5) && (_1108 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _10893, atten, 1.0, dist, _1659 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2395)\n{\n    float _2385;\n    if (i == 0)\n    {\n        _2385 = _2395.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2401;\n        if (i == 1)\n        {\n            _2401 = _2395.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2409;\n            if (i == 2)\n            {\n                _2409 = _2395.fa_shadow_split.z;\n            }\n            else\n            {\n                _2409 = _2395.fa_shadow_split.w;\n            }\n            _2401 = _2409;\n        }\n        _2385 = _2401;\n    }\n    return _2385;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2442 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2446;\n    if (conv.x < 0.5)\n    {\n        _2446 = _2442;\n    }\n    else\n    {\n        _2446 = (conv.y * conv.z) / (conv.z - (_2442 * (conv.z - conv.y)));\n    }\n    return _2446;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread float4& gl_FragCoord, sampler fa_shadow_smp, constant fa_shadows& _2395, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2492 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2498 = float2(cos(_2492), sin(_2492));\n    float2 dir = _2498;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2507;\n        if (k < 0.0)\n        {\n            _2507 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2507 = k;\n        }\n        float _2526 = fast::clamp((_2507 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2545 = sqrt((float(i) + 0.5) * 0.0625) * _2526;\n            float2 param_3 = uv + (dir * (_2395.fa_shadow_bias.zw * _2545));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2559 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2559 < (zr - (_2545 * plane)))\n            {\n                sum += _2559;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2587 = sum / cnt;\n        float _2597;\n        if (k < 0.0)\n        {\n            _2597 = (-k) / fast::max(_2587, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2597 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2587, 0.0) * unit) * _2597) / texel_m, 1.5, 16.0);\n        dir = _2498;\n    }\n    float lit = 0.0;\n    int _2623 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2623; i_1++)\n    {\n        float _2642 = sqrt((float(i_1) + 0.5) / float(_2623)) * radius;\n        float2 param_7 = uv + (dir * (_2395.fa_shadow_bias.zw * _2642));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2642 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2623);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float4& gl_FragCoord, sampler fa_shadow_smp, constant fa_shadows& _2395, texture2d<float> fa_shadow_tex)\n{\n    float _2688 = fast::max(_2395.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2693 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2699 = sqrt(1.0 - (_2693 * _2693));\n    float _2707 = fast::min(_2699 / fast::max(_2693, 0.20000000298023223876953125), 4.0);\n    float _2712;\n    if (_2395.fa_shadow_bias.y > 0.0)\n    {\n        _2712 = _2395.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2712 = 1.5 * _2395.fa_shadow_info[ci].x;\n    }\n    float4 _2737 = _2395.fa_shadow_mat[ci] * float4(world + (n * (_2712 * _2699)), 1.0);\n    float _2744 = _2737.x;\n    bool _2747 = _2744 < _2395.fa_shadow_rect[ci].x;\n    bool _2756;\n    if (!_2747)\n    {\n        _2756 = _2744 > _2395.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2756 = _2747;\n    }\n    bool _2765;\n    if (!_2756)\n    {\n        _2765 = _2737.y < _2395.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2765 = _2756;\n    }\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2737.y > _2395.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2781;\n    if (!_2774)\n    {\n        _2781 = _2737.z > 1.0;\n    }\n    else\n    {\n        _2781 = _2774;\n    }\n    if (_2781)\n    {\n        return -1.0;\n    }\n    float _2789;\n    if (_2395.fa_shadow_bias.x > 0.0)\n    {\n        _2789 = _2395.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2789 = 1.5 * _2395.fa_shadow_info[ci].x;\n    }\n    float2 param = _2737.xy;\n    float4 param_1 = _2395.fa_shadow_rect[ci];\n    float param_2 = _2737.z - ((_2789 * (1.0 + (0.5 * _2707))) / _2688);\n    float param_3 = _2395.fa_shadow_info[ci].x;\n    float param_4 = _2688;\n    float param_5 = _2688 * 0.25;\n    float param_6 = ((_2395.fa_shadow_info[ci].x * fast::min(_2707, 3.0)) * 0.5) / _2688;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2395.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2395.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, gl_FragCoord, fa_shadow_smp, _2395, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _663, sampler fa_shadow_smp, constant fa_shadows& _2395, texture2d<float> fa_shadow_tex)\n{\n    if (_663.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3167 = int(_2395.fa_shadow_cfg.x + 0.5);\n    if (_3167 < 1)\n    {\n        return 1.0;\n    }\n    float _3182 = dot(world - _2395.fa_shadow_eye.xyz, _2395.fa_shadow_fwd.xyz);\n    int param = _3167 - 1;\n    if (_3182 > fa_shadow_split_at(param, _2395))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3194 = _3167 > 1;\n    bool _3201;\n    if (_3194)\n    {\n        _3201 = _3182 > _2395.fa_shadow_split.x;\n    }\n    else\n    {\n        _3201 = _3194;\n    }\n    if (_3201)\n    {\n        ci = 1;\n    }\n    bool _3205 = _3167 > 2;\n    bool _3212;\n    if (_3205)\n    {\n        _3212 = _3182 > _2395.fa_shadow_split.y;\n    }\n    else\n    {\n        _3212 = _3205;\n    }\n    if (_3212)\n    {\n        ci = 2;\n    }\n    bool _3216 = _3167 > 3;\n    bool _3223;\n    if (_3216)\n    {\n        _3223 = _3182 > _2395.fa_shadow_split.z;\n    }\n    else\n    {\n        _3223 = _3216;\n    }\n    if (_3223)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3234 = min(_3167, 4);\n    float _3275;\n    for (int c = ci; c < _3234; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3254 = fa_shadow_cascade(param_1, param_2, param_3, param_4, gl_FragCoord, fa_shadow_smp, _2395, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3254;\n            break;\n        }\n        if (_3254 < 0.0)\n        {\n            continue;\n        }\n        s = _3254;\n        ci = c;\n        if (_2395.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3275 = fa_shadow_split_at(param_5, _2395);\n            }\n            else\n            {\n                _3275 = _2395.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3294 = _2395.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2395) - _3275, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3182 - (fa_shadow_split_at(param_7, _2395) - _3294)) / _3294, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3326;\n        if ((ci + 1) < _3167)\n        {\n            _3326 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3326 = 1.0;\n        }\n        s = mix(s, _3326, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _663, sampler fa_shadow_smp, constant fa_shadows& _2395, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3434 = _663.fa_ct_b.y > 0.5;\n    bool _3440;\n    if (_3434)\n    {\n        _3440 = _663.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3440 = _3434;\n    }\n    if (_3440)\n    {\n        float _3454 = dot(_663.fa_ct_fwd.xyz, fa_world_pos) + _663.fa_ct_fwd.w;\n        float4 _3462 = float4(fa_world_pos, 1.0);\n        float _3468 = dot(_663.fa_ct_vpw, _3462);\n        if (_3468 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3487 = float2(dot(_663.fa_ct_vpx, _3462), dot(_663.fa_ct_vpy, _3462)) / float2(_3468);\n            float _3492 = (_3487.x * 0.5) + 0.5;\n            float _3496;\n            if (_663.fa_ct_a.y > 0.5)\n            {\n                _3496 = (_3487.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3496 = 0.5 - (_3487.y * 0.5);\n            }\n            bool _3512 = _3492 >= 0.0;\n            bool _3518;\n            if (_3512)\n            {\n                _3518 = _3492 < 1.0;\n            }\n            else\n            {\n                _3518 = _3512;\n            }\n            bool _3524;\n            if (_3518)\n            {\n                _3524 = _3496 >= 0.0;\n            }\n            else\n            {\n                _3524 = _3518;\n            }\n            bool _3530;\n            if (_3524)\n            {\n                _3530 = _3496 < 1.0;\n            }\n            else\n            {\n                _3530 = _3524;\n            }\n            if (_3530)\n            {\n                float4 _3555 = fa_screen_tex.read(uint2(clamp(int2(float2(_3492, _3496) * _663.fa_ct_a.zw), int2(0), int2(_663.fa_ct_a.zw) - int2(1))), 0);\n                bool _3558 = _3555.w > 0.5;\n                bool _3574;\n                if (_3558)\n                {\n                    _3574 = abs(_3454 - _3555.x) <= (((0.00200000009499490261077880859375 * _3454) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3574 = _3558;\n                }\n                if (_3574)\n                {\n                    rt_hit = true;\n                    rt_vis = _3555.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3581 = !rt_hit;\n    bool _3588;\n    if (!_3581)\n    {\n        _3588 = _663.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3588 = _3581;\n    }\n    if (_3588)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, gl_FragCoord, _663, fa_shadow_smp, _2395, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3604;\n        if (_663.fa_ct_b.z > 0.5)\n        {\n            _3604 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3604 = rt_vis;\n        }\n        return _3604;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3627 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3630 = _3627.w > 0.5;\n    bool _3640;\n    if (_3630)\n    {\n        _3640 = abs(d - _3627.x) <= tol;\n    }\n    else\n    {\n        _3640 = _3630;\n    }\n    if (_3640)\n    {\n        best = fast::min(best, mod(floor(_3627.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2395, texture2d<float> fa_shadow_tex)\n{\n    bool _2847 = _663.fa_pbr.z < 0.5;\n    bool _2854;\n    if (!_2847)\n    {\n        _2854 = _2395.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2854 = _2847;\n    }\n    if (_2854)\n    {\n        return 1.0;\n    }\n    int param = (int(_2395.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2867 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2868 = _2867.x;\n    if (_2868 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2877 = int(_2868 + 0.5);\n    int param_1 = _2877;\n    float4 _2881 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2877 + 1;\n    float4 _2886 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2889 = _2881.y;\n    if (_2889 > 0.0)\n    {\n        float _2906 = 1.0 - smoothstep(0.75 * _2889, _2889, length(world - _2395.fa_shadow_eye.xyz));\n        fade = _2906;\n        if (_2906 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2881.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2930 = (_2877 + 2) + (face * 6);\n    int param_4 = _2930;\n    int param_5 = _2930 + 1;\n    int param_6 = _2930 + 3;\n    float4 _2944 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2930 + 4;\n    float4 _2949 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2930 + 5;\n    float4 _2954 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2966 = _2954.x * fast::max(dot(_2944, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2971 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2994 = fast::clamp(dot(n, _2944.xyz), -1.0, 1.0);\n    float _3013 = fast::min(sqrt(1.0 - (_2994 * _2994)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2944, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3016 = _2886.y;\n    float _3018;\n    if (_3016 > 0.0)\n    {\n        _3018 = _3016;\n    }\n    else\n    {\n        _3018 = 1.5 * _2966;\n    }\n    float4 _3038 = float4(world + (n * (_3018 * sqrt(1.0 - (_2971 * _2971)))), 1.0);\n    float _3042 = dot(_2944, _3038);\n    float _3045 = _2954.y;\n    if (_3042 < _3045)\n    {\n        return 1.0;\n    }\n    float2 _3060 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3038), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3038)) / float2(_3042);\n    float _3062 = _3060.x;\n    bool _3065 = _3062 < _2949.x;\n    bool _3074;\n    if (!_3065)\n    {\n        _3074 = _3062 > _2949.z;\n    }\n    else\n    {\n        _3074 = _3065;\n    }\n    bool _3083;\n    if (!_3074)\n    {\n        _3083 = _3060.y < _2949.y;\n    }\n    else\n    {\n        _3083 = _3074;\n    }\n    bool _3092;\n    if (!_3083)\n    {\n        _3092 = _3060.y > _2949.w;\n    }\n    else\n    {\n        _3092 = _3083;\n    }\n    if (_3092)\n    {\n        return 1.0;\n    }\n    float _3098 = _2886.x;\n    float _3100;\n    if (_3098 > 0.0)\n    {\n        _3100 = _3098;\n    }\n    else\n    {\n        _3100 = 1.5 * _2966;\n    }\n    float2 param_9 = _3060;\n    float4 param_10 = _2949;\n    float param_11 = _3042 - (_3100 * (1.0 + (0.5 * _3013)));\n    float param_12 = _2966;\n    float param_13 = 1.0;\n    float param_14 = _2954.z * 0.25;\n    float param_15 = (_2966 * fast::min(_3013, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3045, _2954.z);\n    int param_17 = int(_2881.z + 0.5);\n    float param_18 = _2881.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, gl_FragCoord, fa_shadow_smp, _2395, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2395, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3660 = _663.fa_ct_b.w > 0.5;\n    bool _3666;\n    if (_3660)\n    {\n        _3666 = _663.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3666 = _3660;\n    }\n    bool _3672;\n    if (_3666)\n    {\n        _3672 = _2395.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3672 = _3666;\n    }\n    if (_3672)\n    {\n        int param = (int(_2395.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3684 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3685 = _3684.z;\n        if (_3685 > 0.5)\n        {\n            traced = true;\n            float _3698 = dot(_663.fa_ct_fwd.xyz, world) + _663.fa_ct_fwd.w;\n            float _3704 = ((0.00200000009499490261077880859375 * _3698) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3710 = float4(world, 1.0);\n            float _3715 = dot(_663.fa_ct_vpw, _3710);\n            if (_3715 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3732 = float2(dot(_663.fa_ct_vpx, _3710), dot(_663.fa_ct_vpy, _3710)) / float2(_3715);\n                float _3737 = (_3732.x * 0.5) + 0.5;\n                float _3741;\n                if (_663.fa_ct_a.y > 0.5)\n                {\n                    _3741 = (_3732.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3741 = 0.5 - (_3732.y * 0.5);\n                }\n                bool _3757 = _3737 >= 0.0;\n                bool _3763;\n                if (_3757)\n                {\n                    _3763 = _3737 < 1.0;\n                }\n                else\n                {\n                    _3763 = _3757;\n                }\n                bool _3769;\n                if (_3763)\n                {\n                    _3769 = _3741 >= 0.0;\n                }\n                else\n                {\n                    _3769 = _3763;\n                }\n                bool _3775;\n                if (_3769)\n                {\n                    _3775 = _3741 < 1.0;\n                }\n                else\n                {\n                    _3775 = _3769;\n                }\n                if (_3775)\n                {\n                    int2 _3782 = int2(_663.fa_ct_a.zw);\n                    int2 _3793 = clamp(int2(float2(_3737, _3741) * _663.fa_ct_a.zw), int2(0), _3782 - int2(1));\n                    float _3797;\n                    if (_3685 < 1.5)\n                    {\n                        _3797 = 1.0;\n                    }\n                    else\n                    {\n                        _3797 = (_3685 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3812 = fa_screen_tex.read(uint2(_3793), 0);\n                    bool _3815 = _3812.w > 0.5;\n                    bool _3825;\n                    if (_3815)\n                    {\n                        _3825 = abs(_3698 - _3812.x) <= _3704;\n                    }\n                    else\n                    {\n                        _3825 = _3815;\n                    }\n                    if (_3825)\n                    {\n                        best = mod(floor(_3812.z / _3797), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3793 + int2(-1);\n                        int2 param_2 = _3782;\n                        float param_3 = _3698;\n                        float param_4 = _3704;\n                        float param_5 = _3797;\n                        float param_6 = best;\n                        float _3851 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3851;\n                        int2 param_7 = _3793 + int2(0, -1);\n                        int2 param_8 = _3782;\n                        float param_9 = _3698;\n                        float param_10 = _3704;\n                        float param_11 = _3797;\n                        float param_12 = _3851;\n                        float _3866 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3866;\n                        int2 param_13 = _3793 + int2(1, -1);\n                        int2 param_14 = _3782;\n                        float param_15 = _3698;\n                        float param_16 = _3704;\n                        float param_17 = _3797;\n                        float param_18 = _3866;\n                        float _3881 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3881;\n                        int2 param_19 = _3793 + int2(-1, 0);\n                        int2 param_20 = _3782;\n                        float param_21 = _3698;\n                        float param_22 = _3704;\n                        float param_23 = _3797;\n                        float param_24 = _3881;\n                        float _3896 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3896;\n                        int2 param_25 = _3793 + int2(1, 0);\n                        int2 param_26 = _3782;\n                        float param_27 = _3698;\n                        float param_28 = _3704;\n                        float param_29 = _3797;\n                        float param_30 = _3896;\n                        float _3911 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3911;\n                        int2 param_31 = _3793 + int2(-1, 1);\n                        int2 param_32 = _3782;\n                        float param_33 = _3698;\n                        float param_34 = _3704;\n                        float param_35 = _3797;\n                        float param_36 = _3911;\n                        float _3926 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3926;\n                        int2 param_37 = _3793 + int2(0, 1);\n                        int2 param_38 = _3782;\n                        float param_39 = _3698;\n                        float param_40 = _3704;\n                        float param_41 = _3797;\n                        float param_42 = _3926;\n                        float _3941 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3941;\n                        int2 param_43 = _3793 + int2(1);\n                        int2 param_44 = _3782;\n                        float param_45 = _3698;\n                        float param_46 = _3704;\n                        float param_47 = _3797;\n                        float param_48 = _3941;\n                        float _3956 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3956;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3959 = !traced;\n    bool _3966;\n    if (!_3959)\n    {\n        _3966 = _663.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3966 = _3959;\n    }\n    if (_3966)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, gl_FragCoord, _663, fa_light_tex, fa_shadow_smp, _2395, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2395, texture2d<float> fa_screen_tex)\n{\n    bool _6118 = _663.fa_ct_a.x < 0.5;\n    bool _6125;\n    if (!_6118)\n    {\n        _6125 = _2395.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6125 = _6118;\n    }\n    if (_6125)\n    {\n        return 1.0;\n    }\n    int param = (int(_2395.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6138 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6139 = _6138.y;\n    float len = _6139;\n    if (_6139 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6151 = length(world - _663.fa_camera_pos.xyz);\n    float _6160 = 1.0 - smoothstep(0.5 * _663.fa_ct_b.x, _663.fa_ct_b.x, _6151);\n    if (_6160 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6166 = len;\n    float _6169 = fast::min(_6166, 0.89999997615814208984375 * dist);\n    len = _6169;\n    float _6174 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6151);\n    float _6179 = _6174 + (0.5 * _6169);\n    float3 _6185 = world + (gn * _6174);\n    float _6187 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _6248;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6202 = (float(k) + _6187) * 0.083333335816860198974609375;\n        float3 _6210 = _6185 + (l * (_6202 * len));\n        float4 _6216 = float4(_6210, 1.0);\n        float _6221 = dot(_663.fa_ct_vpw, _6216);\n        if (_6221 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6239 = float2(dot(_663.fa_ct_vpx, _6216), dot(_663.fa_ct_vpy, _6216)) / float2(_6221);\n        float _6243 = _6239.x * 0.5;\n        float _6244 = _6243 + 0.5;\n        if (_663.fa_ct_a.y > 0.5)\n        {\n            _6248 = (_6239.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6248 = 0.5 - (_6239.y * 0.5);\n        }\n        bool _6264 = _6244 < 0.0;\n        bool _6271;\n        if (!_6264)\n        {\n            _6271 = _6244 >= 1.0;\n        }\n        else\n        {\n            _6271 = _6264;\n        }\n        bool _6278;\n        if (!_6271)\n        {\n            _6278 = _6248 < 0.0;\n        }\n        else\n        {\n            _6278 = _6271;\n        }\n        bool _6285;\n        if (!_6278)\n        {\n            _6285 = _6248 >= 1.0;\n        }\n        else\n        {\n            _6285 = _6278;\n        }\n        if (_6285)\n        {\n            break;\n        }\n        float4 _6309 = fa_screen_tex.read(uint2(clamp(int2(float2(_6244, _6248) * _663.fa_ct_a.zw), int2(0), int2(_663.fa_ct_a.zw) - int2(1))), 0);\n        if (_6309.w < 0.5)\n        {\n            continue;\n        }\n        float _6327 = (dot(_663.fa_ct_fwd.xyz, _6210) + _663.fa_ct_fwd.w) - _6309.x;\n        if ((_6327 > _6174) && (_6327 < _6179))\n        {\n            occ = fast::max(occ, (1.0 - (_6202 * _6202)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6244, 0.5 - _6243), fast::min(_6248, 1.0 - _6248))));\n        }\n    }\n    return 1.0 - (occ * _6160);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, constant fa_shadows& _2395, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6989 = fa_baked_keep(param, _663, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6989 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _663, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7015 = fa_light_sample_n(param_2, param_3, param_4, _663, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _10976 = _7015.color;\n    float _10977 = _7015.attenuation;\n    float _10978 = _7015.shadow;\n    bool _7018 = _7015.type == 0;\n    if (_7018 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7015.direction;\n        float _7029 = fa_shadow_factor(param_5, param_6, fa_rt_slope, gl_FragCoord, _663, fa_shadow_smp, _2395, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _10978 = _7029;\n        _10976 *= _7029;\n    }\n    else\n    {\n        bool _7040 = _7015.type != 0;\n        bool _7046;\n        if (_7040)\n        {\n            _7046 = _10977 > 0.0;\n        }\n        else\n        {\n            _7046 = _7040;\n        }\n        if (_7046)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _663);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7015.direction;\n            float _7065 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, gl_FragCoord, _663, fa_light_tex, fa_shadow_smp, _2395, fa_shadow_tex, fa_screen_tex);\n            _10978 = _7065;\n            _10976 *= _7065;\n        }\n    }\n    bool _7075 = _663.fa_ct_a.x > 0.5;\n    bool _7081;\n    if (_7075)\n    {\n        _7081 = _10977 > 0.0;\n    }\n    else\n    {\n        _7081 = _7075;\n    }\n    if (_7081)\n    {\n        float _7088;\n        if (_7018)\n        {\n            _7088 = 1000000000.0;\n        }\n        else\n        {\n            _7088 = _7015._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7015.direction;\n        float param_18 = _7088;\n        float _7106 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, gl_FragCoord, _663, fa_light_tex, fa_shadow_smp, _2395, fa_screen_tex);\n        _10978 *= _7106;\n        _10976 *= _7106;\n    }\n    float _7119 = _10977;\n    float _7120 = _7119 * _6989;\n    _10977 = _7120;\n    float3 _7124 = _10976;\n    float3 _7125 = _7124 * _6989;\n    _10976 = _7125;\n    return LightSample{ _7015.direction, _7125, _7120, _10978, _7015._distance, _7015.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7159 = v - (n * dot(v, n));\n    float3 t = _7159;\n    float _7163 = dot(_7159, _7159);\n    float l2 = _7163;\n    if (_7163 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7173;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7173 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7173 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7173;\n        l2 = dot(_7173, _7173);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7560;\n    if ((j == 0) || (j == 7))\n    {\n        _7560 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7570;\n        if ((j == 3) || (j == 4))\n        {\n            _7570 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7570 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7560 = _7570;\n    }\n    float _7591;\n    if ((j == 1) || (j == 2))\n    {\n        _7591 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7600;\n        if ((j == 5) || (j == 6))\n        {\n            _7600 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7600 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7591 = _7600;\n    }\n    return (pc + (ex * _7560)) + (ey * _7591);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7208 = dot(a, a);\n    float _7212 = dot(b, b);\n    if ((_7208 < 1.0000000195414813782625560981111e-24) || (_7212 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7226 = a * rsqrt(_7208);\n    float3 _7231 = b * rsqrt(_7212);\n    float _7235 = dot(_7226, _7231);\n    float _7238 = abs(_7235);\n    float g = (((((((((((0.0416471660137176513671875 * _7238) - 0.1924748718738555908203125) * _7238) + 0.4179156124591827392578125) * _7238) - 0.616057217121124267578125) * _7238) + 0.777722418308258056640625) * _7238) - 0.999542415142059326171875) * _7238) + 1.570791721343994140625;\n    if (_7235 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7235 * _7235), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7226, _7231) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7295 = a.z > 0.0;\n    bool _7299 = b.z > 0.0;\n    if (_7295 && _7299)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7295 != _7299)\n        {\n            float3 _7334 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7334.z = 0.0;\n            if (_7295)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7334;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7334;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7334;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7334;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7383 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7409 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7435 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7461 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7383;\n    float3 param_1 = _7409;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7409;\n    float3 param_7 = _7435;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7435;\n    float3 param_13 = _7461;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7461;\n    float3 param_19 = _7383;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7629 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7647;\n    for (int k = 0; k < (2 * _7629); k++)\n    {\n        bool _7644 = k >= _7629;\n        if (_7644)\n        {\n            _7647 = k - _7629;\n        }\n        else\n        {\n            _7647 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7629 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7693 = 2 * _7647;\n            int param_4 = _7693 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7693 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7693 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7644));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7741 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7644)\n        {\n            float2 _11246 = sum;\n            _11246.y = _11246.y + _7741;\n            sum = _11246;\n        }\n        else\n        {\n            float2 _11249 = sum;\n            _11249.x = _11249.x + _7741;\n            sum = _11249;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7765 = fa_light_base(param, _663);\n    int param_1 = _7765;\n    int param_2 = _7765 + 1;\n    int param_3 = _7765 + 2;\n    int param_4 = _7765 + 4;\n    float4 _7787 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7765 + 5;\n    float4 _7792 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7765 + 6;\n    float4 _7797 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7798 = _7797.w;\n    float3 _7803 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7805 = _7798 < 1.5;\n    bool _7812;\n    if (_7805)\n    {\n        _7812 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7803) >= 0.0;\n    }\n    else\n    {\n        _7812 = _7805;\n    }\n    if (_7812)\n    {\n        return float3(0.0);\n    }\n    bool _7821 = (_7798 > 0.5) && _7805;\n    float _7825 = _7821 ? 1.0539000034332275390625 : 1.0;\n    float3 _7828 = _7787.xyz;\n    float _7830 = _7787.w;\n    float3 _7836 = _7792.xyz;\n    float _7838 = _7792.w;\n    float3 up = _7836 * (_7838 * _7825);\n    float _7844;\n    if (_7821)\n    {\n        _7844 = (3.1415927410125732421875 * _7830) * _7830;\n    }\n    else\n    {\n        _7844 = (4.0 * _7830) * _7838;\n    }\n    if (_7798 > 1.5)\n    {\n        float3 _7870 = cross(_7828, -_7803);\n        float3 perp = _7870;\n        float _7874 = dot(_7870, _7870);\n        float3 _7877;\n        if (_7874 > 1.0000000133514319600180897396058e-10)\n        {\n            _7877 = perp * rsqrt(_7874);\n        }\n        else\n        {\n            _7877 = _7836;\n        }\n        perp = _7877;\n        up = _7877 * _7838;\n    }\n    float _7898 = fast::max(_7844, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7908 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7908;\n    float3 param_10 = n;\n    float3 param_11 = _7803;\n    float3 param_12 = _7908;\n    float3 param_13 = n;\n    float3 param_14 = _7828 * (_7830 * _7825);\n    float3 param_15 = _7908;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7939 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _7939;\n    float2 param_21 = _7939 + float2(64.0, 0.0);\n    float4 _7949 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7798;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7961 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7961.x) + (((f0 * _7949.x) + ((float3(f90) - f0) * _7949.y)) * _7961.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7803, _7803)) + _7898) / _7898) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _663) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5729 = 1.0 / alpha;\n    return ((2.0 + _5729) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5729)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5764 = fast::max(dot(L.nc, l), 0.0);\n    float _5770 = fast::max(dot(L.nc, h), 0.0);\n    float _5779 = ((_5770 * _5770) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5779) * _5779)) * (0.5 / fast::max(mix((2.0 * _5764) * L.coat_ndv, _5764 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5764)) * _5764;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _663, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7998;\n    if (bool(L.sheen_on))\n    {\n        _7998 = L.sheen_scale;\n    }\n    else\n    {\n        _7998 = 1.0;\n    }\n    float3 result = base * (L.keep * _7998);\n    float3 _8011 = fast::normalize(l + v);\n    int param = li;\n    float3 _8022 = fa_light_rgb(param, _663, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8031 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _8011), 0.0);\n        float param_3 = _8031;\n        float param_4 = ndv;\n        result += ((L.sheen * _8022) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8031)) * _8031) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8011;\n        float param_8 = fast::max(dot(v, _8011), 0.0);\n        result += (_8022 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5632 = tdh / at;\n    float _5636 = bdh / ab;\n    float _5648 = ((_5632 * _5632) + (_5636 * _5636)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5648) * _5648);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5832 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5836 = fast::max(_5832 * 0.25, 1.0);\n    float _5858 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5862 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5858) * powr(sqrt(fast::max(1.0 - (_5858 * _5858), 0.0)), _5832)) * (_5832 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5862) * powr(sqrt(fast::max(1.0 - (_5862 * _5862), 0.0)), _5836)) * (_5836 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5909 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5922 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5988 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5988) * _5988);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5922 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5909);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5922;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5922 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5909, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5909));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4894 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4897 = _4894.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4897 * _4897, exp2((-9.27999973297119140625) * ndv)) * _4897) + _4894.y)) + _4894.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4325 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4332 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4339 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4345 = dot(bx.xyz, d);\n    float _4349 = dot(by.xyz, d);\n    float _4353 = dot(bz.xyz, d);\n    float _4359;\n    if (_4345 > 9.9999999747524270787835121154785e-07)\n    {\n        _4359 = (1.0 - _4325) / _4345;\n    }\n    else\n    {\n        float _4373;\n        if (_4345 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4373 = ((-1.0) - _4325) / _4345;\n        }\n        else\n        {\n            _4373 = 1000000015047466219876688855040.0;\n        }\n        _4359 = _4373;\n    }\n    float tx = _4359;\n    float _4390;\n    if (_4349 > 9.9999999747524270787835121154785e-07)\n    {\n        _4390 = (1.0 - _4332) / _4349;\n    }\n    else\n    {\n        float _4403;\n        if (_4349 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4403 = ((-1.0) - _4332) / _4349;\n        }\n        else\n        {\n            _4403 = 1000000015047466219876688855040.0;\n        }\n        _4390 = _4403;\n    }\n    float ty = _4390;\n    float _4419;\n    if (_4353 > 9.9999999747524270787835121154785e-07)\n    {\n        _4419 = (1.0 - _4339) / _4353;\n    }\n    else\n    {\n        float _4432;\n        if (_4353 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4432 = ((-1.0) - _4339) / _4353;\n        }\n        else\n        {\n            _4432 = 1000000015047466219876688855040.0;\n        }\n        _4419 = _4432;\n    }\n    float _4444 = tx;\n    float _4447 = (_4444 > 0.0) ? _4444 : 1000000015047466219876688855040.0;\n    tx = _4447;\n    float _4448 = ty;\n    float _4451 = (_4448 > 0.0) ? _4448 : 1000000015047466219876688855040.0;\n    ty = _4451;\n    float _4461 = fast::min(_4447, fast::min(_4451, (_4419 > 0.0) ? _4419 : 1000000015047466219876688855040.0));\n    if (_4461 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4477 = (fa_world_pos + (d * _4461)) - posw.xyz;\n    float3 _4482;\n    if (dot(_4477, _4477) > 1.0000000133514319600180897396058e-10)\n    {\n        _4482 = fast::normalize(_4477);\n    }\n    else\n    {\n        _4482 = d;\n    }\n    return _4482;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4157;\n    if (lv == 0)\n    {\n        _4157 = 0.0;\n    }\n    else\n    {\n        _4157 = res + 2.0;\n    }\n    float _4167;\n    if (lv == 0)\n    {\n        _4167 = 0.0;\n    }\n    else\n    {\n        _4167 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4157, _4167)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4213;\n    if (res > 64.5)\n    {\n        _4213 = 5.0;\n    }\n    else\n    {\n        _4213 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4228 = fast::clamp(rough, 0.0, 1.0) * (_4213 - 1.0);\n    int _4235 = int(fast::min(floor(_4228), _4213 - 2.0));\n    float _4240 = _4228 - float(_4235);\n    float3 param = d;\n    float2 _4244 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4235;\n    float2 param_4 = _4244;\n    float3 _4254 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4240 < 0.00200000009499490261077880859375)\n    {\n        return _4254;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4235 + 1;\n    float2 param_8 = _4244;\n    return mix(_4254, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4240));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _663, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4508 = (1.0 - _663.fa_rpa_tile.w) - _663.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4512 = _4508 > 0.0005000000237487256526947021484375;\n    bool _4519;\n    if (_4512)\n    {\n        _4519 = _663.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4519 = _4512;\n    }\n    if (_4519)\n    {\n        float _4525 = rough * rough;\n        float _4556 = 0.60000002384185791015625 * _4525;\n        outc = mix(mix(_663.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_663.fa_env_horizon.xyz, _663.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4525)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4556, 0.0500000007450580596923828125 + _4556, d.y))), ((_663.fa_env_sky.xyz + _663.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4525 * 0.60000002384185791015625)) * _4508;\n    }\n    float4 _4620;\n    float4 _4641;\n    float4 _4655;\n    float4 _4669;\n    float4 _4683;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _663.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4508;\n        bool _4610;\n        if (_4512)\n        {\n            _4610 = _663.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4610 = _4512;\n        }\n        bool run = _4610;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4620 = _663.fa_rpa_tile;\n            }\n            else\n            {\n                _4620 = _663.fa_rpb_tile;\n            }\n            origin = _4620.xy;\n            res = _4620.z;\n            wgt = _4620.w;\n            run = _4620.w > 0.0;\n            if (t == 1)\n            {\n                _4641 = _663.fa_rpa_pos;\n            }\n            else\n            {\n                _4641 = _663.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4655 = _663.fa_rpa_bx;\n            }\n            else\n            {\n                _4655 = _663.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4669 = _663.fa_rpa_by;\n            }\n            else\n            {\n                _4669 = _663.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4683 = _663.fa_rpa_bz;\n            }\n            else\n            {\n                _4683 = _663.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4641;\n                float4 param_2 = _4655;\n                float4 param_3 = _4669;\n                float4 param_4 = _4683;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_663);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _663, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5452 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5452, _5452) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5452), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5480;\n            if (L.aniso >= 0.0)\n            {\n                _5480 = L.b;\n            }\n            else\n            {\n                _5480 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5480, v), _5480), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5511 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5511.x) + (float3(L.f90) * _5511.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5581 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5581.x) + _5581.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _663, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _663)\n{\n    return fast::max(floor(_663.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _663)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _663).y;\n    }\n    return float2(_663.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _663, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6431 = fa_xm_size(param, _663);\n    int param_1 = k;\n    float2 _6435 = fa_xm_origin(param_1, _663);\n    float2 _6441 = (uv * _6431) - float2(0.5);\n    float2 _6444 = fract(_6441);\n    float2 _6447 = floor(_6441);\n    float2 param_2 = _6431;\n    float2 param_3 = _6435;\n    float2 param_4 = _6447;\n    float2 param_5 = _6431;\n    float2 param_6 = _6435;\n    float2 param_7 = _6447 + float2(1.0, 0.0);\n    float2 param_8 = _6431;\n    float2 param_9 = _6435;\n    float2 param_10 = _6447 + float2(0.0, 1.0);\n    float2 param_11 = _6431;\n    float2 param_12 = _6435;\n    float2 param_13 = _6447 + float2(1.0);\n    float3 _6489 = float3(_6444.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6489), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6489), float3(_6444.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _663, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6508 = fast::max(_663.fa_tr_b.w - 1.0, 0.0);\n    float _6512 = fast::clamp(lod, 0.0, _6508);\n    int _6516 = int(floor(_6512));\n    int param = _6516;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _663, fa_shadow_smp, fa_screen_tex);\n    float _6526 = float(_6516);\n    float _6527 = _6512 - _6526;\n    bool _6529 = _6527 > 0.001000000047497451305389404296875;\n    bool _6536;\n    if (_6529)\n    {\n        _6536 = _6526 < _6508;\n    }\n    else\n    {\n        _6536 = _6529;\n    }\n    if (_6536)\n    {\n        int param_2 = _6516 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _663, fa_shadow_smp, fa_screen_tex), float3(_6527));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _663, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6562 = fa_env_brdf(param, param_1);\n    float3 _6586 = ((float3(1.0) - fast::clamp((f0 * _6562.x) + (float3(f90) * _6562.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6586;\n    float _6592 = fast::max(s.thickness, 0.0);\n    bool _6597 = _6592 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6597)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6592);\n    }\n    bool _6622 = _663.fa_tr_a.w > 1.5;\n    bool _6628;\n    if (_6622)\n    {\n        _6628 = _663.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6628 = _6622;\n    }\n    bool _6635;\n    if (!_6628)\n    {\n        _6635 = _663.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6635 = _6628;\n    }\n    if (_6635)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6650 = float4(fa_world_pos, 1.0);\n    float _6655 = dot(_663.fa_ct_vpw, _6650);\n    float2 uv0 = float2(0.5);\n    if (_6655 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6673 = float2(dot(_663.fa_ct_vpx, _6650), dot(_663.fa_ct_vpy, _6650)) / float2(_6655);\n        float _6681;\n        if (_663.fa_ct_a.y > 0.5)\n        {\n            _6681 = (_6673.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6681 = 0.5 - (_6673.y * 0.5);\n        }\n        uv0 = float2((_6673.x * 0.5) + 0.5, _6681);\n    }\n    if (_663.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6702 = fa_xm_size(param_2, _663);\n        float2 _6710 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6702);\n        if (fa_screen_tex.read(uint2(int2(_6710)), 0).w > 0.5)\n        {\n            int _6730 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6753 = abs(dx) > _6730;\n                    bool _6761;\n                    if (!_6753)\n                    {\n                        _6761 = abs(dy) > _6730;\n                    }\n                    else\n                    {\n                        _6761 = _6753;\n                    }\n                    if (_6761)\n                    {\n                        continue;\n                    }\n                    float4 _6782 = fa_screen_tex.read(uint2(int2(fast::clamp(_6710 + float2(float(dx), float(dy)), float2(0.0), _6702 - float2(1.0)))), 0);\n                    if (_6782.w > 0.5)\n                    {\n                        acc += _6782.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6586 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6597)\n    {\n        float4 _6830 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6592), 1.0);\n        float _6835 = dot(_663.fa_ct_vpw, _6830);\n        uv = float2(0.5);\n        if (_6835 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6852 = float2(dot(_663.fa_ct_vpx, _6830), dot(_663.fa_ct_vpy, _6830)) / float2(_6835);\n            float _6860;\n            if (_663.fa_ct_a.y > 0.5)\n            {\n                _6860 = (_6852.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6860 = 0.5 - (_6852.y * 0.5);\n            }\n            uv = float2((_6852.x * 0.5) + 0.5, _6860);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_663.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _663, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2395)\n{\n    if (_2395.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3354 = int(_2395.fa_shadow_cfg.x + 0.5);\n    float _3364 = dot(world - _2395.fa_shadow_eye.xyz, _2395.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3369 = _3354 > 0;\n    bool _3378;\n    if (_3369)\n    {\n        int param = _3354 - 1;\n        _3378 = _3364 <= fa_shadow_split_at(param, _2395);\n    }\n    else\n    {\n        _3378 = _3369;\n    }\n    if (_3378)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3384 = _3354 > 1;\n        bool _3391;\n        if (_3384)\n        {\n            _3391 = _3364 > _2395.fa_shadow_split.x;\n        }\n        else\n        {\n            _3391 = _3384;\n        }\n        if (_3391)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3397 = _3354 > 2;\n        bool _3404;\n        if (_3397)\n        {\n            _3404 = _3364 > _2395.fa_shadow_split.y;\n        }\n        else\n        {\n            _3404 = _3397;\n        }\n        if (_3404)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3410 = _3354 > 3;\n        bool _3417;\n        if (_3410)\n        {\n            _3417 = _3364 > _2395.fa_shadow_split.z;\n        }\n        else\n        {\n            _3417 = _3410;\n        }\n        if (_3417)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8178 = int2(frag) & int2(3);\n    int _8181 = _8178.x;\n    int _8184 = _8178.y;\n    int _8185 = _8184 & 1;\n    int _8198 = _8184 >> 1;\n    return (float((4 * ((2 * ((_8181 & 1) ^ _8185)) + _8185)) + ((2 * ((_8181 >> 1) ^ _8198)) + _8198)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _663)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8221 = _663.fa_retro.z > 0.5;\n    if (_8221)\n    {\n        float3 param = c;\n        float3 _8226 = fa_linear_to_srgb(param);\n        c = _8226;\n    }\n    float _8231 = exp2(_663.fa_retro.x) - 1.0;\n    float _8236;\n    if (_663.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8236 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8236 = 0.5;\n    }\n    c = floor((c * _8231) + float3(_8236)) / float3(_8231);\n    if (_8221)\n    {\n        float3 param_2 = c;\n        float3 _8262 = fa_srgb_to_linear(param_2);\n        c = _8262;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _663 [[buffer(1)]], constant fa_material& _8100 [[buffer(5)]], constant fa_shadows& _2395 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> mask [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler mask_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    fa_inst_load();\n    float3 _10497 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _10497 = -_10497;\n    }\n    float2 param = in.fa_uv;\n    float2 _9761 = fa_retro_uv(param, gl_FragCoord, _663);\n    float3 _9771 = fast::normalize(_663.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _663, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _10497, in.fa_world_tangent, _9761, in.fa_vertex_color, _9771, short(gl_FrontFacing) };\n    Surface _9779 = fa_standard_surface(param_2, _663, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10528 = _9779.albedo;\n    float _10529 = _9779.alpha;\n    float3 _10530 = _9779.normal;\n    float _10531 = _9779.metallic;\n    float _10532 = _9779.roughness;\n    float _10533 = _9779.occlusion;\n    float3 _10534 = _9779.emission;\n    float _10535 = _9779.clearcoat;\n    float _10536 = _9779.clearcoat_roughness;\n    float3 _10537 = _9779.sheen_color;\n    float _10538 = _9779.sheen_roughness;\n    float _10539 = _9779.anisotropy;\n    float _10540 = _9779.anisotropy_rotation;\n    float _10541 = _9779.specular;\n    float _10542 = _9779.ior;\n    float3 _10543 = _9779.specular_color;\n    float _10544 = _9779.transmission;\n    float _10545 = _9779.thickness;\n    float3 _10546 = _9779.attenuation_color;\n    float _10547 = _9779.attenuation_distance;\n    float _10548 = _9779.hair;\n    float _10549 = _9779.hair_shift;\n    float _10550 = _9779.hair_secondary_shift;\n    float3 _10551 = _9779.hair_secondary_color;\n    float _10552 = _9779.hair_wrap;\n    float2 _10553 = _9779.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _10497, in.fa_world_tangent, _9761, in.fa_vertex_color, _9771, short(gl_FrontFacing) };\n    Surface param_4 = _9779;\n    surface(param_3, param_4, mask, mask_smp);\n    _10528 = param_4.albedo;\n    _10529 = param_4.alpha;\n    _10530 = param_4.normal;\n    _10531 = param_4.metallic;\n    _10532 = param_4.roughness;\n    _10533 = param_4.occlusion;\n    _10534 = param_4.emission;\n    _10535 = param_4.clearcoat;\n    _10536 = param_4.clearcoat_roughness;\n    _10537 = param_4.sheen_color;\n    _10538 = param_4.sheen_roughness;\n    _10539 = param_4.anisotropy;\n    _10540 = param_4.anisotropy_rotation;\n    _10541 = param_4.specular;\n    _10542 = param_4.ior;\n    _10543 = param_4.specular_color;\n    _10544 = param_4.transmission;\n    _10545 = param_4.thickness;\n    _10546 = param_4.attenuation_color;\n    _10547 = param_4.attenuation_distance;\n    _10548 = param_4.hair;\n    _10549 = param_4.hair_shift;\n    _10550 = param_4.hair_secondary_shift;\n    _10551 = param_4.hair_secondary_color;\n    _10552 = param_4.hair_wrap;\n    _10553 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _10497;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _663, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10528 = param_7;\n    _10530 = param_8;\n    if (_663.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _10528, _10529, _10530, _10531, _10532, _10533, _10534, _10535, _10536, _10537, _10538, _10539, _10540, _10541, _10542, _10543, _10544, _10545, _10546, _10547, _10548, _10549, _10550, _10551, _10552, _10553 };\n        float3 param_10 = _10497;\n        fa_apply_weather(param_9, param_10, _663, in.fa_world_pos);\n        _10528 = param_9.albedo;\n        _10529 = param_9.alpha;\n        _10530 = param_9.normal;\n        _10531 = param_9.metallic;\n        _10532 = param_9.roughness;\n        _10533 = param_9.occlusion;\n        _10534 = param_9.emission;\n        _10535 = param_9.clearcoat;\n        _10536 = param_9.clearcoat_roughness;\n        _10537 = param_9.sheen_color;\n        _10538 = param_9.sheen_roughness;\n        _10539 = param_9.anisotropy;\n        _10540 = param_9.anisotropy_rotation;\n        _10541 = param_9.specular;\n        _10542 = param_9.ior;\n        _10543 = param_9.specular_color;\n        _10544 = param_9.transmission;\n        _10545 = param_9.thickness;\n        _10546 = param_9.attenuation_color;\n        _10547 = param_9.attenuation_distance;\n        _10548 = param_9.hair;\n        _10549 = param_9.hair_shift;\n        _10550 = param_9.hair_secondary_shift;\n        _10551 = param_9.hair_secondary_color;\n        _10552 = param_9.hair_wrap;\n        _10553 = param_9.hair_flow;\n    }\n    float param_11 = _10529;\n    float _9818 = fa_alpha_clip(param_11, _8100);\n    _10529 = _9818;\n    fa_lod_dither(gl_FragCoord, _663);\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_663.fa_emissive.w > 0.5)\n    {\n        result = _10528;\n    }\n    else\n    {\n        float3 _9837 = fast::normalize(_10530);\n        float _9844 = fast::clamp(_10531, 0.0, 1.0);\n        float _9848 = fast::clamp(_10532, 0.0500000007450580596923828125, 1.0);\n        float _9852 = _9848 * _9848;\n        float _9856 = _9852 * _9852;\n        float _9861 = fast::max(dot(_9837, _9771), 9.9999997473787516355514526367188e-05);\n        float _9867 = 1.0 - _9844;\n        float _9868 = fast::clamp(_10544, 0.0, 1.0) * _9867;\n        float3 _9877 = (_10528 * _9867) * (1.0 - _9868);\n        float3 _9884 = mix(float3(0.039999999105930328369140625), _10528, float3(_9844));\n        float3 f0 = _9884;\n        SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _10497, in.fa_world_tangent, _9761, in.fa_vertex_color, _9771, short(gl_FrontFacing) };\n        Surface param_13 = Surface{ _10528, _10529, _10530, _10531, _10532, _10533, _10534, _10535, _10536, _10537, _10538, _10539, _10540, _10541, _10542, _10543, _10544, _10545, _10546, _10547, _10548, _10549, _10550, _10551, _10552, _10553 };\n        float3 param_14 = _9837;\n        float3 param_15 = _9771;\n        float param_16 = _9844;\n        float param_17 = _9848;\n        float3 param_18 = _9884;\n        FaLayers _9900 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        float3 param_19 = _9837;\n        float3 lit = (fa_indirect_diffuse(param_19, _663, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _9877) * _10533;\n        if (_9900.on)\n        {\n            lit *= _9900.base_scale;\n        }\n        int _9922 = fa_cl_ndir + fa_cl_local;\n        float _9987;\n        for (int ln = 0; ln < _9922; ln++)\n        {\n            int param_20 = ln;\n            int _9935 = fa_cl_light(param_20, _663, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_21 = _9935;\n            if (fa_baked_keep(param_21, _663, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_22 = _9935;\n            float3 param_23 = in.fa_world_pos;\n            float3 param_24 = _10497;\n            LightSample _9951 = fa_light_shadowed(param_22, param_23, param_24, fa_rt_slope, gl_FragCoord, _663, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, _2395, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _9959 = fast::max(dot(_9837, _9951.direction), 0.0);\n            float _9965 = _9951.attenuation * _9951.shadow;\n            float3 _9970 = fast::normalize(_9951.direction + _9771);\n            float _9975 = fast::max(dot(_9837, _9970), 0.0);\n            float _9980 = fast::max(dot(_9771, _9970), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9900.on)\n                {\n                    _9987 = _9900.f90;\n                }\n                else\n                {\n                    _9987 = 1.0;\n                }\n                int param_25 = _9935;\n                float3 param_26 = in.fa_world_pos;\n                float3 param_27 = _9837;\n                float3 param_28 = _9771;\n                float3 param_29 = _9877;\n                float3 param_30 = f0;\n                float param_31 = _9987;\n                float param_32 = _9848;\n                float param_33 = _9861;\n                float param_34 = _9965;\n                float3 area = fa_area_shade(param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33, param_34, _663, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_9900.on)\n                {\n                    FaLayers param_35 = _9900;\n                    float3 param_36 = area;\n                    int param_37 = _9935;\n                    float3 param_38 = _9837;\n                    float3 param_39 = _9771;\n                    float3 param_40 = _9951.direction;\n                    float param_41 = _9861;\n                    float param_42 = _9965;\n                    area = fa_area_layers(param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, _663, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9900.on)\n                {\n                    FaLayers param_43 = _9900;\n                    float3 param_44 = _9877;\n                    float3 param_45 = f0;\n                    float3 param_46 = _9837;\n                    float3 param_47 = _9771;\n                    float3 param_48 = _9951.direction;\n                    float3 param_49 = _9970;\n                    float param_50 = _9959;\n                    float param_51 = _9861;\n                    float param_52 = _9975;\n                    float param_53 = _9980;\n                    float param_54 = _9852;\n                    float param_55 = _9856;\n                    int param_56 = _9935;\n                    lit += (fa_layers_light(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55) * ((fa_light_rgb(param_56, _663, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _9965));\n                }\n                else\n                {\n                    float _10089 = ((_9975 * _9975) * (_9856 - 1.0)) + 1.0;\n                    int param_57 = _9935;\n                    lit += (((_9877 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _9980, 5.0))) * (((_9856 / ((3.1415927410125732421875 * _10089) * _10089)) * (0.5 / fast::max(mix((2.0 * _9959) * _9861, _9959 + _9861, _9852), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9959))) * (fa_light_rgb(param_57, _663, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_9959 * _9965));\n                }\n            }\n        }\n        FaLayers param_58 = _9900;\n        float3 param_59 = _9837;\n        float3 param_60 = _9771;\n        float3 param_61 = f0;\n        float param_62 = _9848;\n        float param_63 = _10533;\n        lit += fa_layers_ibl(param_58, param_59, param_60, param_61, param_62, param_63, _663, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_9868 > 0.0)\n        {\n            float _10168;\n            if (_9900.on)\n            {\n                _10168 = _9900.f90;\n            }\n            else\n            {\n                _10168 = 1.0;\n            }\n            float _10176;\n            if (_9900.on)\n            {\n                _10176 = _9900.base_scale;\n            }\n            else\n            {\n                _10176 = 1.0;\n            }\n            Surface param_64 = Surface{ _10528, _10529, _10530, _10531, _10532, _10533, _10534, _10535, _10536, _10537, _10538, _10539, _10540, _10541, _10542, _10543, _10544, _10545, _10546, _10547, _10548, _10549, _10550, _10551, _10552, _10553 };\n            float3 param_65 = _9837;\n            float3 param_66 = _9771;\n            float param_67 = _9848;\n            float3 param_68 = f0;\n            float param_69 = _10168;\n            float param_70 = _10176;\n            float param_71 = _9868;\n            float param_72 = fa_tr_blend;\n            float3 _10200 = fa_transmitted(param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71, param_72, _663, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_72;\n            lit += _10200;\n        }\n        result = lit;\n    }\n    float3 _10207 = result;\n    float3 _10208 = _10207 + _10534;\n    result = _10208;\n    float3 param_73 = _10208;\n    float3 param_74 = in.fa_world_pos;\n    result = fa_shadow_debug(param_73, param_74, _2395);\n    bool _10217 = _663.fa_fog.w > 0.0;\n    bool _10224;\n    if (!_10217)\n    {\n        _10224 = _663.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _10224 = _10217;\n    }\n    if (_10224)\n    {\n        float3 _10233 = in.fa_world_pos - _663.fa_camera_pos.xyz;\n        float _10239 = dot(_10233, _663.fa_fog_c.xyz);\n        bool _10243 = _663.fa_fog_c.w > 0.5;\n        float _10244;\n        if (_10243)\n        {\n            _10244 = _10239;\n        }\n        else\n        {\n            _10244 = length(_10233);\n        }\n        float _10256 = _10244 - _663.fa_fog_b.x;\n        if (_10256 > 0.0)\n        {\n            float _10265 = _663.fa_fog.w * _10256;\n            float tau = _10265 * _10265;\n            if (_663.fa_fog_b.y > 0.0)\n            {\n                float _10281;\n                if (_10243)\n                {\n                    _10281 = in.fa_world_pos.y - (_663.fa_fog_c.y * _10239);\n                }\n                else\n                {\n                    _10281 = _663.fa_camera_pos.y;\n                }\n                float _10302 = mix(_10281, in.fa_world_pos.y, fast::clamp(_663.fa_fog_b.x / _10244, 0.0, 1.0));\n                float _10306 = in.fa_world_pos.y - _10302;\n                float _10311 = _10302 - _663.fa_fog_b.z;\n                float _10316 = in.fa_world_pos.y - _663.fa_fog_b.z;\n                bool _10319 = _10311 <= 0.0;\n                bool _10320 = !_10319;\n                bool _10326;\n                if (_10320)\n                {\n                    _10326 = _663.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10326 = _10319;\n                }\n                float _10327;\n                if (_10326)\n                {\n                    _10327 = _663.fa_fog_b.y;\n                }\n                else\n                {\n                    _10327 = _663.fa_fog_b.y * exp(-fast::min(_663.fa_fog_b.w * _10311, 80.0));\n                }\n                bool _10354;\n                if (_10320)\n                {\n                    _10354 = _663.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10354 = _10319;\n                }\n                float _10355;\n                if (_10354)\n                {\n                    _10355 = _663.fa_fog_b.y * _10311;\n                }\n                else\n                {\n                    _10355 = (_663.fa_fog_b.y * (1.0 - exp(-fast::min(_663.fa_fog_b.w * _10311, 80.0)))) / _663.fa_fog_b.w;\n                }\n                bool _10380 = _10316 <= 0.0;\n                bool _10387;\n                if (!_10380)\n                {\n                    _10387 = _663.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10387 = _10380;\n                }\n                float _10388;\n                if (_10387)\n                {\n                    _10388 = _663.fa_fog_b.y * _10316;\n                }\n                else\n                {\n                    _10388 = (_663.fa_fog_b.y * (1.0 - exp(-fast::min(_663.fa_fog_b.w * _10316, 80.0)))) / _663.fa_fog_b.w;\n                }\n                float _10415;\n                if (abs(_10306) < 0.001000000047497451305389404296875)\n                {\n                    _10415 = _10327;\n                }\n                else\n                {\n                    _10415 = (_10388 - _10355) / _10306;\n                }\n                tau += (_10256 * fast::max(_10415, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_663.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_10244 - _663.fa_retro_b.x) / fast::max(_663.fa_retro_b.y - _663.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _663.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10468 = 1.0 - fa_tr_blend;\n        result /= float3(_10468);\n        _10529 *= _10468;\n    }\n    if (_663.fa_retro.x > 0.0)\n    {\n        float3 param_75 = result;\n        float3 _10485 = fa_retro_depth(param_75, gl_FragCoord, _663);\n        result = _10485;\n    }\n    out.fa_frag_color = float4(result, _10529);\n    return out;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2395",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8100",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
      }
    },
    "mesh_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _162 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_162 >> 16) & 255), float((_162 >> 8) & 255), float(_162 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _328, thread uint& gl_VertexIndex)\n{\n    int _331 = int(_328.fa_skin_info.y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    float4 _340 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _350)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        float4 _402 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + int(gl_VertexIndex)) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _484 = tangent;\n    float3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _328, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _328, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _82)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _82.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _82)\n{\n    bool _90 = _82.fa_retro.x > 0.0;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        float2 _111 = float2(_82.fa_retro.x * _82.fa_retro.y, _82.fa_retro.x) * 0.5;\n        float4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        float2 _127 = (floor(((_112.xy / float2(_115)) * _111) + float2(0.5)) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _82)\n{\n    float2 _139;\n    if (_82.fa_retro.z > 0.5)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _82, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _518 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _82);\n    float3 _678 = _518.world_pos;\n    fa_world_pos = _678;\n    fa_world_normal = _518.world_normal;\n    fa_world_tangent = _518.world_tangent;\n    fa_vertex_color = _518.color;\n    float4 param_6 = _82.fa_view_proj * float4(_678, 1.0);\n    float4 _547 = fa_retro_snap(param_6, _82);\n    float2 param_7 = _518.uv;\n    float4 param_8 = _547;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _82);\n    gl_Position = _547;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _82 [[buffer(0)]], constant fa_skin& _328 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _328, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _82, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_82",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_328",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2395",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8100",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 14,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _309)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_309.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _338 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _338;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _338 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _338 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69)\n{\n    float3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * _69.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _69)\n{\n    bool _77 = _69.fa_retro.x > 0.0;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_69.fa_retro.x * _69.fa_retro.y, _69.fa_retro.x) * 0.5;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / float2(_102)) * _98) + float2(0.5)) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _69)\n{\n    float2 _126;\n    if (_69.fa_retro.z > 0.5)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _432 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _69);\n    float3 _589 = _432.world_pos;\n    fa_world_pos = _589;\n    fa_world_normal = _432.world_normal;\n    fa_world_tangent = _432.world_tangent;\n    fa_vertex_color = _432.color;\n    float4 param_6 = _69.fa_view_proj * float4(_589, 1.0);\n    float4 _461 = fa_retro_snap(param_6, _69);\n    float2 param_7 = _432.uv;\n    float4 param_8 = _461;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _69);\n    gl_Position = _461;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _69 [[buffer(0)]], constant fa_skin& _309 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _542 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _309);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _542;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _69, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "inst_name": "_69",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_309",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2395",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8100",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _328, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _456 = int(_328.fa_skin_info.y);\n    if (_456 < 0)\n    {\n        return;\n    }\n    int param = _456;\n    float4 _465 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _471 = min(int(_465.x), 64);\n    int _475 = int(_465.y);\n    int _480 = max(int(_465.z), 1);\n    int _484 = int(_465.w);\n    int _487 = _484 & 1;\n    int _488 = 1 + _487;\n    int _492 = _488 + ((_484 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _475)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _532;\n    for (int i = 0; i < _471; i++)\n    {\n        int param_1 = (_456 + 1) + (i >> 1);\n        float4 _527 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _532 = _527.xy;\n        }\n        else\n        {\n            _532 = _527.zw;\n        }\n        int _550 = ((int(_532.x) * _475) + int(gl_VertexIndex)) * _492;\n        int param_2 = _550;\n        int param_3 = _480;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _532.y);\n        if (shading)\n        {\n            if (_487 != 0)\n            {\n                int param_4 = _550 + 1;\n                int param_5 = _480;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _532.y);\n            }\n            if ((_484 & 2) != 0)\n            {\n                int param_6 = _550 + _488;\n                int param_7 = _480;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _532.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _609 = tangent;\n    float3 _611 = _609.xyz + dt;\n    tangent.x = _611.x;\n    tangent.y = _611.y;\n    tangent.z = _611.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _328, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _328, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _328)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_328.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _357 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _357;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _357 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _357 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _88)\n{\n    float3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _88.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _88)\n{\n    bool _96 = _88.fa_retro.x > 0.0;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        float2 _117 = float2(_88.fa_retro.x * _88.fa_retro.y, _88.fa_retro.x) * 0.5;\n        float4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        float2 _133 = (floor(((_118.xy / float2(_121)) * _117) + float2(0.5)) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _88)\n{\n    float2 _145;\n    if (_88.fa_retro.z > 0.5)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _88, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _88);\n    float3 _815 = _643.world_pos;\n    fa_world_pos = _815;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = _88.fa_view_proj * float4(_815, 1.0);\n    float4 _672 = fa_retro_snap(param_6, _88);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _672;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _88);\n    gl_Position = _672;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _88 [[buffer(0)]], constant fa_skin& _328 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _328, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _773 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _328);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _773;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _88, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "inst_name": "_88",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_328",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2395",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_8100",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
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
              "msl_texture_n": 7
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
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 14,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _75)\n{\n    return _75.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _75)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _75)\n{\n    bool _83 = _75.fa_retro.x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75.fa_retro.x * _75.fa_retro.y, _75.fa_retro.x) * 0.5;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / float2(_108)) * _104) + float2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _75)\n{\n    float2 _132;\n    if (_75.fa_retro.z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _75, constant fa_vel_params& _343, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now(_75);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _75);\n    float3 _613 = _362.world_pos;\n    float4 _373 = float4(_613, 1.0);\n    fa_world_pos = _613;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 param_6 = _75.fa_view_proj * _373;\n    float4 _394 = fa_retro_snap(param_6, _75);\n    float2 param_7 = _362.uv;\n    float4 param_8 = _394;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _75);\n    fa_pre_depth = -(_75.fa_light_vp * _373).z;\n    fa_pre_r0 = float3(_75.fa_light_vp[0].x, _75.fa_light_vp[1].x, _75.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75.fa_light_vp[0].y, _75.fa_light_vp[1].y, _75.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75.fa_light_vp[0].z, _75.fa_light_vp[1].z, _75.fa_light_vp[2].z);\n    gl_Position = _394;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_347)\n    {\n        float4 _454 = float4(position, 1.0);\n        fa_vel_cur = float3((_343.fa_vel_vp * _373).xyw);\n        fa_vel_prev = float3((_343.fa_vel_prev_vp * float4((_613 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _454).xyz) - (model * _454).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _75 [[buffer(0)]], constant fa_vel_params& _343 [[buffer(2)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _75, _343, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, thread float4& gl_FragCoord, constant fa_mesh_fs_params& _157)\n{\n    float2 _284;\n    if (_157.fa_retro_b.z > 0.5)\n    {\n        _284 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _284 = uv;\n    }\n    return _284;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _267 = fa_linear_to_srgb(param);\n        c = _267;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _276 = fa_srgb_to_linear(param_1);\n            c = _276;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _70;\n    if (bool(i.front_facing))\n    {\n        _70 = i.world_normal;\n    }\n    else\n    {\n        _70 = -i.world_normal;\n    }\n    float3 _95 = fast::normalize(i.world_tangent.xyz - (_70 * dot(_70, i.world_tangent.xyz)));\n    float3 _123 = fast::normalize(((_95 * m.x) + ((cross(_70, _95) * i.world_tangent.w) * m.y)) + (_70 * m.z));\n    float3 _126;\n    if (bool(i.front_facing))\n    {\n        _126 = _123;\n    }\n    else\n    {\n        _126 = -_123;\n    }\n    return _126;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _157, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_157.fa_env_horizon.w));\n    float param = _157.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _329 = fa_tex_fix(param_2, param_3);\n    float4 _1015 = base_t;\n    _1015.x = _329.x;\n    _1015.y = _329.y;\n    _1015.z = _329.z;\n    base_t = _1015;\n    float4 _345 = (_1015 * _157.fa_base_color) * i.vertex_color;\n    float3 _958 = i.world_normal;\n    float2 _981 = float2(0.0);\n    if (_157.fa_maps.z > 0.5)\n    {\n        float param_4 = _157.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_157.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _383 = fa_tex_fix(param_6, param_7);\n        float3 m = (_383 * 2.0) - float3(1.0);\n        bool _390 = _157.fa_layers_f.w > 0.5;\n        bool _397;\n        if (_390)\n        {\n            _397 = _157.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _397 = _390;\n        }\n        if (_397)\n        {\n            _981 = m.xy;\n        }\n        else\n        {\n            float3 _406 = m;\n            float2 _408 = _406.xy * _157.fa_maps.x;\n            float3 _1023 = _406;\n            _1023.x = _408.x;\n            _1023.y = _408.y;\n            m = _1023;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1023;\n            _958 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_157.fa_env_horizon.w));\n    float param_10 = _157.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _439 = fa_tex_fix(param_12, param_13);\n    float4 _1026 = mrt;\n    _1026.x = _439.x;\n    _1026.y = _439.y;\n    _1026.z = _439.z;\n    mrt = _1026;\n    float4 _471 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_157.fa_env_horizon.w));\n    float param_14 = _157.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _471.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _483 = fa_tex_fix(param_16, param_17);\n    float param_18 = _157.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_157.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _515 = fa_tex_fix(param_20, param_21);\n    float _963 = _157.fa_layers_a.x;\n    float _964 = _157.fa_layers_a.y;\n    float _967 = _157.fa_layers_a.z;\n    float _966 = _157.fa_layers_b.w;\n    float _969 = _157.fa_layers_c.x;\n    if (_157.fa_layers_c.z > 0.5)\n    {\n        if (mod(_157.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _963 *= _483.y;\n            _964 *= _483.z;\n            _966 *= _471.w;\n        }\n        if (_157.fa_layers_c.z > 1.5)\n        {\n            _967 *= mrt.x;\n            _969 *= mrt.w;\n        }\n    }\n    return Surface{ _345.xyz, _345.w, _958, fast::clamp(_157.fa_pbr.x * _439.z, 0.0, 1.0), fast::clamp(_157.fa_pbr.y * _439.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_157.fa_maps.y * (_483.x - 1.0)), _157.fa_emissive.xyz + (_157.fa_model_emissive.xyz * _515), _963, _964, _157.fa_layers_b.xyz, _966, _967, _157.fa_layers_a.w, _969, _157.fa_layers_c.y, _157.fa_layers_d.xyz, _157.fa_tr_a.x, _157.fa_tr_a.y, _157.fa_tr_b.xyz, _157.fa_tr_a.z, _157.fa_layers_e.x, _157.fa_layers_e.y, _157.fa_layers_e.z, _157.fa_layers_f.xyz, _157.fa_layers_e.w, _981 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_alpha_clip(thread const float& alpha, constant fa_material& _207)\n{\n    if (alpha < _207.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    return alpha;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_dither_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_lod_dither(thread float4& gl_FragCoord, constant fa_mesh_fs_params& _157)\n{\n    if (_157.fa_gi.w != 0.0)\n    {\n        float _168 = fa_dither_noise(gl_FragCoord);\n        bool _171;\n        if (_157.fa_gi.w > 0.0)\n        {\n            _171 = _168 >= _157.fa_gi.w;\n        }\n        else\n        {\n            _171 = _168 < (-_157.fa_gi.w);\n        }\n        if (_171)\n        {\n            discard_fragment();\n        }\n    }\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _157 [[buffer(1)]], constant fa_material& _207 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> mask [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler mask_smp [[sampler(2)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    fa_inst_load();\n    float3 _829 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _829 = -_829;\n    }\n    float2 param = in.fa_uv;\n    float2 _675 = fa_retro_uv(param, gl_FragCoord, _157);\n    float3 _685 = fast::normalize(_157.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _829, in.fa_world_tangent, _675, in.fa_vertex_color, _685, short(gl_FrontFacing) };\n    Surface _690 = fa_standard_surface(param_1, _157, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _853 = _690.normal;\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _829, in.fa_world_tangent, _675, in.fa_vertex_color, _685, short(gl_FrontFacing) };\n    Surface param_3 = _690;\n    surface(param_2, param_3, mask, mask_smp);\n    _853 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _700 = fa_alpha_clip(param_4, _207);\n    fa_lod_dither(gl_FragCoord, _157);\n    float3 _706 = fast::normalize(_853);\n    float3 _721 = fast::normalize(float3(dot(in.fa_pre_r0, _706), dot(in.fa_pre_r1, _706), dot(in.fa_pre_r2, _706)));\n    float _733 = _721.z;\n    float2 e = _721.xy / float2((abs(_721.x) + abs(_721.y)) + abs(_733));\n    if (_733 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _776 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _783;\n    if (_776)\n    {\n        _783 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _783 = _776;\n    }\n    if (_783)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 224,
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_207",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex)\n{\n    int _357 = int(_354.fa_skin_info.y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    float4 _366 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _376)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _433;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        float4 _428 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _433 = _428.xy;\n        }\n        else\n        {\n            _433 = _428.zw;\n        }\n        int _451 = ((int(_433.x) * _376) + int(gl_VertexIndex)) * _393;\n        int param_2 = _451;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _433.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _451 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _433.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _451 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _433.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _510 = tangent;\n    float3 _512 = _510.xyz + dt;\n    tangent.x = _512.x;\n    tangent.y = _512.y;\n    tangent.z = _512.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _105)\n{\n    return _105.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _105.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _105)\n{\n    bool _112 = _105.fa_retro.x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        float2 _133 = float2(_105.fa_retro.x * _105.fa_retro.y, _105.fa_retro.x) * 0.5;\n        float4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        float2 _149 = (floor(((_134.xy / float2(_137)) * _133) + float2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _105)\n{\n    float2 _161;\n    if (_105.fa_retro.z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _539 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _544 = min(int(_539.x), 64);\n    int _548 = int(_539.y);\n    int _553 = max(int(_539.z), 1);\n    int _557 = int(_539.w);\n    int _565 = (1 + (_557 & 1)) + ((_557 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _548)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _596;\n    for (int i = 0; i < _544; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _591 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _596 = _591.xy;\n        }\n        else\n        {\n            _596 = _591.zw;\n        }\n        int param_2 = ((int(_596.x) * _548) + int(gl_VertexIndex)) * _565;\n        int param_3 = _553;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _596.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex)\n{\n    int _632 = int(_354.fa_skin_info.z);\n    if (_632 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _632;\n    int param_1 = int(_354.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _105, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex, constant fa_vel_params& _738, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _742;\n    if (has_prev)\n    {\n        _742 = _738.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _742 = has_prev;\n    }\n    fa_vtime = fa_time_now(_105);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _757 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _105);\n    float3 _1020 = _757.world_pos;\n    float4 _768 = float4(_1020, 1.0);\n    fa_world_pos = _1020;\n    fa_world_normal = _757.world_normal;\n    fa_world_tangent = _757.world_tangent;\n    fa_vertex_color = _757.color;\n    float4 param_6 = _105.fa_view_proj * _768;\n    float4 _789 = fa_retro_snap(param_6, _105);\n    float2 param_7 = _757.uv;\n    float4 param_8 = _789;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _105);\n    fa_pre_depth = -(_105.fa_light_vp * _768).z;\n    fa_pre_r0 = float3(_105.fa_light_vp[0].x, _105.fa_light_vp[1].x, _105.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_105.fa_light_vp[0].y, _105.fa_light_vp[1].y, _105.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_105.fa_light_vp[0].z, _105.fa_light_vp[1].z, _105.fa_light_vp[2].z);\n    gl_Position = _789;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_742)\n    {\n        float4 _848 = float4(position, 1.0);\n        fa_vel_cur = float3((_738.fa_vel_vp * _768).xyw);\n        fa_vel_prev = float3((_738.fa_vel_prev_vp * float4((_1020 + (fa_prev_model(fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _848).xyz) - (model * _848).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _105 [[buffer(0)]], constant fa_vel_params& _738 [[buffer(2)]], constant fa_skin& _354 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _105, fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex, _738, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_105",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_354",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_738",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_207",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _338)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_338.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _366 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _366;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _366 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _366 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _95)\n{\n    return _95.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _95)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * _95.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _95)\n{\n    bool _102 = _95.fa_retro.x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        float2 _123 = float2(_95.fa_retro.x * _95.fa_retro.y, _95.fa_retro.x) * 0.5;\n        float4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        float2 _139 = (floor(((_124.xy / float2(_127)) * _123) + float2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _95)\n{\n    float2 _151;\n    if (_95.fa_retro.z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _338, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_338.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _486 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _486;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _486 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _486 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _338, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _805 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _338, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _805;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _95, sampler fa_pal_smp, constant fa_skin& _338, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _624, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _628;\n    if (has_prev)\n    {\n        _628 = _624.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _628 = has_prev;\n    }\n    fa_vtime = fa_time_now(_95);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _95);\n    float3 _915 = _643.world_pos;\n    float4 _654 = float4(_915, 1.0);\n    fa_world_pos = _915;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = _95.fa_view_proj * _654;\n    float4 _675 = fa_retro_snap(param_6, _95);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _675;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _95);\n    fa_pre_depth = -(_95.fa_light_vp * _654).z;\n    fa_pre_r0 = float3(_95.fa_light_vp[0].x, _95.fa_light_vp[1].x, _95.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_95.fa_light_vp[0].y, _95.fa_light_vp[1].y, _95.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_95.fa_light_vp[0].z, _95.fa_light_vp[1].z, _95.fa_light_vp[2].z);\n    gl_Position = _675;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_628)\n    {\n        float4 _735 = float4(position, 1.0);\n        fa_vel_cur = float3((_624.fa_vel_vp * _654).xyw);\n        fa_vel_prev = float3((_624.fa_vel_prev_vp * float4((_915 + (fa_prev_model(fa_pal_smp, _338, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _735).xyz) - (model * _735).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _95 [[buffer(0)]], constant fa_vel_params& _624 [[buffer(2)]], constant fa_skin& _338 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _865 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _338);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _865;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _95, fa_pal_smp, _338, fa_prev_pal_tex, _624, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_95",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_338",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_624",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_207",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _609 = int(_362.fa_skin_info.y);\n    if (_609 < 0)\n    {\n        return;\n    }\n    int param = _609;\n    float4 _618 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _624 = min(int(_618.x), 64);\n    int _628 = int(_618.y);\n    int _633 = max(int(_618.z), 1);\n    int _637 = int(_618.w);\n    int _640 = _637 & 1;\n    int _641 = 1 + _640;\n    int _645 = _641 + ((_637 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _628)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _685;\n    for (int i = 0; i < _624; i++)\n    {\n        int param_1 = (_609 + 1) + (i >> 1);\n        float4 _680 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _685 = _680.xy;\n        }\n        else\n        {\n            _685 = _680.zw;\n        }\n        int _703 = ((int(_685.x) * _628) + int(gl_VertexIndex)) * _645;\n        int param_2 = _703;\n        int param_3 = _633;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _685.y);\n        if (shading)\n        {\n            if (_640 != 0)\n            {\n                int param_4 = _703 + 1;\n                int param_5 = _633;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _685.y);\n            }\n            if ((_637 & 2) != 0)\n            {\n                int param_6 = _703 + _641;\n                int param_7 = _633;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _685.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _762 = tangent;\n    float3 _764 = _762.xyz + dt;\n    tangent.x = _764.x;\n    tangent.y = _764.y;\n    tangent.z = _764.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _362, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_362.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _390 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _390;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _390 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _390 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _254 = cross(model[1].xyz, model[2].xyz);\n    float _258 = (dot(model[0].xyz, _254) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_254 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _258, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _258), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _126 = _119.fa_retro.x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _147 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        float2 _163 = (floor(((_148.xy / float2(_151)) * _147) + float2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _175;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_362.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _510 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _510;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _510 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _510 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _791 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _796 = min(int(_791.x), 64);\n    int _800 = int(_791.y);\n    int _805 = max(int(_791.z), 1);\n    int _809 = int(_791.w);\n    int _817 = (1 + (_809 & 1)) + ((_809 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _800)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _848;\n    for (int i = 0; i < _796; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _843 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _848 = _843.xy;\n        }\n        else\n        {\n            _848 = _843.zw;\n        }\n        int param_2 = ((int(_848.x) * _800) + int(gl_VertexIndex)) * _817;\n        int param_3 = _805;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _848.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _884 = int(_362.fa_skin_info.z);\n    if (_884 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _884;\n    int param_1 = int(_362.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1165 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _362, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1165) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, _362, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _119, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _985, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _989;\n    if (has_prev)\n    {\n        _989 = _985.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _989 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1004 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1293 = _1004.world_pos;\n    float4 _1015 = float4(_1293, 1.0);\n    fa_world_pos = _1293;\n    fa_world_normal = _1004.world_normal;\n    fa_world_tangent = _1004.world_tangent;\n    fa_vertex_color = _1004.color;\n    float4 param_6 = _119.fa_view_proj * _1015;\n    float4 _1036 = fa_retro_snap(param_6, _119);\n    float2 param_7 = _1004.uv;\n    float4 param_8 = _1036;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _119);\n    fa_pre_depth = -(_119.fa_light_vp * _1015).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = _1036;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_989)\n    {\n        float4 _1095 = float4(position, 1.0);\n        fa_vel_cur = float3((_985.fa_vel_vp * _1015).xyw);\n        fa_vel_prev = float3((_985.fa_vel_prev_vp * float4((_1293 + (fa_prev_model(fa_pal_tex, fa_pal_smp, _362, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1095).xyz) - (model * _1095).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _985 [[buffer(2)]], constant fa_skin& _362 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _362, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1247 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _362);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1247;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _119, fa_pal_tex, fa_pal_smp, _362, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _985, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_119",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_362",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_985",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_157",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_207",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _162)\n{\n    float3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * _162.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _162 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _162);\n    float3 _313 = _264.world_pos;\n    out.fa_world_pos = _313;\n    out.fa_world_normal = _264.world_normal;\n    out.fa_world_tangent = _264.world_tangent;\n    out.fa_uv = _264.uv;\n    out.fa_vertex_color = _264.color;\n    out.gl_Position = _162.fa_light_vp * float4(_313, 1.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_material\n{\n    float alphaCutoff;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _191 = fa_linear_to_srgb(param);\n        c = _191;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _200 = fa_srgb_to_linear(param_1);\n            c = _200;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _56;\n    if (bool(i.front_facing))\n    {\n        _56 = i.world_normal;\n    }\n    else\n    {\n        _56 = -i.world_normal;\n    }\n    float3 _81 = fast::normalize(i.world_tangent.xyz - (_56 * dot(_56, i.world_tangent.xyz)));\n    float3 _109 = fast::normalize(((_81 * m.x) + ((cross(_56, _81) * i.world_tangent.w) * m.y)) + (_56 * m.z));\n    float3 _112;\n    if (bool(i.front_facing))\n    {\n        _112 = _109;\n    }\n    else\n    {\n        _112 = -_109;\n    }\n    return _112;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_tex, sampler fa_smp, constant fa_mesh_fs_params& _226, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_226.fa_env_horizon.w));\n    float param = _226.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _242 = fa_tex_fix(param_2, param_3);\n    float4 _817 = base_t;\n    _817.x = _242.x;\n    _817.y = _242.y;\n    _817.z = _242.z;\n    base_t = _817;\n    float4 _258 = (_817 * _226.fa_base_color) * i.vertex_color;\n    float3 _766 = i.world_normal;\n    float2 _789 = float2(0.0);\n    if (_226.fa_maps.z > 0.5)\n    {\n        float param_4 = _226.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_226.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _297 = fa_tex_fix(param_6, param_7);\n        float3 m = (_297 * 2.0) - float3(1.0);\n        bool _304 = _226.fa_layers_f.w > 0.5;\n        bool _311;\n        if (_304)\n        {\n            _311 = _226.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _311 = _304;\n        }\n        if (_311)\n        {\n            _789 = m.xy;\n        }\n        else\n        {\n            float3 _320 = m;\n            float2 _322 = _320.xy * _226.fa_maps.x;\n            float3 _825 = _320;\n            _825.x = _322.x;\n            _825.y = _322.y;\n            m = _825;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _825;\n            _766 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_226.fa_env_horizon.w));\n    float param_10 = _226.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _353 = fa_tex_fix(param_12, param_13);\n    float4 _828 = mrt;\n    _828.x = _353.x;\n    _828.y = _353.y;\n    _828.z = _353.z;\n    mrt = _828;\n    float4 _385 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_226.fa_env_horizon.w));\n    float param_14 = _226.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _385.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _397 = fa_tex_fix(param_16, param_17);\n    float param_18 = _226.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_226.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _429 = fa_tex_fix(param_20, param_21);\n    float _771 = _226.fa_layers_a.x;\n    float _772 = _226.fa_layers_a.y;\n    float _775 = _226.fa_layers_a.z;\n    float _774 = _226.fa_layers_b.w;\n    float _777 = _226.fa_layers_c.x;\n    if (_226.fa_layers_c.z > 0.5)\n    {\n        if (mod(_226.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _771 *= _397.y;\n            _772 *= _397.z;\n            _774 *= _385.w;\n        }\n        if (_226.fa_layers_c.z > 1.5)\n        {\n            _775 *= mrt.x;\n            _777 *= mrt.w;\n        }\n    }\n    return Surface{ _258.xyz, _258.w, _766, fast::clamp(_226.fa_pbr.x * _353.z, 0.0, 1.0), fast::clamp(_226.fa_pbr.y * _353.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_226.fa_maps.y * (_397.x - 1.0)), _226.fa_emissive.xyz + (_226.fa_model_emissive.xyz * _429), _771, _772, _226.fa_layers_b.xyz, _774, _775, _226.fa_layers_a.w, _777, _226.fa_layers_c.y, _226.fa_layers_d.xyz, _226.fa_tr_a.x, _226.fa_tr_a.y, _226.fa_tr_b.xyz, _226.fa_tr_a.z, _226.fa_layers_e.x, _226.fa_layers_e.y, _226.fa_layers_e.z, _226.fa_layers_f.xyz, _226.fa_layers_e.w, _789 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> mask, sampler mask_smp)\n{\n    s.alpha = mask.sample(mask_smp, (i.uv * 2.0)).x;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _226 [[buffer(1)]], constant fa_material& _614 [[buffer(5)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> mask [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler mask_smp [[sampler(2)]], bool gl_FrontFacing [[front_facing]], float4 gl_FragCoord [[position]])\n{\n    main0_out out = {};\n    fa_inst_load();\n    float3 _637 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _637 = -_637;\n    }\n    float3 _598 = fast::normalize(_226.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param = SurfaceInput{ in.fa_world_pos, _637, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _598, short(gl_FrontFacing) };\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _637, in.fa_world_tangent, in.fa_uv, in.fa_vertex_color, _598, short(gl_FrontFacing) };\n    Surface param_2 = fa_standard_surface(param, fa_tex, fa_smp, _226, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_1, param_2, mask, mask_smp);\n    if (param_2.alpha < _614.alphaCutoff)\n    {\n        discard_fragment();\n    }\n    out.fa_frag_color = float4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_162",
            "msl_buffer_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_614",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _74 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_74 >> 16) & 255), float((_74 >> 8) & 255), float(_74 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _250, thread uint& gl_VertexIndex)\n{\n    int _254 = int(_250.fa_skin_info.y);\n    if (_254 < 0)\n    {\n        return;\n    }\n    int param = _254;\n    float4 _263 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _269 = min(int(_263.x), 64);\n    int _273 = int(_263.y);\n    int _278 = max(int(_263.z), 1);\n    int _282 = int(_263.w);\n    int _285 = _282 & 1;\n    int _286 = 1 + _285;\n    int _290 = _286 + ((_282 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _273)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _330;\n    for (int i = 0; i < _269; i++)\n    {\n        int param_1 = (_254 + 1) + (i >> 1);\n        float4 _325 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _330 = _325.xy;\n        }\n        else\n        {\n            _330 = _325.zw;\n        }\n        int _348 = ((int(_330.x) * _273) + int(gl_VertexIndex)) * _290;\n        int param_2 = _348;\n        int param_3 = _278;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _330.y);\n        if (shading)\n        {\n            if (_285 != 0)\n            {\n                int param_4 = _348 + 1;\n                int param_5 = _278;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _330.y);\n            }\n            if ((_282 & 2) != 0)\n            {\n                int param_6 = _348 + _286;\n                int param_7 = _278;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _330.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _407 = tangent;\n    float3 _409 = _407.xyz + dt;\n    tangent.x = _409.x;\n    tangent.y = _409.y;\n    tangent.z = _409.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _250, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _250, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _185)\n{\n    float3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * _185.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _185 [[buffer(0)]], constant fa_skin& _250 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _250, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _521 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _185);\n    float3 _566 = _521.world_pos;\n    out.fa_world_pos = _566;\n    out.fa_world_normal = _521.world_normal;\n    out.fa_world_tangent = _521.world_tangent;\n    out.fa_uv = _521.uv;\n    out.fa_vertex_color = _521.color;\n    out.gl_Position = _185.fa_light_vp * float4(_566, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_250",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_614",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _231)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_231.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _261 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _261;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _261 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _261 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _61 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_61 >> 16) & 255), float((_61 >> 8) & 255), float(_61 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _172)\n{\n    float3 _111 = cross(model[1].xyz, model[2].xyz);\n    float _116 = (dot(model[0].xyz, _111) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_111 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _116, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _116), texcoord0 * _172.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _172 [[buffer(0)]], constant fa_skin& _231 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _408 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _231);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _408;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData _431 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _172);\n    float3 _476 = _431.world_pos;\n    out.fa_world_pos = _476;\n    out.fa_world_normal = _431.world_normal;\n    out.fa_world_tangent = _431.world_tangent;\n    out.fa_uv = _431.uv;\n    out.fa_vertex_color = _431.color;\n    out.gl_Position = _172.fa_light_vp * float4(_476, 1.0);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_172",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_231",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_614",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _250)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_250.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _280 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _280;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _280 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _280 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _80 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_80 >> 16) & 255), float((_80 >> 8) & 255), float(_80 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _250, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _379 = int(_250.fa_skin_info.y);\n    if (_379 < 0)\n    {\n        return;\n    }\n    int param = _379;\n    float4 _388 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _394 = min(int(_388.x), 64);\n    int _398 = int(_388.y);\n    int _403 = max(int(_388.z), 1);\n    int _407 = int(_388.w);\n    int _410 = _407 & 1;\n    int _411 = 1 + _410;\n    int _415 = _411 + ((_407 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _398)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _455;\n    for (int i = 0; i < _394; i++)\n    {\n        int param_1 = (_379 + 1) + (i >> 1);\n        float4 _450 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _455 = _450.xy;\n        }\n        else\n        {\n            _455 = _450.zw;\n        }\n        int _473 = ((int(_455.x) * _398) + int(gl_VertexIndex)) * _415;\n        int param_2 = _473;\n        int param_3 = _403;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _455.y);\n        if (shading)\n        {\n            if (_410 != 0)\n            {\n                int param_4 = _473 + 1;\n                int param_5 = _403;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _455.y);\n            }\n            if ((_407 & 2) != 0)\n            {\n                int param_6 = _473 + _411;\n                int param_7 = _403;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _455.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _532 = tangent;\n    float3 _534 = _532.xyz + dt;\n    tangent.x = _534.x;\n    tangent.y = _534.y;\n    tangent.z = _534.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _250, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _250, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _191)\n{\n    float3 _130 = cross(model[1].xyz, model[2].xyz);\n    float _135 = (dot(model[0].xyz, _130) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_130 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _135, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _135), texcoord0 * _191.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _191 [[buffer(0)]], constant fa_skin& _250 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _619 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _250);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _250, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _619;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData _658 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _191);\n    float3 _703 = _658.world_pos;\n    out.fa_world_pos = _703;\n    out.fa_world_normal = _658.world_normal;\n    out.fa_world_tangent = _658.world_tangent;\n    out.fa_uv = _658.uv;\n    out.fa_vertex_color = _658.color;\n    out.gl_Position = _191.fa_light_vp * float4(_703, 1.0);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_191",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_250",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_226",
            "msl_buffer_n": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_614",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
