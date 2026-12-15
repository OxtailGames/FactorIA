{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "14911ea5853d7589e5a4aa9c397a8a56377cc5d02d84e86220e3280e5445d13c",
  "slang": "metal_macos",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57)\n{\n    float3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * _57.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _57)\n{\n    bool _66 = _57.fa_retro.x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        float2 _87 = float2(_57.fa_retro.x * _57.fa_retro.y, _57.fa_retro.x) * 0.5;\n        float4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        float2 _103 = (floor(((_88.xy / float2(_91)) * _87) + float2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _57)\n{\n    float2 _115;\n    if (_57.fa_retro.z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _57, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57);\n    float3 _421 = _278.world_pos;\n    fa_world_pos = _421;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    float4 param_6 = _57.fa_view_proj * float4(_421, 1.0);\n    float4 _307 = fa_retro_snap(param_6, _57);\n    float2 param_7 = _278.uv;\n    float4 param_8 = _307;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _57);\n    gl_Position = _307;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _57 [[buffer(0)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _57, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nstruct fa_material\n{\n    float dark;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float skyAmount;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n};\n\nconstant spvUnsafeArray<float, 63> _4498 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _510, thread float4& gl_FragCoord)\n{\n    float2 _5896;\n    if (_510.fa_retro_b.z > 0.5)\n    {\n        _5896 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _5896 = uv;\n    }\n    return _5896;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1439 = _510.fa_cl_info.x < 0.0;\n    bool _1446;\n    if (!_1439)\n    {\n        _1446 = _510.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1446 = _1439;\n    }\n    bool _1454;\n    if (!_1446)\n    {\n        _1454 = _510.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1454 = _1446;\n    }\n    bool _1461;\n    if (!_1454)\n    {\n        _1461 = _510.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1461 = _1454;\n    }\n    bool _1468;\n    if (!_1461)\n    {\n        _1468 = _510.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1468 = _1461;\n    }\n    if (_1468)\n    {\n        return float4(0.0);\n    }\n    float4 _1478 = float4(world_pos, 1.0);\n    float _1484 = dot(_510.fa_cl_vpw, _1478);\n    if (!(_1484 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1506 = float2(dot(_510.fa_cl_vpx, _1478), dot(_510.fa_cl_vpy, _1478)) / float2(_1484);\n    int _1510 = int(_510.fa_cl_grid.x);\n    int _1514 = int(_510.fa_cl_grid.y);\n    int param = (int(_510.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_510.fa_cl_fwd.xyz, world_pos) + _510.fa_cl_fwd.w, _510.fa_cl_grid.w) / _510.fa_cl_grid.w) * _510.fa_cl_grid.z)), 0, int(_510.fa_cl_info.y) - 1) * _1514) + clamp(int(floor(((_1506.y * 0.5) + 0.5) * _510.fa_cl_grid.y)), 0, _1514 - 1)) * _1510)) + clamp(int(floor(((_1506.x * 0.5) + 0.5) * _510.fa_cl_grid.x)), 0, _1510 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1590 = fa_cluster_texel(param, _510, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1590.x), int(_1590.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _5475 = dot(_510.fa_ct_fwd.xyz, world_pos) + _510.fa_ct_fwd.w;\n    float _5478 = fwidth(_5475);\n    bool _5481 = _510.fa_ct_b.y > 0.5;\n    bool _5488;\n    if (!_5481)\n    {\n        _5488 = _510.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _5488 = _5481;\n    }\n    if (_5488)\n    {\n        fa_rt_slope = fast::min(1.5 * _5478, 0.100000001490116119384765625 * _5475);\n    }\n    fa_cl_ndir = int(_510.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5504 = fa_cluster_lookup(param, _510, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _5504.x;\n    fa_cl_local = _5504.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _5880 = fa_linear_to_srgb(param);\n        c = _5880;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _5888 = fa_srgb_to_linear(param_1);\n            c = _5888;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _391;\n    if (bool(i.front_facing))\n    {\n        _391 = i.world_normal;\n    }\n    else\n    {\n        _391 = -i.world_normal;\n    }\n    float3 _415 = fast::normalize(i.world_tangent.xyz - (_391 * dot(_391, i.world_tangent.xyz)));\n    float3 _443 = fast::normalize(((_415 * m.x) + ((cross(_391, _415) * i.world_tangent.w) * m.y)) + (_391 * m.z));\n    float3 _446;\n    if (bool(i.front_facing))\n    {\n        _446 = _443;\n    }\n    else\n    {\n        _446 = -_443;\n    }\n    return _446;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _510, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_510.fa_env_horizon.w));\n    float param = _510.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6028 = fa_tex_fix(param_2, param_3);\n    float4 _8037 = base_t;\n    _8037.x = _6028.x;\n    _8037.y = _6028.y;\n    _8037.z = _6028.z;\n    base_t = _8037;\n    float4 _6042 = (_8037 * _510.fa_base_color) * i.vertex_color;\n    float3 _7799 = i.world_normal;\n    float2 _7822 = float2(0.0);\n    if (_510.fa_maps.z > 0.5)\n    {\n        float param_4 = _510.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_510.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6078 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6078 * 2.0) - float3(1.0);\n        bool _6085 = _510.fa_layers_f.w > 0.5;\n        bool _6092;\n        if (_6085)\n        {\n            _6092 = _510.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _6092 = _6085;\n        }\n        if (_6092)\n        {\n            _7822 = m.xy;\n        }\n        else\n        {\n            float3 _6101 = m;\n            float2 _6103 = _6101.xy * _510.fa_maps.x;\n            float3 _8045 = _6101;\n            _8045.x = _6103.x;\n            _8045.y = _6103.y;\n            m = _8045;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _8045;\n            _7799 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_510.fa_env_horizon.w));\n    float param_10 = _510.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6133 = fa_tex_fix(param_12, param_13);\n    float4 _8048 = mrt;\n    _8048.x = _6133.x;\n    _8048.y = _6133.y;\n    _8048.z = _6133.z;\n    mrt = _8048;\n    float4 _6163 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_510.fa_env_horizon.w));\n    float param_14 = _510.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _6163.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6174 = fa_tex_fix(param_16, param_17);\n    float param_18 = _510.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_510.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6206 = fa_tex_fix(param_20, param_21);\n    float _7804 = _510.fa_layers_a.x;\n    float _7805 = _510.fa_layers_a.y;\n    float _7808 = _510.fa_layers_a.z;\n    float _7807 = _510.fa_layers_b.w;\n    float _7810 = _510.fa_layers_c.x;\n    if (_510.fa_layers_c.z > 0.5)\n    {\n        if (mod(_510.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _7804 *= _6174.y;\n            _7805 *= _6174.z;\n            _7807 *= _6163.w;\n        }\n        if (_510.fa_layers_c.z > 1.5)\n        {\n            _7808 *= mrt.x;\n            _7810 *= mrt.w;\n        }\n    }\n    return Surface{ _6042.xyz, _6042.w, _7799, fast::clamp(_510.fa_pbr.x * _6133.z, 0.0, 1.0), fast::clamp(_510.fa_pbr.y * _6133.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_510.fa_maps.y * (_6174.x - 1.0)), _510.fa_emissive.xyz + (_510.fa_model_emissive.xyz * _6206), _7804, _7805, _510.fa_layers_b.xyz, _7807, _7808, _510.fa_layers_a.w, _7810, _510.fa_layers_c.y, _510.fa_layers_d.xyz, _510.fa_tr_a.x, _510.fa_tr_a.y, _510.fa_tr_b.xyz, _510.fa_tr_a.z, _510.fa_layers_e.x, _510.fa_layers_e.y, _510.fa_layers_e.z, _510.fa_layers_f.xyz, _510.fa_layers_e.w, _7822 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1670 = rect.zw - rect.xy;\n    float2 _1674 = _1670 * atlas;\n    float2 _1678 = ddx * _1674;\n    float2 _1682 = ddy * _1674;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1670)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1678, _1678), dot(_1682, _1682)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1715 = _510.fa_counts.y < 0.5;\n    bool _1722;\n    if (!_1715)\n    {\n        _1722 = _510.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1722 = _1715;\n    }\n    if (_1722)\n    {\n        return;\n    }\n    float3 _1728 = dfdx(world_pos);\n    float3 _1731 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1735 = fa_cluster_texel(param, _510, fa_light_tex, fa_shadow_smp);\n    int _1739 = int(_1735.w);\n    if (_1739 < 1)\n    {\n        return;\n    }\n    int _1749 = int(_510.fa_counts.y + 0.5);\n    int param_1 = _1749;\n    float4 _1753 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1756 = _1753.yz;\n    int _1760 = int(_1753.w);\n    int param_2 = _1749 + 1;\n    float4 _1765 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1766 = _1765.x;\n    int _1772 = int(_510.fa_counts.w + 0.5) - 1;\n    int _1776 = int(_1735.z);\n    float3 _2041;\n    for (int k = 0; k < _1739; k++)\n    {\n        int _1789 = _1776 + k;\n        int param_3 = _1760 + (_1789 >> 2);\n        int _1806 = (_1749 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1789 & 3]) * 7);\n        int param_4 = _1806 + 6;\n        float4 _1811 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1811.w + 0.5) >> _1772) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1806;\n        float4 _1826 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1806 + 1;\n        float4 _1831 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1806 + 2;\n        float4 _1836 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _1839 = _1826.xyz;\n        float _1844 = dot(_1839, world_pos) + _1826.w;\n        float3 _1846 = _1831.xyz;\n        float _1851 = dot(_1846, world_pos) + _1831.w;\n        float3 _1853 = _1836.xyz;\n        float _1858 = dot(_1853, world_pos) + _1836.w;\n        bool _1863 = abs(_1844) > 0.5;\n        bool _1871;\n        if (!_1863)\n        {\n            _1871 = abs(_1851) > 0.5;\n        }\n        else\n        {\n            _1871 = _1863;\n        }\n        bool _1879;\n        if (!_1871)\n        {\n            _1879 = abs(_1858) > 0.5;\n        }\n        else\n        {\n            _1879 = _1871;\n        }\n        if (_1879)\n        {\n            continue;\n        }\n        float _1894 = fast::clamp(dot(geo_normal, fast::normalize(_1853)) * _1811.z, 0.0, 1.0);\n        if (_1894 <= 0.0)\n        {\n            continue;\n        }\n        float _1914 = (fast::clamp((0.5 - abs(_1858)) * 10.0, 0.0, 1.0) * _1894) * _1811.x;\n        float2 _1922 = float2(_1844 + 0.5, 0.5 - _1851);\n        float2 _1932 = float2(dot(_1839, _1728), dot(_1846, _1728));\n        float2 _1942 = float2(dot(_1839, _1731), dot(_1846, _1731));\n        int param_8 = _1806 + 5;\n        float4 _1947 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1806 + 3;\n        float4 _1952 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1806 + 4;\n        float4 _1957 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _1947.xyz;\n        bool _1967 = _1952.z > _1952.x;\n        if (_1967)\n        {\n            float4 param_11 = _1952;\n            float2 param_12 = _1922;\n            float2 param_13 = _1756;\n            float2 param_14 = _1932;\n            float2 param_15 = _1942;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1766 > 0.5) && (_1766 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _1993 = fa_dc_to_linear(param_16);\n                float4 _7899 = tx;\n                _7899.x = _1993.x;\n                _7899.y = _1993.y;\n                _7899.z = _1993.z;\n                tx = _7899;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_1914 * tex_a) * _1947.w, 0.0, 1.0)));\n        if (_1957.z > _1957.x)\n        {\n            float4 param_17 = _1957;\n            float2 param_18 = _1922;\n            float2 param_19 = _1756;\n            float2 param_20 = _1932;\n            float2 param_21 = _1942;\n            float4 _2037 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1766 > 1.5)\n            {\n                float3 param_22 = _2037.xyz;\n                float3 _2047 = fa_dc_to_srgb(param_22);\n                _2041 = _2047;\n            }\n            else\n            {\n                _2041 = _2037.xyz;\n            }\n            float3 _2056 = (_2041 * 2.0) - float3(1.0);\n            float2 _2061 = _2056.xy * _1811.y;\n            float3 _2083 = (fast::normalize(_1839) * _2061.x) + (fast::normalize(_1846) * _2061.y);\n            float3 _2086 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2086, fast::normalize((_2086 * fast::max(_2056.z, 0.0500000007450580596923828125)) + (_2083 - (_2086 * dot(_2086, _2083)))), float3(fast::clamp(_1914 * (_1967 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _6488 = ix < org.x;\n    bool _6497;\n    if (!_6488)\n    {\n        _6497 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6497 = _6488;\n    }\n    bool _6505;\n    if (!_6497)\n    {\n        _6505 = iz < org.y;\n    }\n    else\n    {\n        _6505 = _6497;\n    }\n    bool _6514;\n    if (!_6505)\n    {\n        _6514 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6514 = _6505;\n    }\n    if (_6514)\n    {\n        return 0.0;\n    }\n    int _6524 = ((ix & 31) * 32) + (iz & 31);\n    int _6529 = base + (_6524 >> 2);\n    float4 _6540 = fa_light_tex.read(uint2(int2(_6529 & 1023, _6529 >> 10)), 0);\n    int _6543 = _6524 & 3;\n    float _6547;\n    if (_6543 == 0)\n    {\n        _6547 = _6540.x;\n    }\n    else\n    {\n        float _6555;\n        if (_6543 == 1)\n        {\n            _6555 = _6540.y;\n        }\n        else\n        {\n            float _6563;\n            if (_6543 == 2)\n            {\n                _6563 = _6540.z;\n            }\n            else\n            {\n                _6563 = _6540.w;\n            }\n            _6555 = _6563;\n        }\n        _6547 = _6555;\n    }\n    return float(y < (_6547 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_510.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _6593 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _6598 = _6593.xz - float2(0.5);\n    float2 _6601 = floor(_6598);\n    float2 _6605 = _6598 - _6601;\n    int _6609 = int(_6601.x);\n    int _6613 = int(_6601.y);\n    int _6617 = int(_510.fa_weather3.x);\n    int2 _6625 = int2(int(_510.fa_weather3.y), int(_510.fa_weather3.z));\n    int param = _6609;\n    int param_1 = _6613;\n    float _6633 = _6593.y;\n    float param_2 = _6633;\n    int param_3 = _6617;\n    int2 param_4 = _6625;\n    int _6641 = _6609 + 1;\n    int param_5 = _6641;\n    int param_6 = _6613;\n    float param_7 = _6633;\n    int param_8 = _6617;\n    int2 param_9 = _6625;\n    int _6655 = _6613 + 1;\n    int param_10 = _6609;\n    int param_11 = _6655;\n    float param_12 = _6633;\n    int param_13 = _6617;\n    int2 param_14 = _6625;\n    int param_15 = _6641;\n    int param_16 = _6655;\n    float param_17 = _6633;\n    int param_18 = _6617;\n    int2 param_19 = _6625;\n    float _6685 = _6605.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _6685), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _6685), _6605.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _6324 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _6334 = _6324 + float3(dot(_6324, _6324.yzx + float3(33.3300018310546875)));\n    return fract((_6334.x + _6334.y) * _6334.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p)\n{\n    float2 _6348 = floor(p);\n    float2 _6351 = fract(p);\n    float2 _6359 = (_6351 * _6351) * (float2(3.0) - (_6351 * 2.0));\n    float2 param = _6348;\n    float2 param_1 = _6348 + float2(1.0, 0.0);\n    float _6369 = _6359.x;\n    float2 param_2 = _6348 + float2(0.0, 1.0);\n    float2 param_3 = _6348 + float2(1.0);\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6369), mix(fa_hash21(param_2), fa_hash21(param_3), _6369), _6359.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, constant fa_mesh_fs_params& _510)\n{\n    float2 _6390 = xz * 3.0;\n    float2 _6393 = floor(_6390);\n    float2 param = _6393 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _6411 = fract(_6390) - float2(0.5);\n    float2 param_1 = _6393 + float2(3.0);\n    float2 param_2 = _6393 + float2(29.0);\n    float2 _6429 = _6411 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _6393 + float2(17.0);\n    float _6441 = fract((_510.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _6444 = length(_6429);\n    float _6449 = _6444 - (_6441 * 0.3499999940395355224609375);\n    return (_6429 / float2(fast::max(_6444, 9.9999997473787516355514526367188e-05))) * (sin(_6449 * 70.0) * (((1.0 - _6441) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6449)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_6411.x), abs(_6411.y)))));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _6701 = fast::clamp(_510.fa_weather.x, 0.0, 1.0);\n    float wet = _6701;\n    float _6705 = fast::clamp(_510.fa_weather.y, 0.0, 1.0);\n    float snow = _6705;\n    float _6709 = fast::clamp(_510.fa_weather.w, 0.0, 1.0);\n    float pud = _6709;\n    if (((_6701 <= 0.0) && (_6705 <= 0.0)) && (_6709 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _6725 = 1.0 - fa_shelter(param, _510, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _6727 = wet;\n    float _6728 = _6727 * _6725;\n    wet = _6728;\n    float _6730 = snow;\n    float _6731 = _6730 * _6725;\n    snow = _6731;\n    float _6733 = pud;\n    float _6734 = _6733 * _6725;\n    pud = _6734;\n    if (((_6728 <= 0.0) && (_6731 <= 0.0)) && (_6734 <= 0.0))\n    {\n        return;\n    }\n    float3 _6749 = s.normal;\n    float _6753 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_6749).y);\n    float _6756 = s.metallic;\n    float _6758 = 1.0 - fast::clamp(_6756, 0.0, 1.0);\n    float _6762 = 1.0 - _6753;\n    float _6763 = wet * _6762;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _6763) * _6758));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _6763);\n    float _6786 = (0.300000011920928955078125 * _6763) * _6758;\n    if (_6786 > s.clearcoat)\n    {\n        s.clearcoat = _6786;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _6799;\n    if (pud > 0.0)\n    {\n        _6799 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _6799 = 0.0;\n    }\n    if (_6799 > 0.0)\n    {\n        float2 param_1 = fa_world_pos.xz * 0.4000000059604644775390625;\n        float2 param_2 = (fa_world_pos.xz * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float _6845 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1) * 0.64999997615814208984375) + (fa_vnoise(param_2) * 0.3499999940395355224609375))) * _6799) * _6762;\n        if (_6845 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_6845));\n            float _6860 = fast::clamp(_510.fa_weather2.x, 0.0, 1.0);\n            if (_6860 > 0.0)\n            {\n                float2 param_3 = fa_world_pos.xz;\n                float param_4 = _6860;\n                float2 _6870 = fa_ripples(param_3, param_4, _510);\n                n += (float3(_6870.x, 0.0, _6870.y) * _6845);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _6845));\n            s.metallic *= (1.0 - _6845);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _6845);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _6845);\n            s.clearcoat = fast::max(s.clearcoat, _6845);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_510.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_6753 * 0.949999988079071044921875));\n    s.metallic *= _6762;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _6753);\n    s.clearcoat *= _6762;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(thread int& fa_cl_ndir, thread int& fa_cl_local)\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_no_light()\n{\n    return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, 0 };\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_510.fa_cl_info.x) + int(_510.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _510, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _510)\n{\n    return li * ((_510.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _510) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _5445;\n    if (fa_lm.z > 0.5)\n    {\n        _5445 = 0.0;\n    }\n    else\n    {\n        _5445 = 1.0 - fast::clamp(_510.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _5456 = _5445 < 1.0;\n    bool _5462;\n    if (_5456)\n    {\n        int param = li;\n        _5462 = fa_light_baked(param, _510, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _5462 = _5456;\n    }\n    return _5462 ? _5445 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _688 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _701 = (c - (ru * hx)) - p;\n        float3 _707 = ru * (2.0 * hx);\n        float _713 = fast::max(dot(_707, _707), 9.9999999392252902907785028219223e-09);\n        float _717 = dot(_701, _707);\n        float t = fast::clamp((-_717) / _713, 0.0, 1.0);\n        if (_688)\n        {\n            float _732 = dot(r, _707);\n            float _738 = _713 - (_732 * _732);\n            if (abs(_738) > (9.9999997473787516355514526367188e-06 * _713))\n            {\n                t = fast::clamp(((dot(r, _701) * _732) - _717) / _738, 0.0, 1.0);\n            }\n        }\n        return (p + _701) + (_707 * t);\n    }\n    float3 q = p;\n    float _770 = dot(r, axis);\n    bool _778;\n    if (_688)\n    {\n        _778 = abs(_770) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _778 = _688;\n    }\n    if (_778)\n    {\n        float _788 = dot(c - p, axis) / _770;\n        if (_788 > 0.0)\n        {\n            q = p + (r * _788);\n        }\n    }\n    float3 _801 = q - c;\n    float2 xy = float2(dot(_801, ru), dot(_801, uu));\n    if (shape > 0.5)\n    {\n        float _816 = length(xy);\n        if (_816 > hx)\n        {\n            xy *= (hx / _816);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _608 = dot(d, right);\n    float _612 = dot(d, up);\n    float _623;\n    if (((_608 * _608) + (_612 * _612)) > 1.0000000133514319600180897396058e-10)\n    {\n        _623 = precise::atan2(_612, _608) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _623 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_623 - floor(_623)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _458 = abs(d);\n    float _460 = _458.x;\n    float _462 = _458.y;\n    bool _463 = _460 >= _462;\n    bool _471;\n    if (_463)\n    {\n        _471 = _460 >= _458.z;\n    }\n    else\n    {\n        _471 = _463;\n    }\n    int _472;\n    if (_471)\n    {\n        _472 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _486;\n        if (_462 >= _458.z)\n        {\n            _486 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _486 = (d.z > 0.0) ? 4 : 5;\n        }\n        _472 = _486;\n    }\n    return _472;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _854 = fa_light_base(param, _510);\n    bool _858 = _510.fa_ambient.w > 4.5;\n    int param_1 = _854;\n    float4 _862 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _854 + 1;\n    float4 _867 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _870 = _867.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _882 = _858 && (_870 > 2.5);\n    fa_light_is_area = _882;\n    bool _884 = _870 < 0.5;\n    float3 l;\n    if (_884)\n    {\n        l = fast::normalize(_862.xyz);\n        if (_858)\n        {\n            int param_3 = _854 + 6;\n            float4 _898 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_898.z > 0.5)\n            {\n                int param_4 = _854 + 4;\n                float4 _908 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _854 + 5;\n                float4 _913 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _898.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _908.xyz) * _908.w, (-dot(world_pos, _913.xyz)) * _913.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _943 = _862.xyz;\n        float3 _945 = _943 - world_pos;\n        float3 to_light = _945;\n        float _948 = length(_945);\n        float reach = _948;\n        bool front = true;\n        if (_882)\n        {\n            int param_8 = _854 + 7;\n            reach = fast::max(_948 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _854 + 4;\n            float4 _972 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _854 + 5;\n            float4 _977 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _854 + 6;\n            float4 _982 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _983 = _982.w;\n            int param_12 = _854 + 2;\n            float3 _990 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _992 = _983 > 1.5;\n            bool _1000;\n            if (!_992)\n            {\n                _1000 = dot(_990, to_light) < 0.0;\n            }\n            else\n            {\n                _1000 = _992;\n            }\n            front = _1000;\n            float3 r = float3(0.0);\n            float3 _1009 = _510.fa_camera_pos.xyz - world_pos;\n            bool _1013 = dot(n, n) > 0.5;\n            bool _1021;\n            if (_1013)\n            {\n                _1021 = dot(_1009, _1009) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1021 = _1013;\n            }\n            if (_1021)\n            {\n                r = reflect(-fast::normalize(_1009), fast::normalize(n));\n            }\n            float3 param_13 = _943;\n            float3 param_14 = _990;\n            float3 param_15 = _972.xyz;\n            float3 param_16 = _977.xyz;\n            float param_17 = _972.w;\n            float param_18 = _977.w;\n            float param_19 = _983;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1057 = length(to_light);\n        dist = _1057;\n        l = to_light / float3(fast::max(_1057, 9.9999997473787516355514526367188e-05));\n        float _1071 = reach / fast::max(_862.w, 0.001000000047497451305389404296875);\n        float _1077 = fast::clamp(1.0 - (_1071 * _1071), 0.0, 1.0);\n        float _1079;\n        if (front)\n        {\n            _1079 = _1077 * _1077;\n        }\n        else\n        {\n            _1079 = 0.0;\n        }\n        atten = _1079;\n        bool _1090 = _870 < 2.5;\n        if ((_870 > 1.5) && _1090)\n        {\n            int param_22 = _854 + 2;\n            float4 _1098 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1108 = _1098.w;\n            int param_23 = _854 + 3;\n            float4 _1113 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1114 = _1113.x;\n            float cos_inner = _1114;\n            if (_1114 > 1.5)\n            {\n                cos_inner = mix(_1108, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1108, cos_inner, dot(-l, fast::normalize(_1098.xyz)));\n        }\n        if (_858 && (_870 < 1.5))\n        {\n            int param_24 = _854 + 6;\n            float4 _1138 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1138.z > 0.5)\n            {\n                float3 _1146 = -to_light;\n                int param_25 = _854 + 4;\n                int param_26 = _854 + 5;\n                float3 _1160 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1164 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1173 = float3(dot(_1146, _1160), dot(_1146, _1164), dot(_1146, cross(_1160, _1164)));\n                float3 param_27 = _1173;\n                int _1177 = fa_cube_face(param_27);\n                int param_28 = _1177;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1204 = float2(dot(_1173, cross(param_29, param_30)), dot(_1173, param_30)) / float2(fast::max(dot(_1173, param_29), 9.9999997473787516355514526367188e-05));\n                int _1208 = _1177 / 3;\n                float2 param_31 = _1138.xy + (float2(float(_1177 - (_1208 * 3)), float(_1208)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1204.x), 0.5 - (0.5 * _1204.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _854 + 7;\n            float4 _1238 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1238.z > 0.5)\n            {\n                int param_34 = _854 + 2;\n                int param_35 = _854 + 4;\n                int param_36 = _854 + 5;\n                float2 param_37 = _1238.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_858 && _1090)\n            {\n                int param_42 = _854 + 6;\n                float4 _1285 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _854 + 7;\n                float4 _1290 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1293 = _1285.z > 0.5;\n                bool _1300;\n                if (!_1293)\n                {\n                    _1300 = _1290.z > 0.5;\n                }\n                else\n                {\n                    _1300 = _1293;\n                }\n                if (_1300)\n                {\n                    int param_44 = _854 + 2;\n                    float4 _1307 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1311 = fast::normalize(_1307.xyz);\n                    int param_45 = _854 + 4;\n                    float4 _1316 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _854 + 5;\n                    float4 _1321 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1293)\n                    {\n                        float3 _1329 = -to_light;\n                        float _1336 = _1307.w;\n                        float _1352 = 0.5 / fast::max(dot(_1329, _1311) * (sqrt(fast::max(1.0 - (_1336 * _1336), 0.0)) / fast::max(_1336, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1285.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1329, _1316.xyz) * _1352), 0.5 - (dot(_1329, _1321.xyz) * _1352));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1290.z > 0.5)\n                    {\n                        float2 param_49 = _1290.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1311;\n                        float3 param_52 = _1316.xyz;\n                        float3 param_53 = _1321.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _7570 = _867.xyz * atten;\n    if (_858)\n    {\n        _7570 *= fa_light_tint;\n    }\n    int _1421;\n    if (_884)\n    {\n        _1421 = 0;\n    }\n    else\n    {\n        _1421 = ((_870 > 1.5) && (_870 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _7570, atten, 1.0, dist, _1421 };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_unshadowed(thread const int& n, thread const SurfaceInput& i, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _5703 = n < 0;\n    bool _5710;\n    if (!_5703)\n    {\n        _5710 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _5710 = _5703;\n    }\n    if (_5710)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _5718 = fa_cl_light(param, _510, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    int param_1 = _5718;\n    float _5722 = fa_baked_keep(param_1, _510, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_5722 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _5718;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _5738 = fa_light_sample_n(param_2, param_3, param_4, _510, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    return LightSample{ _5738.direction, _5738.color * _5722, _5738.attenuation * _5722, _5738.shadow, _5738._distance, _5738.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _510) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3395 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3398 = _3395.w > 0.5;\n    bool _3408;\n    if (_3398)\n    {\n        _3408 = abs(d - _3395.x) <= tol;\n    }\n    else\n    {\n        _3408 = _3398;\n    }\n    if (_3408)\n    {\n        best = fast::min(best, mod(floor(_3395.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2210 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2214;\n    if (conv.x < 0.5)\n    {\n        _2214 = _2210;\n    }\n    else\n    {\n        _2214 = (conv.y * conv.z) / (conv.z - (_2210 * (conv.z - conv.y)));\n    }\n    return _2214;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2163, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2260 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2266 = float2(cos(_2260), sin(_2260));\n    float2 dir = _2266;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2275;\n        if (k < 0.0)\n        {\n            _2275 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2275 = k;\n        }\n        float _2294 = fast::clamp((_2275 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2313 = sqrt((float(i) + 0.5) * 0.0625) * _2294;\n            float2 param_3 = uv + (dir * (_2163.fa_shadow_bias.zw * _2313));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2327 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2327 < (zr - (_2313 * plane)))\n            {\n                sum += _2327;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2355 = sum / cnt;\n        float _2365;\n        if (k < 0.0)\n        {\n            _2365 = (-k) / fast::max(_2355, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2365 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2355, 0.0) * unit) * _2365) / texel_m, 1.5, 16.0);\n        dir = _2266;\n    }\n    float lit = 0.0;\n    int _2391 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2391; i_1++)\n    {\n        float _2410 = sqrt((float(i_1) + 0.5) / float(_2391)) * radius;\n        float2 param_7 = uv + (dir * (_2163.fa_shadow_bias.zw * _2410));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2410 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2391);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2163, texture2d<float> fa_shadow_tex)\n{\n    bool _2615 = _510.fa_pbr.z < 0.5;\n    bool _2622;\n    if (!_2615)\n    {\n        _2622 = _2163.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2622 = _2615;\n    }\n    if (_2622)\n    {\n        return 1.0;\n    }\n    int param = (int(_2163.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2635 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2636 = _2635.x;\n    if (_2636 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2645 = int(_2636 + 0.5);\n    int param_1 = _2645;\n    float4 _2649 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2645 + 1;\n    float4 _2654 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2657 = _2649.y;\n    if (_2657 > 0.0)\n    {\n        float _2674 = 1.0 - smoothstep(0.75 * _2657, _2657, length(world - _2163.fa_shadow_eye.xyz));\n        fade = _2674;\n        if (_2674 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2649.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2698 = (_2645 + 2) + (face * 6);\n    int param_4 = _2698;\n    int param_5 = _2698 + 1;\n    int param_6 = _2698 + 3;\n    float4 _2712 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2698 + 4;\n    float4 _2717 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2698 + 5;\n    float4 _2722 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2734 = _2722.x * fast::max(dot(_2712, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2739 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2762 = fast::clamp(dot(n, _2712.xyz), -1.0, 1.0);\n    float _2781 = fast::min(sqrt(1.0 - (_2762 * _2762)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2712, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2784 = _2654.y;\n    float _2786;\n    if (_2784 > 0.0)\n    {\n        _2786 = _2784;\n    }\n    else\n    {\n        _2786 = 1.5 * _2734;\n    }\n    float4 _2806 = float4(world + (n * (_2786 * sqrt(1.0 - (_2739 * _2739)))), 1.0);\n    float _2810 = dot(_2712, _2806);\n    float _2813 = _2722.y;\n    if (_2810 < _2813)\n    {\n        return 1.0;\n    }\n    float2 _2828 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2806), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2806)) / float2(_2810);\n    float _2830 = _2828.x;\n    bool _2833 = _2830 < _2717.x;\n    bool _2842;\n    if (!_2833)\n    {\n        _2842 = _2830 > _2717.z;\n    }\n    else\n    {\n        _2842 = _2833;\n    }\n    bool _2851;\n    if (!_2842)\n    {\n        _2851 = _2828.y < _2717.y;\n    }\n    else\n    {\n        _2851 = _2842;\n    }\n    bool _2860;\n    if (!_2851)\n    {\n        _2860 = _2828.y > _2717.w;\n    }\n    else\n    {\n        _2860 = _2851;\n    }\n    if (_2860)\n    {\n        return 1.0;\n    }\n    float _2866 = _2654.x;\n    float _2868;\n    if (_2866 > 0.0)\n    {\n        _2868 = _2866;\n    }\n    else\n    {\n        _2868 = 1.5 * _2734;\n    }\n    float2 param_9 = _2828;\n    float4 param_10 = _2717;\n    float param_11 = _2810 - (_2868 * (1.0 + (0.5 * _2781)));\n    float param_12 = _2734;\n    float param_13 = 1.0;\n    float param_14 = _2722.z * 0.25;\n    float param_15 = (_2734 * fast::min(_2781, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2813, _2722.z);\n    int param_17 = int(_2649.z + 0.5);\n    float param_18 = _2649.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2163, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2163, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3428 = _510.fa_ct_b.w > 0.5;\n    bool _3434;\n    if (_3428)\n    {\n        _3434 = _510.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3434 = _3428;\n    }\n    bool _3440;\n    if (_3434)\n    {\n        _3440 = _2163.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3440 = _3434;\n    }\n    if (_3440)\n    {\n        int param = (int(_2163.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3452 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3453 = _3452.z;\n        if (_3453 > 0.5)\n        {\n            traced = true;\n            float _3466 = dot(_510.fa_ct_fwd.xyz, world) + _510.fa_ct_fwd.w;\n            float _3472 = ((0.00200000009499490261077880859375 * _3466) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3478 = float4(world, 1.0);\n            float _3483 = dot(_510.fa_ct_vpw, _3478);\n            if (_3483 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3500 = float2(dot(_510.fa_ct_vpx, _3478), dot(_510.fa_ct_vpy, _3478)) / float2(_3483);\n                float _3505 = (_3500.x * 0.5) + 0.5;\n                float _3509;\n                if (_510.fa_ct_a.y > 0.5)\n                {\n                    _3509 = (_3500.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3509 = 0.5 - (_3500.y * 0.5);\n                }\n                bool _3525 = _3505 >= 0.0;\n                bool _3531;\n                if (_3525)\n                {\n                    _3531 = _3505 < 1.0;\n                }\n                else\n                {\n                    _3531 = _3525;\n                }\n                bool _3537;\n                if (_3531)\n                {\n                    _3537 = _3509 >= 0.0;\n                }\n                else\n                {\n                    _3537 = _3531;\n                }\n                bool _3543;\n                if (_3537)\n                {\n                    _3543 = _3509 < 1.0;\n                }\n                else\n                {\n                    _3543 = _3537;\n                }\n                if (_3543)\n                {\n                    int2 _3550 = int2(_510.fa_ct_a.zw);\n                    int2 _3561 = clamp(int2(float2(_3505, _3509) * _510.fa_ct_a.zw), int2(0), _3550 - int2(1));\n                    float _3565;\n                    if (_3453 < 1.5)\n                    {\n                        _3565 = 1.0;\n                    }\n                    else\n                    {\n                        _3565 = (_3453 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3580 = fa_screen_tex.read(uint2(_3561), 0);\n                    bool _3583 = _3580.w > 0.5;\n                    bool _3593;\n                    if (_3583)\n                    {\n                        _3593 = abs(_3466 - _3580.x) <= _3472;\n                    }\n                    else\n                    {\n                        _3593 = _3583;\n                    }\n                    if (_3593)\n                    {\n                        best = mod(floor(_3580.z / _3565), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3561 + int2(-1);\n                        int2 param_2 = _3550;\n                        float param_3 = _3466;\n                        float param_4 = _3472;\n                        float param_5 = _3565;\n                        float param_6 = best;\n                        float _3619 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3619;\n                        int2 param_7 = _3561 + int2(0, -1);\n                        int2 param_8 = _3550;\n                        float param_9 = _3466;\n                        float param_10 = _3472;\n                        float param_11 = _3565;\n                        float param_12 = _3619;\n                        float _3634 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3634;\n                        int2 param_13 = _3561 + int2(1, -1);\n                        int2 param_14 = _3550;\n                        float param_15 = _3466;\n                        float param_16 = _3472;\n                        float param_17 = _3565;\n                        float param_18 = _3634;\n                        float _3649 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3649;\n                        int2 param_19 = _3561 + int2(-1, 0);\n                        int2 param_20 = _3550;\n                        float param_21 = _3466;\n                        float param_22 = _3472;\n                        float param_23 = _3565;\n                        float param_24 = _3649;\n                        float _3664 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3664;\n                        int2 param_25 = _3561 + int2(1, 0);\n                        int2 param_26 = _3550;\n                        float param_27 = _3466;\n                        float param_28 = _3472;\n                        float param_29 = _3565;\n                        float param_30 = _3664;\n                        float _3679 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3679;\n                        int2 param_31 = _3561 + int2(-1, 1);\n                        int2 param_32 = _3550;\n                        float param_33 = _3466;\n                        float param_34 = _3472;\n                        float param_35 = _3565;\n                        float param_36 = _3679;\n                        float _3694 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3694;\n                        int2 param_37 = _3561 + int2(0, 1);\n                        int2 param_38 = _3550;\n                        float param_39 = _3466;\n                        float param_40 = _3472;\n                        float param_41 = _3565;\n                        float param_42 = _3694;\n                        float _3709 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3709;\n                        int2 param_43 = _3561 + int2(1);\n                        int2 param_44 = _3550;\n                        float param_45 = _3466;\n                        float param_46 = _3472;\n                        float param_47 = _3565;\n                        float param_48 = _3709;\n                        float _3724 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3724;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3727 = !traced;\n    bool _3734;\n    if (!_3727)\n    {\n        _3734 = _510.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3734 = _3727;\n    }\n    if (_3734)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _510, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2163, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2163)\n{\n    float _2153;\n    if (i == 0)\n    {\n        _2153 = _2163.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2169;\n        if (i == 1)\n        {\n            _2169 = _2163.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2177;\n            if (i == 2)\n            {\n                _2177 = _2163.fa_shadow_split.z;\n            }\n            else\n            {\n                _2177 = _2163.fa_shadow_split.w;\n            }\n            _2169 = _2177;\n        }\n        _2153 = _2169;\n    }\n    return _2153;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2163, texture2d<float> fa_shadow_tex)\n{\n    float _2456 = fast::max(_2163.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2461 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2467 = sqrt(1.0 - (_2461 * _2461));\n    float _2475 = fast::min(_2467 / fast::max(_2461, 0.20000000298023223876953125), 4.0);\n    float _2480;\n    if (_2163.fa_shadow_bias.y > 0.0)\n    {\n        _2480 = _2163.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2480 = 1.5 * _2163.fa_shadow_info[ci].x;\n    }\n    float4 _2505 = _2163.fa_shadow_mat[ci] * float4(world + (n * (_2480 * _2467)), 1.0);\n    float _2512 = _2505.x;\n    bool _2515 = _2512 < _2163.fa_shadow_rect[ci].x;\n    bool _2524;\n    if (!_2515)\n    {\n        _2524 = _2512 > _2163.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2524 = _2515;\n    }\n    bool _2533;\n    if (!_2524)\n    {\n        _2533 = _2505.y < _2163.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2533 = _2524;\n    }\n    bool _2542;\n    if (!_2533)\n    {\n        _2542 = _2505.y > _2163.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2542 = _2533;\n    }\n    bool _2549;\n    if (!_2542)\n    {\n        _2549 = _2505.z > 1.0;\n    }\n    else\n    {\n        _2549 = _2542;\n    }\n    if (_2549)\n    {\n        return -1.0;\n    }\n    float _2557;\n    if (_2163.fa_shadow_bias.x > 0.0)\n    {\n        _2557 = _2163.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2557 = 1.5 * _2163.fa_shadow_info[ci].x;\n    }\n    float2 param = _2505.xy;\n    float4 param_1 = _2163.fa_shadow_rect[ci];\n    float param_2 = _2505.z - ((_2557 * (1.0 + (0.5 * _2475))) / _2456);\n    float param_3 = _2163.fa_shadow_info[ci].x;\n    float param_4 = _2456;\n    float param_5 = _2456 * 0.25;\n    float param_6 = ((_2163.fa_shadow_info[ci].x * fast::min(_2475, 3.0)) * 0.5) / _2456;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2163.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2163.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2163, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _510, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2163, texture2d<float> fa_shadow_tex)\n{\n    if (_510.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _2935 = int(_2163.fa_shadow_cfg.x + 0.5);\n    if (_2935 < 1)\n    {\n        return 1.0;\n    }\n    float _2950 = dot(world - _2163.fa_shadow_eye.xyz, _2163.fa_shadow_fwd.xyz);\n    int param = _2935 - 1;\n    if (_2950 > fa_shadow_split_at(param, _2163))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _2962 = _2935 > 1;\n    bool _2969;\n    if (_2962)\n    {\n        _2969 = _2950 > _2163.fa_shadow_split.x;\n    }\n    else\n    {\n        _2969 = _2962;\n    }\n    if (_2969)\n    {\n        ci = 1;\n    }\n    bool _2973 = _2935 > 2;\n    bool _2980;\n    if (_2973)\n    {\n        _2980 = _2950 > _2163.fa_shadow_split.y;\n    }\n    else\n    {\n        _2980 = _2973;\n    }\n    if (_2980)\n    {\n        ci = 2;\n    }\n    bool _2984 = _2935 > 3;\n    bool _2991;\n    if (_2984)\n    {\n        _2991 = _2950 > _2163.fa_shadow_split.z;\n    }\n    else\n    {\n        _2991 = _2984;\n    }\n    if (_2991)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3002 = min(_2935, 4);\n    float _3043;\n    for (int c = ci; c < _3002; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3022 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2163, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3022;\n            break;\n        }\n        if (_3022 < 0.0)\n        {\n            continue;\n        }\n        s = _3022;\n        ci = c;\n        if (_2163.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3043 = fa_shadow_split_at(param_5, _2163);\n            }\n            else\n            {\n                _3043 = _2163.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3062 = _2163.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2163) - _3043, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_2950 - (fa_shadow_split_at(param_7, _2163) - _3062)) / _3062, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3094;\n        if ((ci + 1) < _2935)\n        {\n            _3094 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3094 = 1.0;\n        }\n        s = mix(s, _3094, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _510, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2163, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3202 = _510.fa_ct_b.y > 0.5;\n    bool _3208;\n    if (_3202)\n    {\n        _3208 = _510.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3208 = _3202;\n    }\n    if (_3208)\n    {\n        float _3222 = dot(_510.fa_ct_fwd.xyz, fa_world_pos) + _510.fa_ct_fwd.w;\n        float4 _3230 = float4(fa_world_pos, 1.0);\n        float _3236 = dot(_510.fa_ct_vpw, _3230);\n        if (_3236 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3255 = float2(dot(_510.fa_ct_vpx, _3230), dot(_510.fa_ct_vpy, _3230)) / float2(_3236);\n            float _3260 = (_3255.x * 0.5) + 0.5;\n            float _3264;\n            if (_510.fa_ct_a.y > 0.5)\n            {\n                _3264 = (_3255.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3264 = 0.5 - (_3255.y * 0.5);\n            }\n            bool _3280 = _3260 >= 0.0;\n            bool _3286;\n            if (_3280)\n            {\n                _3286 = _3260 < 1.0;\n            }\n            else\n            {\n                _3286 = _3280;\n            }\n            bool _3292;\n            if (_3286)\n            {\n                _3292 = _3264 >= 0.0;\n            }\n            else\n            {\n                _3292 = _3286;\n            }\n            bool _3298;\n            if (_3292)\n            {\n                _3298 = _3264 < 1.0;\n            }\n            else\n            {\n                _3298 = _3292;\n            }\n            if (_3298)\n            {\n                float4 _3323 = fa_screen_tex.read(uint2(clamp(int2(float2(_3260, _3264) * _510.fa_ct_a.zw), int2(0), int2(_510.fa_ct_a.zw) - int2(1))), 0);\n                bool _3326 = _3323.w > 0.5;\n                bool _3342;\n                if (_3326)\n                {\n                    _3342 = abs(_3222 - _3323.x) <= (((0.00200000009499490261077880859375 * _3222) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3342 = _3326;\n                }\n                if (_3342)\n                {\n                    rt_hit = true;\n                    rt_vis = _3323.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3349 = !rt_hit;\n    bool _3356;\n    if (!_3349)\n    {\n        _3356 = _510.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3356 = _3349;\n    }\n    if (_3356)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _510, fa_shadow_smp, gl_FragCoord, _2163, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3372;\n        if (_510.fa_ct_b.z > 0.5)\n        {\n            _3372 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3372 = rt_vis;\n        }\n        return _3372;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2163, texture2d<float> fa_screen_tex)\n{\n    bool _5189 = _510.fa_ct_a.x < 0.5;\n    bool _5196;\n    if (!_5189)\n    {\n        _5196 = _2163.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5196 = _5189;\n    }\n    if (_5196)\n    {\n        return 1.0;\n    }\n    int param = (int(_2163.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5209 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5210 = _5209.y;\n    float len = _5210;\n    if (_5210 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5222 = length(world - _510.fa_camera_pos.xyz);\n    float _5231 = 1.0 - smoothstep(0.5 * _510.fa_ct_b.x, _510.fa_ct_b.x, _5222);\n    if (_5231 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5237 = len;\n    float _5240 = fast::min(_5237, 0.89999997615814208984375 * dist);\n    len = _5240;\n    float _5245 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5222);\n    float _5250 = _5245 + (0.5 * _5240);\n    float3 _5256 = world + (gn * _5245);\n    float _5258 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _5319;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5273 = (float(k) + _5258) * 0.083333335816860198974609375;\n        float3 _5281 = _5256 + (l * (_5273 * len));\n        float4 _5287 = float4(_5281, 1.0);\n        float _5292 = dot(_510.fa_ct_vpw, _5287);\n        if (_5292 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5310 = float2(dot(_510.fa_ct_vpx, _5287), dot(_510.fa_ct_vpy, _5287)) / float2(_5292);\n        float _5314 = _5310.x * 0.5;\n        float _5315 = _5314 + 0.5;\n        if (_510.fa_ct_a.y > 0.5)\n        {\n            _5319 = (_5310.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5319 = 0.5 - (_5310.y * 0.5);\n        }\n        bool _5335 = _5315 < 0.0;\n        bool _5342;\n        if (!_5335)\n        {\n            _5342 = _5315 >= 1.0;\n        }\n        else\n        {\n            _5342 = _5335;\n        }\n        bool _5349;\n        if (!_5342)\n        {\n            _5349 = _5319 < 0.0;\n        }\n        else\n        {\n            _5349 = _5342;\n        }\n        bool _5356;\n        if (!_5349)\n        {\n            _5356 = _5319 >= 1.0;\n        }\n        else\n        {\n            _5356 = _5349;\n        }\n        if (_5356)\n        {\n            break;\n        }\n        float4 _5380 = fa_screen_tex.read(uint2(clamp(int2(float2(_5315, _5319) * _510.fa_ct_a.zw), int2(0), int2(_510.fa_ct_a.zw) - int2(1))), 0);\n        if (_5380.w < 0.5)\n        {\n            continue;\n        }\n        float _5398 = (dot(_510.fa_ct_fwd.xyz, _5281) + _510.fa_ct_fwd.w) - _5380.x;\n        if ((_5398 > _5245) && (_5398 < _5250))\n        {\n            occ = fast::max(occ, (1.0 - (_5273 * _5273)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5315, 0.5 - _5314), fast::min(_5319, 1.0 - _5319))));\n        }\n    }\n    return 1.0 - (occ * _5231);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2163, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _5530 = fa_baked_keep(param, _510, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_5530 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _510, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _5556 = fa_light_sample_n(param_2, param_3, param_4, _510, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _7751 = _5556.color;\n    float _7752 = _5556.attenuation;\n    float _7753 = _5556.shadow;\n    bool _5559 = _5556.type == 0;\n    if (_5559 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _5556.direction;\n        float _5570 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _510, fa_shadow_smp, gl_FragCoord, _2163, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _7753 = _5570;\n        _7751 *= _5570;\n    }\n    else\n    {\n        bool _5581 = _5556.type != 0;\n        bool _5587;\n        if (_5581)\n        {\n            _5587 = _7752 > 0.0;\n        }\n        else\n        {\n            _5587 = _5581;\n        }\n        if (_5587)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _510);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _5556.direction;\n            float _5606 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _510, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2163, fa_shadow_tex, fa_screen_tex);\n            _7753 = _5606;\n            _7751 *= _5606;\n        }\n    }\n    bool _5616 = _510.fa_ct_a.x > 0.5;\n    bool _5622;\n    if (_5616)\n    {\n        _5622 = _7752 > 0.0;\n    }\n    else\n    {\n        _5622 = _5616;\n    }\n    if (_5622)\n    {\n        float _5629;\n        if (_5559)\n        {\n            _5629 = 1000000000.0;\n        }\n        else\n        {\n            _5629 = _5556._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _5556.direction;\n        float param_18 = _5629;\n        float _5647 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _510, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2163, fa_screen_tex);\n        _7753 *= _5647;\n        _7751 *= _5647;\n    }\n    float _5660 = _7752;\n    float _5661 = _5660 * _5530;\n    _7752 = _5661;\n    float3 _5665 = _7751;\n    float3 _5666 = _5665 * _5530;\n    _7751 = _5666;\n    return LightSample{ _5556.direction, _5666, _5661, _7753, _5556._distance, _5556.type };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light(thread const int& n, thread const SurfaceInput& i, thread float& fa_rt_slope, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2163, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _5677 = n < 0;\n    bool _5684;\n    if (!_5677)\n    {\n        _5684 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _5684 = _5677;\n    }\n    if (_5684)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param, _510, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    LightSample _5699 = fa_light_shadowed(param_1, param_2, param_3, fa_rt_slope, _510, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2163, fa_shadow_tex, fa_world_pos, fa_screen_tex, fa_lm);\n    return _5699;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4423 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4431 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4434 = int(_4423);\n    int _4437 = int(_4431);\n    float _4447 = _4431 - float(_4437);\n    int _4503 = (_4434 * 9) + _4437;\n    int _4523 = ((_4434 + 1) * 9) + _4437;\n    return mix(mix(_4498[_4503], _4498[_4503 + 1], _4447), mix(_4498[_4523], _4498[_4523 + 1], _4447), _4423 - float(_4434));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _7582 = false;\n    float _7583 = 1.0;\n    float _7584 = 1.0;\n    float _7585 = 1.0;\n    float _7586 = 0.0;\n    float _7587 = 0.0;\n    float _7588 = 0.0;\n    float _7589 = 0.0;\n    float _7591 = 1.0;\n    bool _7592 = false;\n    float3 _7593 = float3(0.0);\n    float _7594 = 1.0;\n    float _7595 = 1.0;\n    float _7596 = 1.0;\n    float _7597 = 0.0;\n    float _7598 = 0.0;\n    float3 _7599 = float3(1.0, 0.0, 0.0);\n    float3 _7600 = float3(0.0, 0.0, 1.0);\n    float _7601 = 1.0;\n    float _7602 = 1.0;\n    bool _7603 = false;\n    float _7604 = 0.0;\n    float3 _7605 = float3(1.0, 0.0, 0.0);\n    float _7606 = 0.0;\n    float _7607 = 0.0;\n    float3 _7608 = float3(1.0);\n    float _7609 = 0.0;\n    float _4583 = fast::clamp(s.specular, 0.0, 1.0);\n    float _4587 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _4592 = (_4583 != 1.0) || (_4587 != 1.5);\n    bool _4601;\n    if (!_4592)\n    {\n        _4601 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _4601 = _4592;\n    }\n    if (_4601)\n    {\n        float _4609 = (_4587 - 1.0) / (_4587 + 1.0);\n        f0 = mix(fast::min(float3(_4609 * _4609) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _4583, s.albedo, float3(metallic));\n        _7583 = mix(_4583, 1.0, metallic);\n        _7582 = true;\n    }\n    float _4636 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_4636 > 0.0)\n    {\n        float _4644 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _7586 = _4636;\n        _7587 = _4644;\n        float _4651 = _4644 * _4644;\n        _7588 = _4651;\n        _7589 = _4651 * _4651;\n        float _4663 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _7591 = _4663;\n        _7584 = 1.0 - (_4636 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _4663, 0.0, 1.0), 5.0))));\n        _7582 = true;\n    }\n    float3 _4682 = fast::max(s.sheen_color, float3(0.0));\n    float _4691 = fast::max(_4682.x, fast::max(_4682.y, _4682.z));\n    if (_4691 > 0.0)\n    {\n        float _4699 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _7592 = true;\n        _7593 = _4682;\n        _7594 = _4699;\n        _7595 = _4699 * _4699;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _4699;\n        float _4716 = fa_sheen_albedo(param, param_1);\n        _7597 = _4716;\n        _7596 = 1.0 - fast::min(_4691 * _4716, 1.0);\n        _7582 = true;\n    }\n    _7585 = _7584 * _7596;\n    float _4735 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_4735 != 0.0)\n    {\n        float3 _4750 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _4750;\n        if (dot(_4750, _4750) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _4766 = t;\n        float3 _4767 = fast::normalize(_4766);\n        t = _4767;\n        float3 _4792 = fast::normalize((_4767 * cos(s.anisotropy_rotation)) + ((cross(n, _4767) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _7599 = _4792;\n        _7600 = cross(n, _4792);\n        float _4802 = roughness * roughness;\n        float _4808 = mix(_4802, 1.0, _4735 * _4735);\n        bool _4810 = _4735 > 0.0;\n        _7601 = _4810 ? _4808 : _4802;\n        _7602 = _4810 ? _4802 : _4808;\n        _7598 = _4735;\n        _7582 = true;\n    }\n    float _4827 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_4827 > 0.0)\n    {\n        float3 _4842 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _4842;\n        if (dot(_4842, _4842) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _4857 = t_1;\n        float3 _4858 = fast::normalize(_4857);\n        t_1 = _4858;\n        float3 _4867 = cross(n, _4858) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _7605 = fast::normalize((t_1 * s.hair_flow.x) + (_4867 * s.hair_flow.y));\n        }\n        else\n        {\n            _7605 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_4867 * sin(s.anisotropy_rotation)));\n        }\n        _7603 = true;\n        _7604 = _4827;\n        _7606 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _7607 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _7608 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _7609 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _4827;\n        _7582 = true;\n    }\n    return FaLayers{ short(_7582), _7583, _7584, _7585, _7586, _7587, _7588, _7589, i.world_normal, _7591, short(_7592), _7593, _7594, _7595, _7596, _7597, _7598, _7599, _7600, _7601, _7602, short(_7603), _7604, _7605, _7606, _7607, _7608, _7609 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4387 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4390 = _4387.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4390 * _4390, exp2((-9.27999973297119140625) * ndv)) * _4390) + _4387.y)) + _4387.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _3964 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _3971 = dot(by.xyz, fa_world_pos) + by.w;\n    float _3978 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _3984 = dot(bx.xyz, d);\n    float _3988 = dot(by.xyz, d);\n    float _3992 = dot(bz.xyz, d);\n    float _3998;\n    if (_3984 > 9.9999999747524270787835121154785e-07)\n    {\n        _3998 = (1.0 - _3964) / _3984;\n    }\n    else\n    {\n        float _4012;\n        if (_3984 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4012 = ((-1.0) - _3964) / _3984;\n        }\n        else\n        {\n            _4012 = 1000000015047466219876688855040.0;\n        }\n        _3998 = _4012;\n    }\n    float tx = _3998;\n    float _4029;\n    if (_3988 > 9.9999999747524270787835121154785e-07)\n    {\n        _4029 = (1.0 - _3971) / _3988;\n    }\n    else\n    {\n        float _4042;\n        if (_3988 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4042 = ((-1.0) - _3971) / _3988;\n        }\n        else\n        {\n            _4042 = 1000000015047466219876688855040.0;\n        }\n        _4029 = _4042;\n    }\n    float ty = _4029;\n    float _4058;\n    if (_3992 > 9.9999999747524270787835121154785e-07)\n    {\n        _4058 = (1.0 - _3978) / _3992;\n    }\n    else\n    {\n        float _4071;\n        if (_3992 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4071 = ((-1.0) - _3978) / _3992;\n        }\n        else\n        {\n            _4071 = 1000000015047466219876688855040.0;\n        }\n        _4058 = _4071;\n    }\n    float _4083 = tx;\n    float _4086 = (_4083 > 0.0) ? _4083 : 1000000015047466219876688855040.0;\n    tx = _4086;\n    float _4087 = ty;\n    float _4090 = (_4087 > 0.0) ? _4087 : 1000000015047466219876688855040.0;\n    ty = _4090;\n    float _4100 = fast::min(_4086, fast::min(_4090, (_4058 > 0.0) ? _4058 : 1000000015047466219876688855040.0));\n    if (_4100 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4116 = (fa_world_pos + (d * _4100)) - posw.xyz;\n    float3 _4121;\n    if (dot(_4116, _4116) > 1.0000000133514319600180897396058e-10)\n    {\n        _4121 = fast::normalize(_4116);\n    }\n    else\n    {\n        _4121 = d;\n    }\n    return _4121;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _3778 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _3781 = _3778.x;\n    float _3783 = _3778.z;\n    float2 e = float2(_3781, _3783);\n    if (_3778.y < 0.0)\n    {\n        e = float2((1.0 - abs(_3783)) * ((_3781 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_3781)) * ((_3783 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _3830;\n    if (lv == 0)\n    {\n        _3830 = 0.0;\n    }\n    else\n    {\n        _3830 = res + 2.0;\n    }\n    float _3840;\n    if (lv == 0)\n    {\n        _3840 = 0.0;\n    }\n    else\n    {\n        _3840 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_3830, _3840)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _3886;\n    if (res > 64.5)\n    {\n        _3886 = 5.0;\n    }\n    else\n    {\n        _3886 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _3901 = fast::clamp(rough, 0.0, 1.0) * (_3886 - 1.0);\n    int _3908 = int(fast::min(floor(_3901), _3886 - 2.0));\n    float _3913 = _3901 - float(_3908);\n    float3 param = d;\n    float2 _3917 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _3908;\n    float2 param_4 = _3917;\n    float3 _3927 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_3913 < 0.00200000009499490261077880859375)\n    {\n        return _3927;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _3908 + 1;\n    float2 param_8 = _3917;\n    return mix(_3927, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_3913));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _510)\n{\n    return 1.0 + (3.0 * fast::clamp(_510.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _510, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4147 = (1.0 - _510.fa_rpa_tile.w) - _510.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4151 = _4147 > 0.0005000000237487256526947021484375;\n    bool _4158;\n    if (_4151)\n    {\n        _4158 = _510.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4158 = _4151;\n    }\n    if (_4158)\n    {\n        float _4164 = rough * rough;\n        float _4195 = 0.60000002384185791015625 * _4164;\n        outc = mix(mix(_510.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_510.fa_env_horizon.xyz, _510.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4164)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4195, 0.0500000007450580596923828125 + _4195, d.y))), ((_510.fa_env_sky.xyz + _510.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4164 * 0.60000002384185791015625)) * _4147;\n    }\n    float4 _4261;\n    float4 _4282;\n    float4 _4296;\n    float4 _4310;\n    float4 _4324;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _510.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4147;\n        bool _4251;\n        if (_4151)\n        {\n            _4251 = _510.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4251 = _4151;\n        }\n        bool run = _4251;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4261 = _510.fa_rpa_tile;\n            }\n            else\n            {\n                _4261 = _510.fa_rpb_tile;\n            }\n            origin = _4261.xy;\n            res = _4261.z;\n            wgt = _4261.w;\n            run = _4261.w > 0.0;\n            if (t == 1)\n            {\n                _4282 = _510.fa_rpa_pos;\n            }\n            else\n            {\n                _4282 = _510.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4296 = _510.fa_rpa_bx;\n            }\n            else\n            {\n                _4296 = _510.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4310 = _510.fa_rpa_by;\n            }\n            else\n            {\n                _4310 = _510.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4324 = _510.fa_rpa_bz;\n            }\n            else\n            {\n                _4324 = _510.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4282;\n                float4 param_2 = _4296;\n                float4 param_3 = _4310;\n                float4 param_4 = _4324;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_510);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _510, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _4946 = cross(cross(L.ht, v), L.ht);\n        if (dot(_4946, _4946) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_4946), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _4974;\n            if (L.aniso >= 0.0)\n            {\n                _4974 = L.b;\n            }\n            else\n            {\n                _4974 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_4974, v), _4974), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5005 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5005.x) + (float3(L.f90) * _5005.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5075 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5075.x) + _5075.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _510, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _510, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _5136 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _5140 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _5151 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _5151;\n    float3 param_3 = i.view_dir;\n    float param_4 = _5136;\n    float param_5 = _5140;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_5136));\n    FaLayers _5168 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _5168;\n    float3 param_8 = _5151;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _5140;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _510, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lighting(thread const SurfaceInput& i, thread const Surface& s, thread float& fa_rt_slope, constant fa_mesh_fs_params& _510, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2163, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, texture2d<float> fa_probe_atlas, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local, constant fa_material& _5819)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(fa_cl_ndir, fa_cl_local); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _5768 = fa_light_unshadowed(param, param_1, _510, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _5776 = dot(_5768.color, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_5776 > bestPower)\n        {\n            bestPower = _5776;\n            best = n;\n        }\n    }\n    float3 lit = (_510.fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _5805 = fa_light(param_2, param_3, fa_rt_slope, _510, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2163, fa_shadow_tex, fa_world_pos, fa_screen_tex, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _5813;\n        if (dot(s.normal, _5805.direction) > 0.5)\n        {\n            _5813 = 1.0;\n        }\n        else\n        {\n            _5813 = _5819.dark;\n        }\n        lit += ((s.albedo * _5805.color) * _5813);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5, _510, fa_env_smp, fa_world_pos, fa_probe_atlas) * _5819.skyAmount);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2163)\n{\n    if (_2163.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3122 = int(_2163.fa_shadow_cfg.x + 0.5);\n    float _3132 = dot(world - _2163.fa_shadow_eye.xyz, _2163.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3137 = _3122 > 0;\n    bool _3146;\n    if (_3137)\n    {\n        int param = _3122 - 1;\n        _3146 = _3132 <= fa_shadow_split_at(param, _2163);\n    }\n    else\n    {\n        _3146 = _3137;\n    }\n    if (_3146)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3152 = _3122 > 1;\n        bool _3159;\n        if (_3152)\n        {\n            _3159 = _3132 > _2163.fa_shadow_split.x;\n        }\n        else\n        {\n            _3159 = _3152;\n        }\n        if (_3159)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3165 = _3122 > 2;\n        bool _3172;\n        if (_3165)\n        {\n            _3172 = _3132 > _2163.fa_shadow_split.y;\n        }\n        else\n        {\n            _3172 = _3165;\n        }\n        if (_3172)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3178 = _3122 > 3;\n        bool _3185;\n        if (_3178)\n        {\n            _3185 = _3132 > _2163.fa_shadow_split.z;\n        }\n        else\n        {\n            _3185 = _3178;\n        }\n        if (_3185)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _5912 = int2(frag) & int2(3);\n    int _5915 = _5912.x;\n    int _5918 = _5912.y;\n    int _5919 = _5918 & 1;\n    int _5932 = _5918 >> 1;\n    return (float((4 * ((2 * ((_5915 & 1) ^ _5919)) + _5919)) + ((2 * ((_5915 >> 1) ^ _5932)) + _5932)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _510, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _5955 = _510.fa_retro.z > 0.5;\n    if (_5955)\n    {\n        float3 param = c;\n        float3 _5960 = fa_linear_to_srgb(param);\n        c = _5960;\n    }\n    float _5965 = exp2(_510.fa_retro.x) - 1.0;\n    float _5970;\n    if (_510.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _5970 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _5970 = 0.5;\n    }\n    c = floor((c * _5965) + float3(_5970)) / float3(_5965);\n    if (_5955)\n    {\n        float3 param_2 = c;\n        float3 _5996 = fa_srgb_to_linear(param_2);\n        c = _5996;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _510 [[buffer(1)]], constant fa_material& _5819 [[buffer(5)]], constant fa_shadows& _2163 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_decal_tex [[texture(9)]], texture2d<float> fa_screen_tex [[texture(10)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    fa_inst_load();\n    float3 _7353 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _7353 = -_7353;\n    }\n    float2 param = in.fa_uv;\n    float2 _6976 = fa_retro_uv(param, _510, gl_FragCoord);\n    float3 _6986 = fast::normalize(_510.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _510, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _7353, in.fa_world_tangent, _6976, in.fa_vertex_color, _6986, short(gl_FrontFacing) };\n    Surface _6994 = fa_standard_surface(param_2, _510, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _7384 = _6994.albedo;\n    float _7385 = _6994.alpha;\n    float3 _7386 = _6994.normal;\n    float _7387 = _6994.metallic;\n    float _7388 = _6994.roughness;\n    float _7389 = _6994.occlusion;\n    float3 _7390 = _6994.emission;\n    float _7391 = _6994.clearcoat;\n    float _7392 = _6994.clearcoat_roughness;\n    float3 _7393 = _6994.sheen_color;\n    float _7394 = _6994.sheen_roughness;\n    float _7395 = _6994.anisotropy;\n    float _7396 = _6994.anisotropy_rotation;\n    float _7397 = _6994.specular;\n    float _7398 = _6994.ior;\n    float3 _7399 = _6994.specular_color;\n    float _7400 = _6994.transmission;\n    float _7401 = _6994.thickness;\n    float3 _7402 = _6994.attenuation_color;\n    float _7403 = _6994.attenuation_distance;\n    float _7404 = _6994.hair;\n    float _7405 = _6994.hair_shift;\n    float _7406 = _6994.hair_secondary_shift;\n    float3 _7407 = _6994.hair_secondary_color;\n    float _7408 = _6994.hair_wrap;\n    float2 _7409 = _6994.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _7353, in.fa_world_tangent, _6976, in.fa_vertex_color, _6986, short(gl_FrontFacing) };\n    Surface param_4 = _6994;\n    surface(param_3, param_4);\n    _7384 = param_4.albedo;\n    _7385 = param_4.alpha;\n    _7386 = param_4.normal;\n    _7387 = param_4.metallic;\n    _7388 = param_4.roughness;\n    _7389 = param_4.occlusion;\n    _7390 = param_4.emission;\n    _7391 = param_4.clearcoat;\n    _7392 = param_4.clearcoat_roughness;\n    _7393 = param_4.sheen_color;\n    _7394 = param_4.sheen_roughness;\n    _7395 = param_4.anisotropy;\n    _7396 = param_4.anisotropy_rotation;\n    _7397 = param_4.specular;\n    _7398 = param_4.ior;\n    _7399 = param_4.specular_color;\n    _7400 = param_4.transmission;\n    _7401 = param_4.thickness;\n    _7402 = param_4.attenuation_color;\n    _7403 = param_4.attenuation_distance;\n    _7404 = param_4.hair;\n    _7405 = param_4.hair_shift;\n    _7406 = param_4.hair_secondary_shift;\n    _7407 = param_4.hair_secondary_color;\n    _7408 = param_4.hair_wrap;\n    _7409 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _7353;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _510, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _7384 = param_7;\n    _7386 = param_8;\n    if (_510.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _7384, _7385, _7386, _7387, _7388, _7389, _7390, _7391, _7392, _7393, _7394, _7395, _7396, _7397, _7398, _7399, _7400, _7401, _7402, _7403, _7404, _7405, _7406, _7407, _7408, _7409 };\n        float3 param_10 = _7353;\n        fa_apply_weather(param_9, param_10, _510, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _7384 = param_9.albedo;\n        _7385 = param_9.alpha;\n        _7386 = param_9.normal;\n        _7387 = param_9.metallic;\n        _7388 = param_9.roughness;\n        _7389 = param_9.occlusion;\n        _7390 = param_9.emission;\n        _7391 = param_9.clearcoat;\n        _7392 = param_9.clearcoat_roughness;\n        _7393 = param_9.sheen_color;\n        _7394 = param_9.sheen_roughness;\n        _7395 = param_9.anisotropy;\n        _7396 = param_9.anisotropy_rotation;\n        _7397 = param_9.specular;\n        _7398 = param_9.ior;\n        _7399 = param_9.specular_color;\n        _7400 = param_9.transmission;\n        _7401 = param_9.thickness;\n        _7402 = param_9.attenuation_color;\n        _7403 = param_9.attenuation_distance;\n        _7404 = param_9.hair;\n        _7405 = param_9.hair_shift;\n        _7406 = param_9.hair_secondary_shift;\n        _7407 = param_9.hair_secondary_color;\n        _7408 = param_9.hair_wrap;\n        _7409 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_510.fa_emissive.w > 0.5)\n    {\n        result = _7384;\n    }\n    else\n    {\n        float3 _7045 = _7386;\n        float3 _7046 = fast::normalize(_7045);\n        _7386 = _7046;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _7353, in.fa_world_tangent, _6976, in.fa_vertex_color, _6986, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _7384, _7385, _7046, _7387, _7388, _7389, _7390, _7391, _7392, _7393, _7394, _7395, _7396, _7397, _7398, _7399, _7400, _7401, _7402, _7403, _7404, _7405, _7406, _7407, _7408, _7409 };\n        float3 _7057 = lighting(param_11, param_12, fa_rt_slope, _510, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2163, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, fa_probe_atlas, in.fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local, _5819);\n        result = _7057;\n    }\n    float3 _7061 = result;\n    float3 _7062 = _7061 + _7390;\n    result = _7062;\n    float3 param_13 = _7062;\n    float3 param_14 = in.fa_world_pos;\n    result = fa_shadow_debug(param_13, param_14, _2163);\n    bool _7071 = _510.fa_fog.w > 0.0;\n    bool _7078;\n    if (!_7071)\n    {\n        _7078 = _510.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _7078 = _7071;\n    }\n    if (_7078)\n    {\n        float3 _7087 = in.fa_world_pos - _510.fa_camera_pos.xyz;\n        float _7093 = dot(_7087, _510.fa_fog_c.xyz);\n        bool _7097 = _510.fa_fog_c.w > 0.5;\n        float _7098;\n        if (_7097)\n        {\n            _7098 = _7093;\n        }\n        else\n        {\n            _7098 = length(_7087);\n        }\n        float _7110 = _7098 - _510.fa_fog_b.x;\n        if (_7110 > 0.0)\n        {\n            float _7119 = _510.fa_fog.w * _7110;\n            float tau = _7119 * _7119;\n            if (_510.fa_fog_b.y > 0.0)\n            {\n                float _7135;\n                if (_7097)\n                {\n                    _7135 = in.fa_world_pos.y - (_510.fa_fog_c.y * _7093);\n                }\n                else\n                {\n                    _7135 = _510.fa_camera_pos.y;\n                }\n                float _7156 = mix(_7135, in.fa_world_pos.y, fast::clamp(_510.fa_fog_b.x / _7098, 0.0, 1.0));\n                float _7160 = in.fa_world_pos.y - _7156;\n                float _7165 = _7156 - _510.fa_fog_b.z;\n                float _7170 = in.fa_world_pos.y - _510.fa_fog_b.z;\n                bool _7173 = _7165 <= 0.0;\n                bool _7174 = !_7173;\n                bool _7180;\n                if (_7174)\n                {\n                    _7180 = _510.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7180 = _7173;\n                }\n                float _7181;\n                if (_7180)\n                {\n                    _7181 = _510.fa_fog_b.y;\n                }\n                else\n                {\n                    _7181 = _510.fa_fog_b.y * exp(-fast::min(_510.fa_fog_b.w * _7165, 80.0));\n                }\n                bool _7208;\n                if (_7174)\n                {\n                    _7208 = _510.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7208 = _7173;\n                }\n                float _7209;\n                if (_7208)\n                {\n                    _7209 = _510.fa_fog_b.y * _7165;\n                }\n                else\n                {\n                    _7209 = (_510.fa_fog_b.y * (1.0 - exp(-fast::min(_510.fa_fog_b.w * _7165, 80.0)))) / _510.fa_fog_b.w;\n                }\n                bool _7234 = _7170 <= 0.0;\n                bool _7241;\n                if (!_7234)\n                {\n                    _7241 = _510.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _7241 = _7234;\n                }\n                float _7242;\n                if (_7241)\n                {\n                    _7242 = _510.fa_fog_b.y * _7170;\n                }\n                else\n                {\n                    _7242 = (_510.fa_fog_b.y * (1.0 - exp(-fast::min(_510.fa_fog_b.w * _7170, 80.0)))) / _510.fa_fog_b.w;\n                }\n                float _7269;\n                if (abs(_7160) < 0.001000000047497451305389404296875)\n                {\n                    _7269 = _7181;\n                }\n                else\n                {\n                    _7269 = (_7242 - _7209) / _7160;\n                }\n                tau += (_7110 * fast::max(_7269, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_510.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_7098 - _510.fa_retro_b.x) / fast::max(_510.fa_retro_b.y - _510.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _510.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_510.fa_retro.x > 0.0)\n    {\n        float3 param_15 = result;\n        float3 _7339 = fa_retro_depth(param_15, _510, gl_FragCoord);\n        result = _7339;\n    }\n    out.fa_frag_color = float4(result, _7385);\n    return out;\n}\n\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2163",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5819",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _162 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_162 >> 16) & 255), float((_162 >> 8) & 255), float(_162 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _328, thread uint& gl_VertexIndex)\n{\n    int _331 = int(_328.fa_skin_info.y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    float4 _340 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _350)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _407;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        float4 _402 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _407 = _402.xy;\n        }\n        else\n        {\n            _407 = _402.zw;\n        }\n        int _425 = ((int(_407.x) * _350) + int(gl_VertexIndex)) * _367;\n        int param_2 = _425;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _407.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _425 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _407.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _425 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _407.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _484 = tangent;\n    float3 _486 = _484.xyz + dt;\n    tangent.x = _486.x;\n    tangent.y = _486.y;\n    tangent.z = _486.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _328, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _328, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _82)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _82.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _82)\n{\n    bool _90 = _82.fa_retro.x > 0.0;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        float2 _111 = float2(_82.fa_retro.x * _82.fa_retro.y, _82.fa_retro.x) * 0.5;\n        float4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        float2 _127 = (floor(((_112.xy / float2(_115)) * _111) + float2(0.5)) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _82)\n{\n    float2 _139;\n    if (_82.fa_retro.z > 0.5)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _82, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _518 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _82);\n    float3 _676 = _518.world_pos;\n    fa_world_pos = _676;\n    fa_world_normal = _518.world_normal;\n    fa_world_tangent = _518.world_tangent;\n    fa_vertex_color = _518.color;\n    float4 param_6 = _82.fa_view_proj * float4(_676, 1.0);\n    float4 _547 = fa_retro_snap(param_6, _82);\n    float2 param_7 = _518.uv;\n    float4 param_8 = _547;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _82);\n    gl_Position = _547;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _82 [[buffer(0)]], constant fa_skin& _328 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _328, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _82, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2163",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5819",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _149 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_149 >> 16) & 255), float((_149 >> 8) & 255), float(_149 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _309)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_309.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _338 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _338;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _338 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _338 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69)\n{\n    float3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * _69.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _69)\n{\n    bool _77 = _69.fa_retro.x > 0.0;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        float2 _98 = float2(_69.fa_retro.x * _69.fa_retro.y, _69.fa_retro.x) * 0.5;\n        float4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        float2 _114 = (floor(((_99.xy / float2(_102)) * _98) + float2(0.5)) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _69)\n{\n    float2 _126;\n    if (_69.fa_retro.z > 0.5)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _69, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _432 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _69);\n    float3 _587 = _432.world_pos;\n    fa_world_pos = _587;\n    fa_world_normal = _432.world_normal;\n    fa_world_tangent = _432.world_tangent;\n    fa_vertex_color = _432.color;\n    float4 param_6 = _69.fa_view_proj * float4(_587, 1.0);\n    float4 _461 = fa_retro_snap(param_6, _69);\n    float2 param_7 = _432.uv;\n    float4 param_8 = _461;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _69);\n    gl_Position = _461;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _69 [[buffer(0)]], constant fa_skin& _309 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _542 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _309);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _542;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _69, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2163",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5819",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _168 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_168 >> 16) & 255), float((_168 >> 8) & 255), float(_168 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _328, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _456 = int(_328.fa_skin_info.y);\n    if (_456 < 0)\n    {\n        return;\n    }\n    int param = _456;\n    float4 _465 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _471 = min(int(_465.x), 64);\n    int _475 = int(_465.y);\n    int _480 = max(int(_465.z), 1);\n    int _484 = int(_465.w);\n    int _487 = _484 & 1;\n    int _488 = 1 + _487;\n    int _492 = _488 + ((_484 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _475)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _532;\n    for (int i = 0; i < _471; i++)\n    {\n        int param_1 = (_456 + 1) + (i >> 1);\n        float4 _527 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _532 = _527.xy;\n        }\n        else\n        {\n            _532 = _527.zw;\n        }\n        int _550 = ((int(_532.x) * _475) + int(gl_VertexIndex)) * _492;\n        int param_2 = _550;\n        int param_3 = _480;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _532.y);\n        if (shading)\n        {\n            if (_487 != 0)\n            {\n                int param_4 = _550 + 1;\n                int param_5 = _480;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _532.y);\n            }\n            if ((_484 & 2) != 0)\n            {\n                int param_6 = _550 + _488;\n                int param_7 = _480;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _532.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _609 = tangent;\n    float3 _611 = _609.xyz + dt;\n    tangent.x = _611.x;\n    tangent.y = _611.y;\n    tangent.z = _611.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _328, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _328, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _328)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_328.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _357 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _357;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _357 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _357 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _88)\n{\n    float3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _88.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _88)\n{\n    bool _96 = _88.fa_retro.x > 0.0;\n    bool _103;\n    if (_96)\n    {\n        _103 = p.w > 0.0;\n    }\n    else\n    {\n        _103 = _96;\n    }\n    if (_103)\n    {\n        float2 _117 = float2(_88.fa_retro.x * _88.fa_retro.y, _88.fa_retro.x) * 0.5;\n        float4 _118 = p;\n        float _121 = p.w;\n        float _132 = p.w;\n        float2 _133 = (floor(((_118.xy / float2(_121)) * _117) + float2(0.5)) / _117) * _132;\n        p.x = _133.x;\n        p.y = _133.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _88)\n{\n    float2 _145;\n    if (_88.fa_retro.z > 0.5)\n    {\n        _145 = uv * p.w;\n    }\n    else\n    {\n        _145 = uv;\n    }\n    return _145;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _88, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _88);\n    float3 _813 = _643.world_pos;\n    fa_world_pos = _813;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = _88.fa_view_proj * float4(_813, 1.0);\n    float4 _672 = fa_retro_snap(param_6, _88);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _672;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _88);\n    gl_Position = _672;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _88 [[buffer(0)]], constant fa_skin& _328 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _328, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _773 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _328);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _773;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _88, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_510",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2163",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_5819",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _75)\n{\n    return _75.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _75)\n{\n    float3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * _75.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _75)\n{\n    bool _83 = _75.fa_retro.x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        float2 _104 = float2(_75.fa_retro.x * _75.fa_retro.y, _75.fa_retro.x) * 0.5;\n        float4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        float2 _120 = (floor(((_105.xy / float2(_108)) * _104) + float2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _75)\n{\n    float2 _132;\n    if (_75.fa_retro.z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _75, constant fa_vel_params& _343, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = _343.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now(_75);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _75);\n    float3 _607 = _362.world_pos;\n    float4 _373 = float4(_607, 1.0);\n    fa_world_pos = _607;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    float4 param_6 = _75.fa_view_proj * _373;\n    float4 _394 = fa_retro_snap(param_6, _75);\n    float2 param_7 = _362.uv;\n    float4 param_8 = _394;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _75);\n    fa_pre_depth = -(_75.fa_light_vp * _373).z;\n    fa_pre_r0 = float3(_75.fa_light_vp[0].x, _75.fa_light_vp[1].x, _75.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_75.fa_light_vp[0].y, _75.fa_light_vp[1].y, _75.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_75.fa_light_vp[0].z, _75.fa_light_vp[1].z, _75.fa_light_vp[2].z);\n    gl_Position = _394;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_347)\n    {\n        float4 _454 = float4(position, 1.0);\n        fa_vel_cur = float3((_343.fa_vel_vp * _373).xyw);\n        fa_vel_prev = float3((_343.fa_vel_prev_vp * float4((_607 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _454).xyz) - (model * _454).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _75 [[buffer(0)]], constant fa_vel_params& _343 [[buffer(2)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _75, _343, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _194, thread float4& gl_FragCoord)\n{\n    float2 _200;\n    if (_194.fa_retro_b.z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _61;\n    if (bool(i.front_facing))\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = fast::normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = fast::normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (bool(i.front_facing))\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _194, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_194.fa_env_horizon.w));\n    float param = _194.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _253 = fa_tex_fix(param_2, param_3);\n    float4 _988 = base_t;\n    _988.x = _253.x;\n    _988.y = _253.y;\n    _988.z = _253.z;\n    base_t = _988;\n    float4 _269 = (_988 * _194.fa_base_color) * i.vertex_color;\n    float3 _931 = i.world_normal;\n    float2 _954 = float2(0.0);\n    if (_194.fa_maps.z > 0.5)\n    {\n        float param_4 = _194.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_194.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_308 * 2.0) - float3(1.0);\n        bool _316 = _194.fa_layers_f.w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = _194.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _954 = m.xy;\n        }\n        else\n        {\n            float3 _332 = m;\n            float2 _334 = _332.xy * _194.fa_maps.x;\n            float3 _996 = _332;\n            _996.x = _334.x;\n            _996.y = _334.y;\n            m = _996;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _996;\n            _931 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_194.fa_env_horizon.w));\n    float param_10 = _194.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _365 = fa_tex_fix(param_12, param_13);\n    float4 _999 = mrt;\n    _999.x = _365.x;\n    _999.y = _365.y;\n    _999.z = _365.z;\n    mrt = _999;\n    float4 _397 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_194.fa_env_horizon.w));\n    float param_14 = _194.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_194.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _441 = fa_tex_fix(param_20, param_21);\n    float _936 = _194.fa_layers_a.x;\n    float _937 = _194.fa_layers_a.y;\n    float _940 = _194.fa_layers_a.z;\n    float _939 = _194.fa_layers_b.w;\n    float _942 = _194.fa_layers_c.x;\n    if (_194.fa_layers_c.z > 0.5)\n    {\n        if (mod(_194.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _936 *= _409.y;\n            _937 *= _409.z;\n            _939 *= _397.w;\n        }\n        if (_194.fa_layers_c.z > 1.5)\n        {\n            _940 *= mrt.x;\n            _942 *= mrt.w;\n        }\n    }\n    return Surface{ _269.xyz, _269.w, _931, fast::clamp(_194.fa_pbr.x * _365.z, 0.0, 1.0), fast::clamp(_194.fa_pbr.y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_194.fa_maps.y * (_409.x - 1.0)), _194.fa_emissive.xyz + (_194.fa_model_emissive.xyz * _441), _936, _937, _194.fa_layers_b.xyz, _939, _940, _194.fa_layers_a.w, _942, _194.fa_layers_c.y, _194.fa_layers_d.xyz, _194.fa_tr_a.x, _194.fa_tr_a.y, _194.fa_tr_b.xyz, _194.fa_tr_a.z, _194.fa_layers_e.x, _194.fa_layers_e.y, _194.fa_layers_e.z, _194.fa_layers_f.xyz, _194.fa_layers_e.w, _954 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _194 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    fa_inst_load();\n    float3 _802 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _802 = -_802;\n    }\n    float2 param = in.fa_uv;\n    float2 _601 = fa_retro_uv(param, _194, gl_FragCoord);\n    float3 _611 = fast::normalize(_194.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _802, in.fa_world_tangent, _601, in.fa_vertex_color, _611, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _802, in.fa_world_tangent, _601, in.fa_vertex_color, _611, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _194, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _626 = fast::normalize(param_3.normal);\n    float3 _641 = fast::normalize(float3(dot(in.fa_pre_r0, _626), dot(in.fa_pre_r1, _626), dot(in.fa_pre_r2, _626)));\n    float _653 = _641.z;\n    float2 e = _641.xy / float2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _696 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex)\n{\n    int _357 = int(_354.fa_skin_info.y);\n    if (_357 < 0)\n    {\n        return;\n    }\n    int param = _357;\n    float4 _366 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _372 = min(int(_366.x), 64);\n    int _376 = int(_366.y);\n    int _381 = max(int(_366.z), 1);\n    int _385 = int(_366.w);\n    int _388 = _385 & 1;\n    int _389 = 1 + _388;\n    int _393 = _389 + ((_385 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _376)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _433;\n    for (int i = 0; i < _372; i++)\n    {\n        int param_1 = (_357 + 1) + (i >> 1);\n        float4 _428 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _433 = _428.xy;\n        }\n        else\n        {\n            _433 = _428.zw;\n        }\n        int _451 = ((int(_433.x) * _376) + int(gl_VertexIndex)) * _393;\n        int param_2 = _451;\n        int param_3 = _381;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _433.y);\n        if (shading)\n        {\n            if (_388 != 0)\n            {\n                int param_4 = _451 + 1;\n                int param_5 = _381;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _433.y);\n            }\n            if ((_385 & 2) != 0)\n            {\n                int param_6 = _451 + _389;\n                int param_7 = _381;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _433.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _510 = tangent;\n    float3 _512 = _510.xyz + dt;\n    tangent.x = _512.x;\n    tangent.y = _512.y;\n    tangent.z = _512.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _105)\n{\n    return _105.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _105)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _105.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _105)\n{\n    bool _112 = _105.fa_retro.x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        float2 _133 = float2(_105.fa_retro.x * _105.fa_retro.y, _105.fa_retro.x) * 0.5;\n        float4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        float2 _149 = (floor(((_134.xy / float2(_137)) * _133) + float2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _105)\n{\n    float2 _161;\n    if (_105.fa_retro.z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _539 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _544 = min(int(_539.x), 64);\n    int _548 = int(_539.y);\n    int _553 = max(int(_539.z), 1);\n    int _557 = int(_539.w);\n    int _565 = (1 + (_557 & 1)) + ((_557 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _548)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _596;\n    for (int i = 0; i < _544; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _591 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _596 = _591.xy;\n        }\n        else\n        {\n            _596 = _591.zw;\n        }\n        int param_2 = ((int(_596.x) * _548) + int(gl_VertexIndex)) * _565;\n        int param_3 = _553;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _596.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex)\n{\n    int _632 = int(_354.fa_skin_info.z);\n    if (_632 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _632;\n    int param_1 = int(_354.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _105, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _354, thread uint& gl_VertexIndex, constant fa_vel_params& _738, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _742;\n    if (has_prev)\n    {\n        _742 = _738.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _742 = has_prev;\n    }\n    fa_vtime = fa_time_now(_105);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _757 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _105);\n    float3 _1018 = _757.world_pos;\n    float4 _768 = float4(_1018, 1.0);\n    fa_world_pos = _1018;\n    fa_world_normal = _757.world_normal;\n    fa_world_tangent = _757.world_tangent;\n    fa_vertex_color = _757.color;\n    float4 param_6 = _105.fa_view_proj * _768;\n    float4 _789 = fa_retro_snap(param_6, _105);\n    float2 param_7 = _757.uv;\n    float4 param_8 = _789;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _105);\n    fa_pre_depth = -(_105.fa_light_vp * _768).z;\n    fa_pre_r0 = float3(_105.fa_light_vp[0].x, _105.fa_light_vp[1].x, _105.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_105.fa_light_vp[0].y, _105.fa_light_vp[1].y, _105.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_105.fa_light_vp[0].z, _105.fa_light_vp[1].z, _105.fa_light_vp[2].z);\n    gl_Position = _789;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_742)\n    {\n        float4 _848 = float4(position, 1.0);\n        fa_vel_cur = float3((_738.fa_vel_vp * _768).xyw);\n        fa_vel_prev = float3((_738.fa_vel_prev_vp * float4((_1018 + (fa_prev_model(fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _848).xyz) - (model * _848).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _105 [[buffer(0)]], constant fa_vel_params& _738 [[buffer(2)]], constant fa_skin& _354 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _105, fa_pal_tex, fa_pal_smp, fa_morph_tex, _354, gl_VertexIndex, _738, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _338)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_338.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _366 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _366;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _366 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _366 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _95)\n{\n    return _95.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _95)\n{\n    float3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * _95.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _95)\n{\n    bool _102 = _95.fa_retro.x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        float2 _123 = float2(_95.fa_retro.x * _95.fa_retro.y, _95.fa_retro.x) * 0.5;\n        float4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        float2 _139 = (floor(((_124.xy / float2(_127)) * _123) + float2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _95)\n{\n    float2 _151;\n    if (_95.fa_retro.z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _338, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_338.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _486 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _486;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _486 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _486 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _338, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _805 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _338, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _805;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _95, sampler fa_pal_smp, constant fa_skin& _338, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _624, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _628;\n    if (has_prev)\n    {\n        _628 = _624.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _628 = has_prev;\n    }\n    fa_vtime = fa_time_now(_95);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _643 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _95);\n    float3 _913 = _643.world_pos;\n    float4 _654 = float4(_913, 1.0);\n    fa_world_pos = _913;\n    fa_world_normal = _643.world_normal;\n    fa_world_tangent = _643.world_tangent;\n    fa_vertex_color = _643.color;\n    float4 param_6 = _95.fa_view_proj * _654;\n    float4 _675 = fa_retro_snap(param_6, _95);\n    float2 param_7 = _643.uv;\n    float4 param_8 = _675;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _95);\n    fa_pre_depth = -(_95.fa_light_vp * _654).z;\n    fa_pre_r0 = float3(_95.fa_light_vp[0].x, _95.fa_light_vp[1].x, _95.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_95.fa_light_vp[0].y, _95.fa_light_vp[1].y, _95.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_95.fa_light_vp[0].z, _95.fa_light_vp[1].z, _95.fa_light_vp[2].z);\n    gl_Position = _675;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_628)\n    {\n        float4 _735 = float4(position, 1.0);\n        fa_vel_cur = float3((_624.fa_vel_vp * _654).xyw);\n        fa_vel_prev = float3((_624.fa_vel_prev_vp * float4((_913 + (fa_prev_model(fa_pal_smp, _338, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _735).xyz) - (model * _735).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _95 [[buffer(0)]], constant fa_vel_params& _624 [[buffer(2)]], constant fa_skin& _338 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _865 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _338);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _865;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _95, fa_pal_smp, _338, fa_prev_pal_tex, _624, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _609 = int(_362.fa_skin_info.y);\n    if (_609 < 0)\n    {\n        return;\n    }\n    int param = _609;\n    float4 _618 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _624 = min(int(_618.x), 64);\n    int _628 = int(_618.y);\n    int _633 = max(int(_618.z), 1);\n    int _637 = int(_618.w);\n    int _640 = _637 & 1;\n    int _641 = 1 + _640;\n    int _645 = _641 + ((_637 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _628)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _685;\n    for (int i = 0; i < _624; i++)\n    {\n        int param_1 = (_609 + 1) + (i >> 1);\n        float4 _680 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _685 = _680.xy;\n        }\n        else\n        {\n            _685 = _680.zw;\n        }\n        int _703 = ((int(_685.x) * _628) + int(gl_VertexIndex)) * _645;\n        int param_2 = _703;\n        int param_3 = _633;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _685.y);\n        if (shading)\n        {\n            if (_640 != 0)\n            {\n                int param_4 = _703 + 1;\n                int param_5 = _633;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _685.y);\n            }\n            if ((_637 & 2) != 0)\n            {\n                int param_6 = _703 + _641;\n                int param_7 = _633;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _685.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _762 = tangent;\n    float3 _764 = _762.xyz + dt;\n    tangent.x = _764.x;\n    tangent.y = _764.y;\n    tangent.z = _764.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _362, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_362.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _390 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _390;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _390 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _390 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _119)\n{\n    return _119.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _254 = cross(model[1].xyz, model[2].xyz);\n    float _258 = (dot(model[0].xyz, _254) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_254 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _258, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _258), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _126 = _119.fa_retro.x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        float2 _147 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        float2 _163 = (floor(((_148.xy / float2(_151)) * _147) + float2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _175;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_362.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _510 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _510;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _510 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _510 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _791 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _796 = min(int(_791.x), 64);\n    int _800 = int(_791.y);\n    int _805 = max(int(_791.z), 1);\n    int _809 = int(_791.w);\n    int _817 = (1 + (_809 & 1)) + ((_809 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _800)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _848;\n    for (int i = 0; i < _796; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _843 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _848 = _843.xy;\n        }\n        else\n        {\n            _848 = _843.zw;\n        }\n        int param_2 = ((int(_848.x) * _800) + int(gl_VertexIndex)) * _817;\n        int param_3 = _805;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _848.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _884 = int(_362.fa_skin_info.z);\n    if (_884 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _884;\n    int param_1 = int(_362.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1165 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _362, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1165) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, _362, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _119, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _362, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _985, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _989;\n    if (has_prev)\n    {\n        _989 = _985.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _989 = has_prev;\n    }\n    fa_vtime = fa_time_now(_119);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1004 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1291 = _1004.world_pos;\n    float4 _1015 = float4(_1291, 1.0);\n    fa_world_pos = _1291;\n    fa_world_normal = _1004.world_normal;\n    fa_world_tangent = _1004.world_tangent;\n    fa_vertex_color = _1004.color;\n    float4 param_6 = _119.fa_view_proj * _1015;\n    float4 _1036 = fa_retro_snap(param_6, _119);\n    float2 param_7 = _1004.uv;\n    float4 param_8 = _1036;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _119);\n    fa_pre_depth = -(_119.fa_light_vp * _1015).z;\n    fa_pre_r0 = float3(_119.fa_light_vp[0].x, _119.fa_light_vp[1].x, _119.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119.fa_light_vp[0].y, _119.fa_light_vp[1].y, _119.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119.fa_light_vp[0].z, _119.fa_light_vp[1].z, _119.fa_light_vp[2].z);\n    gl_Position = _1036;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_989)\n    {\n        float4 _1095 = float4(position, 1.0);\n        fa_vel_cur = float3((_985.fa_vel_vp * _1015).xyw);\n        fa_vel_prev = float3((_985.fa_vel_prev_vp * float4((_1291 + (fa_prev_model(fa_pal_tex, fa_pal_smp, _362, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1095).xyz) - (model * _1095).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_vel_params& _985 [[buffer(2)]], constant fa_skin& _362 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _362, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1247 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _362);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1247;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _119, fa_pal_tex, fa_pal_smp, _362, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _985, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 976,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_194",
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
