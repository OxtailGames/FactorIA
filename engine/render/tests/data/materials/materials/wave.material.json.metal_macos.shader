{
  "format": "factoria.shader/1",
  "engine": "0.58.0",
  "template": "9b09e70fe1827575aa806ca5f9a80f7b07c978fa514d3a4ed4fd6d5e16c15463",
  "slang": "metal_macos",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _206 = cross(model[1].xyz, model[2].xyz);\n    float _210 = (dot(model[0].xyz, _206) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_206 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _210, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _210), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _62, constant fa_material_vs& _170)\n{\n    v.world_pos.x += (_62.fa_time.x * _170.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _71 = _62.fa_retro.x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        float2 _92 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        float2 _108 = (floor(((_93.xy / float2(_96)) * _92) + float2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _120;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, constant fa_material_vs& _170, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float2 _435 = _294.uv;\n    VertexData param_6 = _294;\n    vertex0(param_6, _62, _170);\n    _435 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _62.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _327 = fa_retro_snap(param_7, _62);\n    float2 param_8 = _435;\n    float4 param_9 = _327;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _62);\n    gl_Position = _327;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], constant fa_material_vs& _170 [[buffer(4)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, _170, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _4930 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _670, thread float4& gl_FragCoord)\n{\n    float2 _8063;\n    if (_670.fa_retro_b.z > 0.5)\n    {\n        _8063 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8063 = uv;\n    }\n    return _8063;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1608 = _670.fa_cl_info.x < 0.0;\n    bool _1615;\n    if (!_1608)\n    {\n        _1615 = _670.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1615 = _1608;\n    }\n    bool _1623;\n    if (!_1615)\n    {\n        _1623 = _670.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1623 = _1615;\n    }\n    bool _1630;\n    if (!_1623)\n    {\n        _1630 = _670.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1630 = _1623;\n    }\n    bool _1637;\n    if (!_1630)\n    {\n        _1637 = _670.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1637 = _1630;\n    }\n    if (_1637)\n    {\n        return float4(0.0);\n    }\n    float4 _1647 = float4(world_pos, 1.0);\n    float _1653 = dot(_670.fa_cl_vpw, _1647);\n    if (!(_1653 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1675 = float2(dot(_670.fa_cl_vpx, _1647), dot(_670.fa_cl_vpy, _1647)) / float2(_1653);\n    int _1679 = int(_670.fa_cl_grid.x);\n    int _1683 = int(_670.fa_cl_grid.y);\n    int param = (int(_670.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_670.fa_cl_fwd.xyz, world_pos) + _670.fa_cl_fwd.w, _670.fa_cl_grid.w) / _670.fa_cl_grid.w) * _670.fa_cl_grid.z)), 0, int(_670.fa_cl_info.y) - 1) * _1683) + clamp(int(floor(((_1675.y * 0.5) + 0.5) * _670.fa_cl_grid.y)), 0, _1683 - 1)) * _1679)) + clamp(int(floor(((_1675.x * 0.5) + 0.5) * _670.fa_cl_grid.x)), 0, _1679 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1759 = fa_cluster_texel(param, _670, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1759.x), int(_1759.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6859 = dot(_670.fa_ct_fwd.xyz, world_pos) + _670.fa_ct_fwd.w;\n    float _6862 = fwidth(_6859);\n    bool _6865 = _670.fa_ct_b.y > 0.5;\n    bool _6872;\n    if (!_6865)\n    {\n        _6872 = _670.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6872 = _6865;\n    }\n    if (_6872)\n    {\n        fa_rt_slope = fast::min(1.5 * _6862, 0.100000001490116119384765625 * _6859);\n    }\n    fa_cl_ndir = int(_670.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6888 = fa_cluster_lookup(param, _670, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6888.x;\n    fa_cl_local = _6888.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8047 = fa_linear_to_srgb(param);\n        c = _8047;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8055 = fa_srgb_to_linear(param_1);\n            c = _8055;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _553;\n    if (bool(i.front_facing))\n    {\n        _553 = i.world_normal;\n    }\n    else\n    {\n        _553 = -i.world_normal;\n    }\n    float3 _577 = fast::normalize(i.world_tangent.xyz - (_553 * dot(_553, i.world_tangent.xyz)));\n    float3 _604 = fast::normalize(((_577 * m.x) + ((cross(_553, _577) * i.world_tangent.w) * m.y)) + (_553 * m.z));\n    float3 _607;\n    if (bool(i.front_facing))\n    {\n        _607 = _604;\n    }\n    else\n    {\n        _607 = -_604;\n    }\n    return _607;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _670, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n    float param = _670.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8195 = fa_tex_fix(param_2, param_3);\n    float4 _10716 = base_t;\n    _10716.x = _8195.x;\n    _10716.y = _8195.y;\n    _10716.z = _8195.z;\n    base_t = _10716;\n    float4 _8209 = (_10716 * _670.fa_base_color) * i.vertex_color;\n    float3 _10443 = i.world_normal;\n    float2 _10466 = float2(0.0);\n    if (_670.fa_maps.z > 0.5)\n    {\n        float param_4 = _670.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8244 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8244 * 2.0) - float3(1.0);\n        bool _8251 = _670.fa_layers_f.w > 0.5;\n        bool _8258;\n        if (_8251)\n        {\n            _8258 = _670.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8258 = _8251;\n        }\n        if (_8258)\n        {\n            _10466 = m.xy;\n        }\n        else\n        {\n            float3 _8267 = m;\n            float2 _8269 = _8267.xy * _670.fa_maps.x;\n            float3 _10724 = _8267;\n            _10724.x = _8269.x;\n            _10724.y = _8269.y;\n            m = _10724;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10724;\n            _10443 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n    float param_10 = _670.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8299 = fa_tex_fix(param_12, param_13);\n    float4 _10727 = mrt;\n    _10727.x = _8299.x;\n    _10727.y = _8299.y;\n    _10727.z = _8299.z;\n    mrt = _10727;\n    float4 _8329 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n    float param_14 = _670.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8329.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8340 = fa_tex_fix(param_16, param_17);\n    float param_18 = _670.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8372 = fa_tex_fix(param_20, param_21);\n    float _10448 = _670.fa_layers_a.x;\n    float _10449 = _670.fa_layers_a.y;\n    float _10452 = _670.fa_layers_a.z;\n    float _10451 = _670.fa_layers_b.w;\n    float _10454 = _670.fa_layers_c.x;\n    if (_670.fa_layers_c.z > 0.5)\n    {\n        if (mod(_670.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _10448 *= _8340.y;\n            _10449 *= _8340.z;\n            _10451 *= _8329.w;\n        }\n        if (_670.fa_layers_c.z > 1.5)\n        {\n            _10452 *= mrt.x;\n            _10454 *= mrt.w;\n        }\n    }\n    return Surface{ _8209.xyz, _8209.w, _10443, fast::clamp(_670.fa_pbr.x * _8299.z, 0.0, 1.0), fast::clamp(_670.fa_pbr.y * _8299.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_670.fa_maps.y * (_8340.x - 1.0)), _670.fa_emissive.xyz + (_670.fa_model_emissive.xyz * _8372), _10448, _10449, _670.fa_layers_b.xyz, _10451, _10452, _670.fa_layers_a.w, _10454, _670.fa_layers_c.y, _670.fa_layers_d.xyz, _670.fa_tr_a.x, _670.fa_tr_a.y, _670.fa_tr_b.xyz, _670.fa_tr_a.z, _670.fa_layers_e.x, _670.fa_layers_e.y, _670.fa_layers_e.z, _670.fa_layers_f.xyz, _670.fa_layers_e.w, _10466 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1839 = rect.zw - rect.xy;\n    float2 _1843 = _1839 * atlas;\n    float2 _1847 = ddx * _1843;\n    float2 _1851 = ddy * _1843;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1839)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1847, _1847), dot(_1851, _1851)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1884 = _670.fa_counts.y < 0.5;\n    bool _1891;\n    if (!_1884)\n    {\n        _1891 = _670.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1891 = _1884;\n    }\n    if (_1891)\n    {\n        return;\n    }\n    float3 _1897 = dfdx(world_pos);\n    float3 _1900 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1904 = fa_cluster_texel(param, _670, fa_light_tex, fa_shadow_smp);\n    int _1908 = int(_1904.w);\n    if (_1908 < 1)\n    {\n        return;\n    }\n    int _1918 = int(_670.fa_counts.y + 0.5);\n    int param_1 = _1918;\n    float4 _1922 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1925 = _1922.yz;\n    int _1929 = int(_1922.w);\n    int param_2 = _1918 + 1;\n    float4 _1934 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1935 = _1934.x;\n    int _1941 = int(_670.fa_counts.w + 0.5) - 1;\n    int _1945 = int(_1904.z);\n    float3 _2210;\n    for (int k = 0; k < _1908; k++)\n    {\n        int _1958 = _1945 + k;\n        int param_3 = _1929 + (_1958 >> 2);\n        int _1975 = (_1918 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1958 & 3]) * 7);\n        int param_4 = _1975 + 6;\n        float4 _1980 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1980.w + 0.5) >> _1941) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1975;\n        float4 _1995 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1975 + 1;\n        float4 _2000 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1975 + 2;\n        float4 _2005 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2008 = _1995.xyz;\n        float _2013 = dot(_2008, world_pos) + _1995.w;\n        float3 _2015 = _2000.xyz;\n        float _2020 = dot(_2015, world_pos) + _2000.w;\n        float3 _2022 = _2005.xyz;\n        float _2027 = dot(_2022, world_pos) + _2005.w;\n        bool _2032 = abs(_2013) > 0.5;\n        bool _2040;\n        if (!_2032)\n        {\n            _2040 = abs(_2020) > 0.5;\n        }\n        else\n        {\n            _2040 = _2032;\n        }\n        bool _2048;\n        if (!_2040)\n        {\n            _2048 = abs(_2027) > 0.5;\n        }\n        else\n        {\n            _2048 = _2040;\n        }\n        if (_2048)\n        {\n            continue;\n        }\n        float _2063 = fast::clamp(dot(geo_normal, fast::normalize(_2022)) * _1980.z, 0.0, 1.0);\n        if (_2063 <= 0.0)\n        {\n            continue;\n        }\n        float _2083 = (fast::clamp((0.5 - abs(_2027)) * 10.0, 0.0, 1.0) * _2063) * _1980.x;\n        float2 _2091 = float2(_2013 + 0.5, 0.5 - _2020);\n        float2 _2101 = float2(dot(_2008, _1897), dot(_2015, _1897));\n        float2 _2111 = float2(dot(_2008, _1900), dot(_2015, _1900));\n        int param_8 = _1975 + 5;\n        float4 _2116 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1975 + 3;\n        float4 _2121 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1975 + 4;\n        float4 _2126 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2116.xyz;\n        bool _2136 = _2121.z > _2121.x;\n        if (_2136)\n        {\n            float4 param_11 = _2121;\n            float2 param_12 = _2091;\n            float2 param_13 = _1925;\n            float2 param_14 = _2101;\n            float2 param_15 = _2111;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1935 > 0.5) && (_1935 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2162 = fa_dc_to_linear(param_16);\n                float4 _10543 = tx;\n                _10543.x = _2162.x;\n                _10543.y = _2162.y;\n                _10543.z = _2162.z;\n                tx = _10543;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2083 * tex_a) * _2116.w, 0.0, 1.0)));\n        if (_2126.z > _2126.x)\n        {\n            float4 param_17 = _2126;\n            float2 param_18 = _2091;\n            float2 param_19 = _1925;\n            float2 param_20 = _2101;\n            float2 param_21 = _2111;\n            float4 _2206 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1935 > 1.5)\n            {\n                float3 param_22 = _2206.xyz;\n                float3 _2216 = fa_dc_to_srgb(param_22);\n                _2210 = _2216;\n            }\n            else\n            {\n                _2210 = _2206.xyz;\n            }\n            float3 _2225 = (_2210 * 2.0) - float3(1.0);\n            float2 _2230 = _2225.xy * _1980.y;\n            float3 _2252 = (fast::normalize(_2008) * _2230.x) + (fast::normalize(_2015) * _2230.y);\n            float3 _2255 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2255, fast::normalize((_2255 * fast::max(_2225.z, 0.0500000007450580596923828125)) + (_2252 - (_2255 * dot(_2255, _2252)))), float3(fast::clamp(_2083 * (_2136 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4855 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4863 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4866 = int(_4855);\n    int _4869 = int(_4863);\n    float _4879 = _4863 - float(_4869);\n    int _4934 = (_4866 * 9) + _4869;\n    int _4954 = ((_4866 + 1) * 9) + _4869;\n    return mix(mix(_4930[_4934], _4930[_4934 + 1], _4879), mix(_4930[_4954], _4930[_4954 + 1], _4879), _4855 - float(_4866));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _10352 = false;\n    float _10353 = 1.0;\n    float _10354 = 1.0;\n    float _10355 = 1.0;\n    float _10356 = 0.0;\n    float _10357 = 0.0;\n    float _10358 = 0.0;\n    float _10359 = 0.0;\n    float _10361 = 1.0;\n    bool _10362 = false;\n    float3 _10363 = float3(0.0);\n    float _10364 = 1.0;\n    float _10365 = 1.0;\n    float _10366 = 1.0;\n    float _10367 = 0.0;\n    float _10368 = 0.0;\n    float3 _10369 = float3(1.0, 0.0, 0.0);\n    float3 _10370 = float3(0.0, 0.0, 1.0);\n    float _10371 = 1.0;\n    float _10372 = 1.0;\n    bool _10373 = false;\n    float _10374 = 0.0;\n    float3 _10375 = float3(1.0, 0.0, 0.0);\n    float _10376 = 0.0;\n    float _10377 = 0.0;\n    float3 _10378 = float3(1.0);\n    float _10379 = 0.0;\n    float _5014 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5018 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5023 = (_5014 != 1.0) || (_5018 != 1.5);\n    bool _5032;\n    if (!_5023)\n    {\n        _5032 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5032 = _5023;\n    }\n    if (_5032)\n    {\n        float _5040 = (_5018 - 1.0) / (_5018 + 1.0);\n        f0 = mix(fast::min(float3(_5040 * _5040) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5014, s.albedo, float3(metallic));\n        _10353 = mix(_5014, 1.0, metallic);\n        _10352 = true;\n    }\n    float _5067 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5067 > 0.0)\n    {\n        float _5075 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10356 = _5067;\n        _10357 = _5075;\n        float _5082 = _5075 * _5075;\n        _10358 = _5082;\n        _10359 = _5082 * _5082;\n        float _5094 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10361 = _5094;\n        _10354 = 1.0 - (_5067 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5094, 0.0, 1.0), 5.0))));\n        _10352 = true;\n    }\n    float3 _5113 = fast::max(s.sheen_color, float3(0.0));\n    float _5122 = fast::max(_5113.x, fast::max(_5113.y, _5113.z));\n    if (_5122 > 0.0)\n    {\n        float _5130 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10362 = true;\n        _10363 = _5113;\n        _10364 = _5130;\n        _10365 = _5130 * _5130;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5130;\n        float _5147 = fa_sheen_albedo(param, param_1);\n        _10367 = _5147;\n        _10366 = 1.0 - fast::min(_5122 * _5147, 1.0);\n        _10352 = true;\n    }\n    _10355 = _10354 * _10366;\n    float _5166 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5166 != 0.0)\n    {\n        float3 _5181 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5181;\n        if (dot(_5181, _5181) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5197 = t;\n        float3 _5198 = fast::normalize(_5197);\n        t = _5198;\n        float3 _5223 = fast::normalize((_5198 * cos(s.anisotropy_rotation)) + ((cross(n, _5198) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10369 = _5223;\n        _10370 = cross(n, _5223);\n        float _5233 = roughness * roughness;\n        float _5239 = mix(_5233, 1.0, _5166 * _5166);\n        bool _5241 = _5166 > 0.0;\n        _10371 = _5241 ? _5239 : _5233;\n        _10372 = _5241 ? _5233 : _5239;\n        _10368 = _5166;\n        _10352 = true;\n    }\n    float _5258 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5258 > 0.0)\n    {\n        float3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5288 = t_1;\n        float3 _5289 = fast::normalize(_5288);\n        t_1 = _5289;\n        float3 _5298 = cross(n, _5289) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10375 = fast::normalize((t_1 * s.hair_flow.x) + (_5298 * s.hair_flow.y));\n        }\n        else\n        {\n            _10375 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5298 * sin(s.anisotropy_rotation)));\n        }\n        _10373 = true;\n        _10374 = _5258;\n        _10376 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _10377 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10378 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _10379 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5258;\n        _10352 = true;\n    }\n    return FaLayers{ short(_10352), _10353, _10354, _10355, _10356, _10357, _10358, _10359, i.world_normal, _10361, short(_10362), _10363, _10364, _10365, _10366, _10367, _10368, _10369, _10370, _10371, _10372, short(_10373), _10374, _10375, _10376, _10377, _10378, _10379 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _670, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_670.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4022 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4022;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _670, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4668 = (1.0 - _670.fa_rpa_tile.w) - _670.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4673 = _670.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4668 > 0.0005000000237487256526947021484375)\n    {\n        if (_4673)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _670.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _670, fa_env_smp, fa_probe_atlas) * _4668;\n            }\n        }\n        else\n        {\n            amb = _670.fa_ambient.xyz * _4668;\n        }\n    }\n    bool _4724 = _670.fa_rpa_tile.w > 0.0;\n    if (_4724)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _670.fa_rpa_tile.xy;\n            float param_4 = _670.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _670, fa_env_smp, fa_probe_atlas) * _670.fa_rpa_tile.w);\n        }\n    }\n    bool _4755 = _670.fa_rpb_tile.w > 0.0;\n    if (_4755)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _670.fa_rpb_tile.xy;\n            float param_7 = _670.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _670, fa_env_smp, fa_probe_atlas) * _670.fa_rpb_tile.w);\n        }\n    }\n    if ((_4673 || _4724) || _4755)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4042 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4045 = _4042.x;\n    float _4047 = _4042.z;\n    float2 e = float2(_4045, _4047);\n    if (_4042.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4047)) * ((_4045 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4045)) * ((_4047 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _8495 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _8500 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _8505 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _8510 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _8513 = _8510.z < 0.5;\n    bool _8521;\n    if (!_8513)\n    {\n        _8521 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _8521 = _8513;\n    }\n    if (_8521)\n    {\n        return float3(0.0);\n    }\n    float _8528 = fast::max(_8495.w, 9.9999997473787516355514526367188e-05);\n    float3 _8531 = _8500.xyz;\n    float3 _8535 = _8495.xyz;\n    float3 _8539 = (fa_world_pos - _8535) / float3(_8528);\n    float3 _8548 = fast::min(_8539 + float3(0.5), (_8531 - float3(0.5)) - _8539);\n    float _8557 = fast::min(_8548.x, fast::min(_8548.y, _8548.z));\n    if (!(_8557 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _8572 = _8531 - float3(1.0);\n    float3 _8573 = fast::clamp(_8539, float3(0.0), _8572);\n    float3 _8581 = fast::min(floor(_8573), fast::max(_8531 - float3(2.0), float3(0.0)));\n    float3 _8585 = _8573 - _8581;\n    float3 _8596 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8528));\n    int _8601 = int(_8505.y + 0.5);\n    float _8606 = 0.3257350027561187744140625 * n.y;\n    float _8610 = 0.3257350027561187744140625 * n.z;\n    float _8614 = 0.3257350027561187744140625 * n.x;\n    float _8621 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8628 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8637 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8644 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8657 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _8664 = 8 + int(_8510.w);\n    float _8691;\n    float _8704;\n    float _8718;\n    for (int k = 0; k < _8664; k++)\n    {\n        float _8677 = float(k & 1);\n        float _8681 = float((k >> 1) & 1);\n        float _8685 = float((k >> 2) & 1);\n        if (_8677 > 0.5)\n        {\n            _8691 = _8585.x;\n        }\n        else\n        {\n            _8691 = 1.0 - _8585.x;\n        }\n        if (_8681 > 0.5)\n        {\n            _8704 = _8585.y;\n        }\n        else\n        {\n            _8704 = 1.0 - _8585.y;\n        }\n        if (_8685 > 0.5)\n        {\n            _8718 = _8585.z;\n        }\n        else\n        {\n            _8718 = 1.0 - _8585.z;\n        }\n        float _8728 = (_8691 * _8704) * _8718;\n        if (!(_8728 > 0.0))\n        {\n            continue;\n        }\n        float3 _8741 = fast::min(_8581 + float3(_8677, _8681, _8685), _8572);\n        int _8761 = int(((_8505.x + _8741.x) + (_8500.x * (_8741.y + (_8500.y * _8741.z)))) + 0.5);\n        float2 _8776 = float2(float(_8761 % _8601) * 10.0, 1024.0 + (float(_8761 / _8601) * 11.0));\n        float2 param_4 = _8776 + float2(9.5, 10.5);\n        float4 _8784 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _8787 = _8784.y < 0.5;\n        bool _8796;\n        if (!_8787)\n        {\n            _8796 = _8784.x > _8510.y;\n        }\n        else\n        {\n            _8796 = _8787;\n        }\n        if (_8796)\n        {\n            continue;\n        }\n        float3 _8808 = _8596 - (_8535 + (_8741 * _8528));\n        float _8811 = length(_8808);\n        float3 _8817 = _8808 / float3(fast::max(_8811, 9.9999997473787516355514526367188e-05));\n        float _8827 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_8817, n) + 1.0) * 0.5);\n        float w = _8728 * (_8827 * _8827);\n        float3 param_5 = _8817;\n        float2 param_6 = (_8776 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _8846 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _8853 = _8811 / fast::max(_8505.z, 9.9999997473787516355514526367188e-05);\n        float _8856 = _8846.x;\n        if (_8853 > _8856)\n        {\n            float _8869 = fast::max(_8846.y - (_8856 * _8856), 0.0);\n            float _8874 = _8853 - _8856;\n            float _8883 = _8869 / fast::max(_8869 + (_8874 * _8874), 9.9999999600419720025001879548654e-13);\n            w *= ((_8883 * _8883) * _8883);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _8776 + float2(0.5, 10.5);\n        float2 param_8 = _8776 + float2(1.5, 10.5);\n        float2 param_9 = _8776 + float2(2.5, 10.5);\n        float2 param_10 = _8776 + float2(3.5, 10.5);\n        float2 param_11 = _8776 + float2(4.5, 10.5);\n        float2 param_12 = _8776 + float2(5.5, 10.5);\n        float2 param_13 = _8776 + float2(6.5, 10.5);\n        float2 param_14 = _8776 + float2(7.5, 10.5);\n        float2 param_15 = _8776 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _8606)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _8610)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _8614)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _8621)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _8628)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _8637)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _8644)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _8657)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_8557 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9008;\n    if (_670.fa_gi.z > 0.5)\n    {\n        _9008 = _8510.x;\n    }\n    else\n    {\n        _9008 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_8505.w * _9008);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _9032 = fast::normalize(_670.fa_camera_pos.xyz - fa_world_pos);\n    int _9037 = int(_670.fa_gi.x + 0.5);\n    int _9042 = int(_670.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9042) && (k < 8); k++)\n    {\n        int param = _9037 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9032;\n        float3 _9067 = fa_gi_grid(param, param_1, param_2, param_3, _670, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9072 = param_3 * left;\n        acc += (_9067 * _9072);\n        left -= _9072;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_670.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9101 = fa_gi_light(param, param_1, _670, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9101;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _670, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_670.fa_gi_px.x > 0.5)\n    {\n        float4 _9143 = float4(fa_world_pos, 1.0);\n        float2 _9162 = float2(dot(_670.fa_ct_vpx, _9143), dot(_670.fa_ct_vpy, _9143)) / float2(fast::max(dot(_670.fa_ct_vpw, _9143), 9.9999997473787516355514526367188e-05));\n        float _9171;\n        if (_670.fa_ct_a.y > 0.5)\n        {\n            _9171 = (_9162.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9171 = 0.5 - (_9162.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_9162.x * 0.5) + 0.5, _9171) * _670.fa_ct_a.zw), int2(0), int2(_670.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_670.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _670.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _670, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_670.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _670, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_670.fa_cl_info.x) + int(_670.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _670, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _670)\n{\n    return li * ((_670.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _670) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6829;\n    if (fa_lm.z > 0.5)\n    {\n        _6829 = 0.0;\n    }\n    else\n    {\n        _6829 = 1.0 - fast::clamp(_670.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6840 = _6829 < 1.0;\n    bool _6846;\n    if (_6840)\n    {\n        int param = li;\n        _6846 = fa_light_baked(param, _670, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6846 = _6840;\n    }\n    return _6846 ? _6829 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _670) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _857 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _870 = (c - (ru * hx)) - p;\n        float3 _876 = ru * (2.0 * hx);\n        float _882 = fast::max(dot(_876, _876), 9.9999999392252902907785028219223e-09);\n        float _886 = dot(_870, _876);\n        float t = fast::clamp((-_886) / _882, 0.0, 1.0);\n        if (_857)\n        {\n            float _901 = dot(r, _876);\n            float _907 = _882 - (_901 * _901);\n            if (abs(_907) > (9.9999997473787516355514526367188e-06 * _882))\n            {\n                t = fast::clamp(((dot(r, _870) * _901) - _886) / _907, 0.0, 1.0);\n            }\n        }\n        return (p + _870) + (_876 * t);\n    }\n    float3 q = p;\n    float _939 = dot(r, axis);\n    bool _947;\n    if (_857)\n    {\n        _947 = abs(_939) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _947 = _857;\n    }\n    if (_947)\n    {\n        float _957 = dot(c - p, axis) / _939;\n        if (_957 > 0.0)\n        {\n            q = p + (r * _957);\n        }\n    }\n    float3 _970 = q - c;\n    float2 xy = float2(dot(_970, ru), dot(_970, uu));\n    if (shape > 0.5)\n    {\n        float _985 = length(xy);\n        if (_985 > hx)\n        {\n            xy *= (hx / _985);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _619 = abs(d);\n    float _621 = _619.x;\n    float _623 = _619.y;\n    bool _624 = _621 >= _623;\n    bool _632;\n    if (_624)\n    {\n        _632 = _621 >= _619.z;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    int _633;\n    if (_632)\n    {\n        _633 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _647;\n        if (_623 >= _619.z)\n        {\n            _647 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _647 = (d.z > 0.0) ? 4 : 5;\n        }\n        _633 = _647;\n    }\n    return _633;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _777 = dot(d, right);\n    float _781 = dot(d, up);\n    float _792;\n    if (((_777 * _777) + (_781 * _781)) > 1.0000000133514319600180897396058e-10)\n    {\n        _792 = precise::atan2(_781, _777) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _792 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_792 - floor(_792)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1023 = fa_light_base(param, _670);\n    bool _1027 = _670.fa_ambient.w > 4.5;\n    int param_1 = _1023;\n    float4 _1031 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1023 + 1;\n    float4 _1036 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1039 = _1036.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1051 = _1027 && (_1039 > 2.5);\n    fa_light_is_area = _1051;\n    bool _1053 = _1039 < 0.5;\n    float3 l;\n    if (_1053)\n    {\n        l = fast::normalize(_1031.xyz);\n        if (_1027)\n        {\n            int param_3 = _1023 + 6;\n            float4 _1067 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1067.z > 0.5)\n            {\n                int param_4 = _1023 + 4;\n                float4 _1077 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1023 + 5;\n                float4 _1082 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1067.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1077.xyz) * _1077.w, (-dot(world_pos, _1082.xyz)) * _1082.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1112 = _1031.xyz;\n        float3 _1114 = _1112 - world_pos;\n        float3 to_light = _1114;\n        float _1117 = length(_1114);\n        float reach = _1117;\n        bool front = true;\n        if (_1051)\n        {\n            int param_8 = _1023 + 7;\n            reach = fast::max(_1117 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1023 + 4;\n            float4 _1141 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1023 + 5;\n            float4 _1146 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1023 + 6;\n            float4 _1151 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1152 = _1151.w;\n            int param_12 = _1023 + 2;\n            float3 _1159 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1161 = _1152 > 1.5;\n            bool _1169;\n            if (!_1161)\n            {\n                _1169 = dot(_1159, to_light) < 0.0;\n            }\n            else\n            {\n                _1169 = _1161;\n            }\n            front = _1169;\n            float3 r = float3(0.0);\n            float3 _1178 = _670.fa_camera_pos.xyz - world_pos;\n            bool _1182 = dot(n, n) > 0.5;\n            bool _1190;\n            if (_1182)\n            {\n                _1190 = dot(_1178, _1178) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1190 = _1182;\n            }\n            if (_1190)\n            {\n                r = reflect(-fast::normalize(_1178), fast::normalize(n));\n            }\n            float3 param_13 = _1112;\n            float3 param_14 = _1159;\n            float3 param_15 = _1141.xyz;\n            float3 param_16 = _1146.xyz;\n            float param_17 = _1141.w;\n            float param_18 = _1146.w;\n            float param_19 = _1152;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1226 = length(to_light);\n        dist = _1226;\n        l = to_light / float3(fast::max(_1226, 9.9999997473787516355514526367188e-05));\n        float _1240 = reach / fast::max(_1031.w, 0.001000000047497451305389404296875);\n        float _1246 = fast::clamp(1.0 - (_1240 * _1240), 0.0, 1.0);\n        float _1248;\n        if (front)\n        {\n            _1248 = _1246 * _1246;\n        }\n        else\n        {\n            _1248 = 0.0;\n        }\n        atten = _1248;\n        bool _1259 = _1039 < 2.5;\n        if ((_1039 > 1.5) && _1259)\n        {\n            int param_22 = _1023 + 2;\n            float4 _1267 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1277 = _1267.w;\n            int param_23 = _1023 + 3;\n            float4 _1282 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1283 = _1282.x;\n            float cos_inner = _1283;\n            if (_1283 > 1.5)\n            {\n                cos_inner = mix(_1277, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1277, cos_inner, dot(-l, fast::normalize(_1267.xyz)));\n        }\n        if (_1027 && (_1039 < 1.5))\n        {\n            int param_24 = _1023 + 6;\n            float4 _1307 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1307.z > 0.5)\n            {\n                float3 _1315 = -to_light;\n                int param_25 = _1023 + 4;\n                int param_26 = _1023 + 5;\n                float3 _1329 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1333 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1342 = float3(dot(_1315, _1329), dot(_1315, _1333), dot(_1315, cross(_1329, _1333)));\n                float3 param_27 = _1342;\n                int _1346 = fa_cube_face(param_27);\n                int param_28 = _1346;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1373 = float2(dot(_1342, cross(param_29, param_30)), dot(_1342, param_30)) / float2(fast::max(dot(_1342, param_29), 9.9999997473787516355514526367188e-05));\n                int _1377 = _1346 / 3;\n                float2 param_31 = _1307.xy + (float2(float(_1346 - (_1377 * 3)), float(_1377)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1373.x), 0.5 - (0.5 * _1373.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1023 + 7;\n            float4 _1407 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1407.z > 0.5)\n            {\n                int param_34 = _1023 + 2;\n                int param_35 = _1023 + 4;\n                int param_36 = _1023 + 5;\n                float2 param_37 = _1407.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1027 && _1259)\n            {\n                int param_42 = _1023 + 6;\n                float4 _1454 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1023 + 7;\n                float4 _1459 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1462 = _1454.z > 0.5;\n                bool _1469;\n                if (!_1462)\n                {\n                    _1469 = _1459.z > 0.5;\n                }\n                else\n                {\n                    _1469 = _1462;\n                }\n                if (_1469)\n                {\n                    int param_44 = _1023 + 2;\n                    float4 _1476 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1480 = fast::normalize(_1476.xyz);\n                    int param_45 = _1023 + 4;\n                    float4 _1485 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1023 + 5;\n                    float4 _1490 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1462)\n                    {\n                        float3 _1498 = -to_light;\n                        float _1505 = _1476.w;\n                        float _1521 = 0.5 / fast::max(dot(_1498, _1480) * (sqrt(fast::max(1.0 - (_1505 * _1505), 0.0)) / fast::max(_1505, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1454.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1498, _1485.xyz) * _1521), 0.5 - (dot(_1498, _1490.xyz) * _1521));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1459.z > 0.5)\n                    {\n                        float2 param_49 = _1459.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1480;\n                        float3 param_52 = _1485.xyz;\n                        float3 param_53 = _1490.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10340 = _1036.xyz * atten;\n    if (_1027)\n    {\n        _10340 *= fa_light_tint;\n    }\n    int _1590;\n    if (_1053)\n    {\n        _1590 = 0;\n    }\n    else\n    {\n        _1590 = ((_1039 > 1.5) && (_1039 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _10340, atten, 1.0, dist, _1590 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2332)\n{\n    float _2322;\n    if (i == 0)\n    {\n        _2322 = _2332.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2338;\n        if (i == 1)\n        {\n            _2338 = _2332.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2346;\n            if (i == 2)\n            {\n                _2346 = _2332.fa_shadow_split.z;\n            }\n            else\n            {\n                _2346 = _2332.fa_shadow_split.w;\n            }\n            _2338 = _2346;\n        }\n        _2322 = _2338;\n    }\n    return _2322;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2379 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2383;\n    if (conv.x < 0.5)\n    {\n        _2383 = _2379;\n    }\n    else\n    {\n        _2383 = (conv.y * conv.z) / (conv.z - (_2379 * (conv.z - conv.y)));\n    }\n    return _2383;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2429 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2435 = float2(cos(_2429), sin(_2429));\n    float2 dir = _2435;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2444;\n        if (k < 0.0)\n        {\n            _2444 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2444 = k;\n        }\n        float _2463 = fast::clamp((_2444 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2482 = sqrt((float(i) + 0.5) * 0.0625) * _2463;\n            float2 param_3 = uv + (dir * (_2332.fa_shadow_bias.zw * _2482));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2496 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2496 < (zr - (_2482 * plane)))\n            {\n                sum += _2496;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2524 = sum / cnt;\n        float _2534;\n        if (k < 0.0)\n        {\n            _2534 = (-k) / fast::max(_2524, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2534 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2524, 0.0) * unit) * _2534) / texel_m, 1.5, 16.0);\n        dir = _2435;\n    }\n    float lit = 0.0;\n    int _2560 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2560; i_1++)\n    {\n        float _2579 = sqrt((float(i_1) + 0.5) / float(_2560)) * radius;\n        float2 param_7 = uv + (dir * (_2332.fa_shadow_bias.zw * _2579));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2579 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2560);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex)\n{\n    float _2625 = fast::max(_2332.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2630 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2636 = sqrt(1.0 - (_2630 * _2630));\n    float _2644 = fast::min(_2636 / fast::max(_2630, 0.20000000298023223876953125), 4.0);\n    float _2649;\n    if (_2332.fa_shadow_bias.y > 0.0)\n    {\n        _2649 = _2332.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2649 = 1.5 * _2332.fa_shadow_info[ci].x;\n    }\n    float4 _2674 = _2332.fa_shadow_mat[ci] * float4(world + (n * (_2649 * _2636)), 1.0);\n    float _2681 = _2674.x;\n    bool _2684 = _2681 < _2332.fa_shadow_rect[ci].x;\n    bool _2693;\n    if (!_2684)\n    {\n        _2693 = _2681 > _2332.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2693 = _2684;\n    }\n    bool _2702;\n    if (!_2693)\n    {\n        _2702 = _2674.y < _2332.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2702 = _2693;\n    }\n    bool _2711;\n    if (!_2702)\n    {\n        _2711 = _2674.y > _2332.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2711 = _2702;\n    }\n    bool _2718;\n    if (!_2711)\n    {\n        _2718 = _2674.z > 1.0;\n    }\n    else\n    {\n        _2718 = _2711;\n    }\n    if (_2718)\n    {\n        return -1.0;\n    }\n    float _2726;\n    if (_2332.fa_shadow_bias.x > 0.0)\n    {\n        _2726 = _2332.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2726 = 1.5 * _2332.fa_shadow_info[ci].x;\n    }\n    float2 param = _2674.xy;\n    float4 param_1 = _2332.fa_shadow_rect[ci];\n    float param_2 = _2674.z - ((_2726 * (1.0 + (0.5 * _2644))) / _2625);\n    float param_3 = _2332.fa_shadow_info[ci].x;\n    float param_4 = _2625;\n    float param_5 = _2625 * 0.25;\n    float param_6 = ((_2332.fa_shadow_info[ci].x * fast::min(_2644, 3.0)) * 0.5) / _2625;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2332.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2332.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _670, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex)\n{\n    if (_670.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3104 = int(_2332.fa_shadow_cfg.x + 0.5);\n    if (_3104 < 1)\n    {\n        return 1.0;\n    }\n    float _3119 = dot(world - _2332.fa_shadow_eye.xyz, _2332.fa_shadow_fwd.xyz);\n    int param = _3104 - 1;\n    if (_3119 > fa_shadow_split_at(param, _2332))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3131 = _3104 > 1;\n    bool _3138;\n    if (_3131)\n    {\n        _3138 = _3119 > _2332.fa_shadow_split.x;\n    }\n    else\n    {\n        _3138 = _3131;\n    }\n    if (_3138)\n    {\n        ci = 1;\n    }\n    bool _3142 = _3104 > 2;\n    bool _3149;\n    if (_3142)\n    {\n        _3149 = _3119 > _2332.fa_shadow_split.y;\n    }\n    else\n    {\n        _3149 = _3142;\n    }\n    if (_3149)\n    {\n        ci = 2;\n    }\n    bool _3153 = _3104 > 3;\n    bool _3160;\n    if (_3153)\n    {\n        _3160 = _3119 > _2332.fa_shadow_split.z;\n    }\n    else\n    {\n        _3160 = _3153;\n    }\n    if (_3160)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3171 = min(_3104, 4);\n    float _3212;\n    for (int c = ci; c < _3171; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3191 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3191;\n            break;\n        }\n        if (_3191 < 0.0)\n        {\n            continue;\n        }\n        s = _3191;\n        ci = c;\n        if (_2332.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3212 = fa_shadow_split_at(param_5, _2332);\n            }\n            else\n            {\n                _3212 = _2332.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3231 = _2332.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2332) - _3212, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3119 - (fa_shadow_split_at(param_7, _2332) - _3231)) / _3231, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3263;\n        if ((ci + 1) < _3104)\n        {\n            _3263 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3263 = 1.0;\n        }\n        s = mix(s, _3263, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _670, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3371 = _670.fa_ct_b.y > 0.5;\n    bool _3377;\n    if (_3371)\n    {\n        _3377 = _670.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3377 = _3371;\n    }\n    if (_3377)\n    {\n        float _3391 = dot(_670.fa_ct_fwd.xyz, fa_world_pos) + _670.fa_ct_fwd.w;\n        float4 _3399 = float4(fa_world_pos, 1.0);\n        float _3405 = dot(_670.fa_ct_vpw, _3399);\n        if (_3405 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3424 = float2(dot(_670.fa_ct_vpx, _3399), dot(_670.fa_ct_vpy, _3399)) / float2(_3405);\n            float _3429 = (_3424.x * 0.5) + 0.5;\n            float _3433;\n            if (_670.fa_ct_a.y > 0.5)\n            {\n                _3433 = (_3424.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3433 = 0.5 - (_3424.y * 0.5);\n            }\n            bool _3449 = _3429 >= 0.0;\n            bool _3455;\n            if (_3449)\n            {\n                _3455 = _3429 < 1.0;\n            }\n            else\n            {\n                _3455 = _3449;\n            }\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3433 >= 0.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3433 < 1.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            if (_3467)\n            {\n                float4 _3492 = fa_screen_tex.read(uint2(clamp(int2(float2(_3429, _3433) * _670.fa_ct_a.zw), int2(0), int2(_670.fa_ct_a.zw) - int2(1))), 0);\n                bool _3495 = _3492.w > 0.5;\n                bool _3511;\n                if (_3495)\n                {\n                    _3511 = abs(_3391 - _3492.x) <= (((0.00200000009499490261077880859375 * _3391) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3511 = _3495;\n                }\n                if (_3511)\n                {\n                    rt_hit = true;\n                    rt_vis = _3492.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3518 = !rt_hit;\n    bool _3525;\n    if (!_3518)\n    {\n        _3525 = _670.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3525 = _3518;\n    }\n    if (_3525)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _670, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3541;\n        if (_670.fa_ct_b.z > 0.5)\n        {\n            _3541 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3541 = rt_vis;\n        }\n        return _3541;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3564 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3567 = _3564.w > 0.5;\n    bool _3577;\n    if (_3567)\n    {\n        _3577 = abs(d - _3564.x) <= tol;\n    }\n    else\n    {\n        _3577 = _3567;\n    }\n    if (_3577)\n    {\n        best = fast::min(best, mod(floor(_3564.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex)\n{\n    bool _2784 = _670.fa_pbr.z < 0.5;\n    bool _2791;\n    if (!_2784)\n    {\n        _2791 = _2332.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2791 = _2784;\n    }\n    if (_2791)\n    {\n        return 1.0;\n    }\n    int param = (int(_2332.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2804 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2805 = _2804.x;\n    if (_2805 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2814 = int(_2805 + 0.5);\n    int param_1 = _2814;\n    float4 _2818 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2814 + 1;\n    float4 _2823 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2826 = _2818.y;\n    if (_2826 > 0.0)\n    {\n        float _2843 = 1.0 - smoothstep(0.75 * _2826, _2826, length(world - _2332.fa_shadow_eye.xyz));\n        fade = _2843;\n        if (_2843 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2818.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2867 = (_2814 + 2) + (face * 6);\n    int param_4 = _2867;\n    int param_5 = _2867 + 1;\n    int param_6 = _2867 + 3;\n    float4 _2881 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2867 + 4;\n    float4 _2886 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2867 + 5;\n    float4 _2891 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2903 = _2891.x * fast::max(dot(_2881, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2908 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2931 = fast::clamp(dot(n, _2881.xyz), -1.0, 1.0);\n    float _2950 = fast::min(sqrt(1.0 - (_2931 * _2931)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2881, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2953 = _2823.y;\n    float _2955;\n    if (_2953 > 0.0)\n    {\n        _2955 = _2953;\n    }\n    else\n    {\n        _2955 = 1.5 * _2903;\n    }\n    float4 _2975 = float4(world + (n * (_2955 * sqrt(1.0 - (_2908 * _2908)))), 1.0);\n    float _2979 = dot(_2881, _2975);\n    float _2982 = _2891.y;\n    if (_2979 < _2982)\n    {\n        return 1.0;\n    }\n    float2 _2997 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2975), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2975)) / float2(_2979);\n    float _2999 = _2997.x;\n    bool _3002 = _2999 < _2886.x;\n    bool _3011;\n    if (!_3002)\n    {\n        _3011 = _2999 > _2886.z;\n    }\n    else\n    {\n        _3011 = _3002;\n    }\n    bool _3020;\n    if (!_3011)\n    {\n        _3020 = _2997.y < _2886.y;\n    }\n    else\n    {\n        _3020 = _3011;\n    }\n    bool _3029;\n    if (!_3020)\n    {\n        _3029 = _2997.y > _2886.w;\n    }\n    else\n    {\n        _3029 = _3020;\n    }\n    if (_3029)\n    {\n        return 1.0;\n    }\n    float _3035 = _2823.x;\n    float _3037;\n    if (_3035 > 0.0)\n    {\n        _3037 = _3035;\n    }\n    else\n    {\n        _3037 = 1.5 * _2903;\n    }\n    float2 param_9 = _2997;\n    float4 param_10 = _2886;\n    float param_11 = _2979 - (_3037 * (1.0 + (0.5 * _2950)));\n    float param_12 = _2903;\n    float param_13 = 1.0;\n    float param_14 = _2891.z * 0.25;\n    float param_15 = (_2903 * fast::min(_2950, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2982, _2891.z);\n    int param_17 = int(_2818.z + 0.5);\n    float param_18 = _2818.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3597 = _670.fa_ct_b.w > 0.5;\n    bool _3603;\n    if (_3597)\n    {\n        _3603 = _670.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3603 = _3597;\n    }\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = _2332.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    if (_3609)\n    {\n        int param = (int(_2332.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3621 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3622 = _3621.z;\n        if (_3622 > 0.5)\n        {\n            traced = true;\n            float _3635 = dot(_670.fa_ct_fwd.xyz, world) + _670.fa_ct_fwd.w;\n            float _3641 = ((0.00200000009499490261077880859375 * _3635) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3647 = float4(world, 1.0);\n            float _3652 = dot(_670.fa_ct_vpw, _3647);\n            if (_3652 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3669 = float2(dot(_670.fa_ct_vpx, _3647), dot(_670.fa_ct_vpy, _3647)) / float2(_3652);\n                float _3674 = (_3669.x * 0.5) + 0.5;\n                float _3678;\n                if (_670.fa_ct_a.y > 0.5)\n                {\n                    _3678 = (_3669.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3678 = 0.5 - (_3669.y * 0.5);\n                }\n                bool _3694 = _3674 >= 0.0;\n                bool _3700;\n                if (_3694)\n                {\n                    _3700 = _3674 < 1.0;\n                }\n                else\n                {\n                    _3700 = _3694;\n                }\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3678 >= 0.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3678 < 1.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                if (_3712)\n                {\n                    int2 _3719 = int2(_670.fa_ct_a.zw);\n                    int2 _3730 = clamp(int2(float2(_3674, _3678) * _670.fa_ct_a.zw), int2(0), _3719 - int2(1));\n                    float _3734;\n                    if (_3622 < 1.5)\n                    {\n                        _3734 = 1.0;\n                    }\n                    else\n                    {\n                        _3734 = (_3622 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3749 = fa_screen_tex.read(uint2(_3730), 0);\n                    bool _3752 = _3749.w > 0.5;\n                    bool _3762;\n                    if (_3752)\n                    {\n                        _3762 = abs(_3635 - _3749.x) <= _3641;\n                    }\n                    else\n                    {\n                        _3762 = _3752;\n                    }\n                    if (_3762)\n                    {\n                        best = mod(floor(_3749.z / _3734), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3730 + int2(-1);\n                        int2 param_2 = _3719;\n                        float param_3 = _3635;\n                        float param_4 = _3641;\n                        float param_5 = _3734;\n                        float param_6 = best;\n                        float _3788 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3788;\n                        int2 param_7 = _3730 + int2(0, -1);\n                        int2 param_8 = _3719;\n                        float param_9 = _3635;\n                        float param_10 = _3641;\n                        float param_11 = _3734;\n                        float param_12 = _3788;\n                        float _3803 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3803;\n                        int2 param_13 = _3730 + int2(1, -1);\n                        int2 param_14 = _3719;\n                        float param_15 = _3635;\n                        float param_16 = _3641;\n                        float param_17 = _3734;\n                        float param_18 = _3803;\n                        float _3818 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3818;\n                        int2 param_19 = _3730 + int2(-1, 0);\n                        int2 param_20 = _3719;\n                        float param_21 = _3635;\n                        float param_22 = _3641;\n                        float param_23 = _3734;\n                        float param_24 = _3818;\n                        float _3833 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3833;\n                        int2 param_25 = _3730 + int2(1, 0);\n                        int2 param_26 = _3719;\n                        float param_27 = _3635;\n                        float param_28 = _3641;\n                        float param_29 = _3734;\n                        float param_30 = _3833;\n                        float _3848 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3848;\n                        int2 param_31 = _3730 + int2(-1, 1);\n                        int2 param_32 = _3719;\n                        float param_33 = _3635;\n                        float param_34 = _3641;\n                        float param_35 = _3734;\n                        float param_36 = _3848;\n                        float _3863 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3863;\n                        int2 param_37 = _3730 + int2(0, 1);\n                        int2 param_38 = _3719;\n                        float param_39 = _3635;\n                        float param_40 = _3641;\n                        float param_41 = _3734;\n                        float param_42 = _3863;\n                        float _3878 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3878;\n                        int2 param_43 = _3730 + int2(1);\n                        int2 param_44 = _3719;\n                        float param_45 = _3635;\n                        float param_46 = _3641;\n                        float param_47 = _3734;\n                        float param_48 = _3878;\n                        float _3893 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3893;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3896 = !traced;\n    bool _3903;\n    if (!_3896)\n    {\n        _3903 = _670.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3903 = _3896;\n    }\n    if (_3903)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _670, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_screen_tex)\n{\n    bool _6043 = _670.fa_ct_a.x < 0.5;\n    bool _6050;\n    if (!_6043)\n    {\n        _6050 = _2332.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6050 = _6043;\n    }\n    if (_6050)\n    {\n        return 1.0;\n    }\n    int param = (int(_2332.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6063 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6064 = _6063.y;\n    float len = _6064;\n    if (_6064 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6076 = length(world - _670.fa_camera_pos.xyz);\n    float _6085 = 1.0 - smoothstep(0.5 * _670.fa_ct_b.x, _670.fa_ct_b.x, _6076);\n    if (_6085 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6091 = len;\n    float _6094 = fast::min(_6091, 0.89999997615814208984375 * dist);\n    len = _6094;\n    float _6099 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6076);\n    float _6104 = _6099 + (0.5 * _6094);\n    float3 _6110 = world + (gn * _6099);\n    float _6112 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _6173;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6127 = (float(k) + _6112) * 0.083333335816860198974609375;\n        float3 _6135 = _6110 + (l * (_6127 * len));\n        float4 _6141 = float4(_6135, 1.0);\n        float _6146 = dot(_670.fa_ct_vpw, _6141);\n        if (_6146 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6164 = float2(dot(_670.fa_ct_vpx, _6141), dot(_670.fa_ct_vpy, _6141)) / float2(_6146);\n        float _6168 = _6164.x * 0.5;\n        float _6169 = _6168 + 0.5;\n        if (_670.fa_ct_a.y > 0.5)\n        {\n            _6173 = (_6164.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6173 = 0.5 - (_6164.y * 0.5);\n        }\n        bool _6189 = _6169 < 0.0;\n        bool _6196;\n        if (!_6189)\n        {\n            _6196 = _6169 >= 1.0;\n        }\n        else\n        {\n            _6196 = _6189;\n        }\n        bool _6203;\n        if (!_6196)\n        {\n            _6203 = _6173 < 0.0;\n        }\n        else\n        {\n            _6203 = _6196;\n        }\n        bool _6210;\n        if (!_6203)\n        {\n            _6210 = _6173 >= 1.0;\n        }\n        else\n        {\n            _6210 = _6203;\n        }\n        if (_6210)\n        {\n            break;\n        }\n        float4 _6234 = fa_screen_tex.read(uint2(clamp(int2(float2(_6169, _6173) * _670.fa_ct_a.zw), int2(0), int2(_670.fa_ct_a.zw) - int2(1))), 0);\n        if (_6234.w < 0.5)\n        {\n            continue;\n        }\n        float _6252 = (dot(_670.fa_ct_fwd.xyz, _6135) + _670.fa_ct_fwd.w) - _6234.x;\n        if ((_6252 > _6099) && (_6252 < _6104))\n        {\n            occ = fast::max(occ, (1.0 - (_6127 * _6127)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6169, 0.5 - _6168), fast::min(_6173, 1.0 - _6173))));\n        }\n    }\n    return 1.0 - (occ * _6085);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6914 = fa_baked_keep(param, _670, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6914 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _670, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6940 = fa_light_sample_n(param_2, param_3, param_4, _670, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _10423 = _6940.color;\n    float _10424 = _6940.attenuation;\n    float _10425 = _6940.shadow;\n    bool _6943 = _6940.type == 0;\n    if (_6943 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6940.direction;\n        float _6954 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _670, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _10425 = _6954;\n        _10423 *= _6954;\n    }\n    else\n    {\n        bool _6965 = _6940.type != 0;\n        bool _6971;\n        if (_6965)\n        {\n            _6971 = _10424 > 0.0;\n        }\n        else\n        {\n            _6971 = _6965;\n        }\n        if (_6971)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _670);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6940.direction;\n            float _6990 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _670, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex, fa_screen_tex);\n            _10425 = _6990;\n            _10423 *= _6990;\n        }\n    }\n    bool _7000 = _670.fa_ct_a.x > 0.5;\n    bool _7006;\n    if (_7000)\n    {\n        _7006 = _10424 > 0.0;\n    }\n    else\n    {\n        _7006 = _7000;\n    }\n    if (_7006)\n    {\n        float _7013;\n        if (_6943)\n        {\n            _7013 = 1000000000.0;\n        }\n        else\n        {\n            _7013 = _6940._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6940.direction;\n        float param_18 = _7013;\n        float _7031 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _670, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2332, fa_screen_tex);\n        _10425 *= _7031;\n        _10423 *= _7031;\n    }\n    float _7044 = _10424;\n    float _7045 = _7044 * _6914;\n    _10424 = _7045;\n    float3 _7049 = _10423;\n    float3 _7050 = _7049 * _6914;\n    _10423 = _7050;\n    return LightSample{ _6940.direction, _7050, _7045, _10425, _6940._distance, _6940.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7084 = v - (n * dot(v, n));\n    float3 t = _7084;\n    float _7088 = dot(_7084, _7084);\n    float l2 = _7088;\n    if (_7088 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7098;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7098 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7098 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7098;\n        l2 = dot(_7098, _7098);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7485;\n    if ((j == 0) || (j == 7))\n    {\n        _7485 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7495;\n        if ((j == 3) || (j == 4))\n        {\n            _7495 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7495 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7485 = _7495;\n    }\n    float _7516;\n    if ((j == 1) || (j == 2))\n    {\n        _7516 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7525;\n        if ((j == 5) || (j == 6))\n        {\n            _7525 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7525 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7516 = _7525;\n    }\n    return (pc + (ex * _7485)) + (ey * _7516);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7133 = dot(a, a);\n    float _7137 = dot(b, b);\n    if ((_7133 < 1.0000000195414813782625560981111e-24) || (_7137 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7151 = a * rsqrt(_7133);\n    float3 _7156 = b * rsqrt(_7137);\n    float _7160 = dot(_7151, _7156);\n    float _7163 = abs(_7160);\n    float g = (((((((((((0.0416471660137176513671875 * _7163) - 0.1924748718738555908203125) * _7163) + 0.4179156124591827392578125) * _7163) - 0.616057217121124267578125) * _7163) + 0.777722418308258056640625) * _7163) - 0.999542415142059326171875) * _7163) + 1.570791721343994140625;\n    if (_7160 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7160 * _7160), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7151, _7156) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7220 = a.z > 0.0;\n    bool _7224 = b.z > 0.0;\n    if (_7220 && _7224)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7220 != _7224)\n        {\n            float3 _7259 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7259.z = 0.0;\n            if (_7220)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7259;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7259;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7259;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7259;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7308 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7334 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7360 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7386 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7308;\n    float3 param_1 = _7334;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7334;\n    float3 param_7 = _7360;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7360;\n    float3 param_13 = _7386;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7386;\n    float3 param_19 = _7308;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7554 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7572;\n    for (int k = 0; k < (2 * _7554); k++)\n    {\n        bool _7569 = k >= _7554;\n        if (_7569)\n        {\n            _7572 = k - _7554;\n        }\n        else\n        {\n            _7572 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7554 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7618 = 2 * _7572;\n            int param_4 = _7618 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7618 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7618 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7569));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7666 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7569)\n        {\n            float2 _10693 = sum;\n            _10693.y = _10693.y + _7666;\n            sum = _10693;\n        }\n        else\n        {\n            float2 _10696 = sum;\n            _10696.x = _10696.x + _7666;\n            sum = _10696;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7690 = fa_light_base(param, _670);\n    int param_1 = _7690;\n    int param_2 = _7690 + 1;\n    int param_3 = _7690 + 2;\n    int param_4 = _7690 + 4;\n    float4 _7712 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7690 + 5;\n    float4 _7717 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7690 + 6;\n    float4 _7722 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7723 = _7722.w;\n    float3 _7728 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7730 = _7723 < 1.5;\n    bool _7737;\n    if (_7730)\n    {\n        _7737 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7728) >= 0.0;\n    }\n    else\n    {\n        _7737 = _7730;\n    }\n    if (_7737)\n    {\n        return float3(0.0);\n    }\n    bool _7746 = (_7723 > 0.5) && _7730;\n    float _7750 = _7746 ? 1.0539000034332275390625 : 1.0;\n    float3 _7753 = _7712.xyz;\n    float _7755 = _7712.w;\n    float3 _7761 = _7717.xyz;\n    float _7763 = _7717.w;\n    float3 up = _7761 * (_7763 * _7750);\n    float _7769;\n    if (_7746)\n    {\n        _7769 = (3.1415927410125732421875 * _7755) * _7755;\n    }\n    else\n    {\n        _7769 = (4.0 * _7755) * _7763;\n    }\n    if (_7723 > 1.5)\n    {\n        float3 _7795 = cross(_7753, -_7728);\n        float3 perp = _7795;\n        float _7799 = dot(_7795, _7795);\n        float3 _7802;\n        if (_7799 > 1.0000000133514319600180897396058e-10)\n        {\n            _7802 = perp * rsqrt(_7799);\n        }\n        else\n        {\n            _7802 = _7761;\n        }\n        perp = _7802;\n        up = _7802 * _7763;\n    }\n    float _7823 = fast::max(_7769, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7833 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7833;\n    float3 param_10 = n;\n    float3 param_11 = _7728;\n    float3 param_12 = _7833;\n    float3 param_13 = n;\n    float3 param_14 = _7753 * (_7755 * _7750);\n    float3 param_15 = _7833;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7864 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _7864;\n    float2 param_21 = _7864 + float2(64.0, 0.0);\n    float4 _7874 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7723;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7886 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7886.x) + (((f0 * _7874.x) + ((float3(f90) - f0) * _7874.y)) * _7886.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7728, _7728)) + _7823) / _7823) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _670) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5654 = 1.0 / alpha;\n    return ((2.0 + _5654) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5654)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5689 = fast::max(dot(L.nc, l), 0.0);\n    float _5695 = fast::max(dot(L.nc, h), 0.0);\n    float _5704 = ((_5695 * _5695) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5704) * _5704)) * (0.5 / fast::max(mix((2.0 * _5689) * L.coat_ndv, _5689 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5689)) * _5689;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7923;\n    if (bool(L.sheen_on))\n    {\n        _7923 = L.sheen_scale;\n    }\n    else\n    {\n        _7923 = 1.0;\n    }\n    float3 result = base * (L.keep * _7923);\n    float3 _7936 = fast::normalize(l + v);\n    int param = li;\n    float3 _7947 = fa_light_rgb(param, _670, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _7956 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _7936), 0.0);\n        float param_3 = _7956;\n        float param_4 = ndv;\n        result += ((L.sheen * _7947) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7956)) * _7956) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7936;\n        float param_8 = fast::max(dot(v, _7936), 0.0);\n        result += (_7947 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5557 = tdh / at;\n    float _5561 = bdh / ab;\n    float _5573 = ((_5557 * _5557) + (_5561 * _5561)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5573) * _5573);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5757 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5761 = fast::max(_5757 * 0.25, 1.0);\n    float _5783 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5787 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5783) * powr(sqrt(fast::max(1.0 - (_5783 * _5783), 0.0)), _5757)) * (_5757 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5787) * powr(sqrt(fast::max(1.0 - (_5787 * _5787), 0.0)), _5761)) * (_5761 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5834 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5847 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5913 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5913) * _5913);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5847;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5834));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4819 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4822 = _4819.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4822 * _4822, exp2((-9.27999973297119140625) * ndv)) * _4822) + _4819.y)) + _4819.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4262 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4269 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4276 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4282 = dot(bx.xyz, d);\n    float _4286 = dot(by.xyz, d);\n    float _4290 = dot(bz.xyz, d);\n    float _4296;\n    if (_4282 > 9.9999999747524270787835121154785e-07)\n    {\n        _4296 = (1.0 - _4262) / _4282;\n    }\n    else\n    {\n        float _4310;\n        if (_4282 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4310 = ((-1.0) - _4262) / _4282;\n        }\n        else\n        {\n            _4310 = 1000000015047466219876688855040.0;\n        }\n        _4296 = _4310;\n    }\n    float tx = _4296;\n    float _4327;\n    if (_4286 > 9.9999999747524270787835121154785e-07)\n    {\n        _4327 = (1.0 - _4269) / _4286;\n    }\n    else\n    {\n        float _4340;\n        if (_4286 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4340 = ((-1.0) - _4269) / _4286;\n        }\n        else\n        {\n            _4340 = 1000000015047466219876688855040.0;\n        }\n        _4327 = _4340;\n    }\n    float ty = _4327;\n    float _4356;\n    if (_4290 > 9.9999999747524270787835121154785e-07)\n    {\n        _4356 = (1.0 - _4276) / _4290;\n    }\n    else\n    {\n        float _4369;\n        if (_4290 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4369 = ((-1.0) - _4276) / _4290;\n        }\n        else\n        {\n            _4369 = 1000000015047466219876688855040.0;\n        }\n        _4356 = _4369;\n    }\n    float _4381 = tx;\n    float _4384 = (_4381 > 0.0) ? _4381 : 1000000015047466219876688855040.0;\n    tx = _4384;\n    float _4385 = ty;\n    float _4388 = (_4385 > 0.0) ? _4385 : 1000000015047466219876688855040.0;\n    ty = _4388;\n    float _4398 = fast::min(_4384, fast::min(_4388, (_4356 > 0.0) ? _4356 : 1000000015047466219876688855040.0));\n    if (_4398 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4414 = (fa_world_pos + (d * _4398)) - posw.xyz;\n    float3 _4419;\n    if (dot(_4414, _4414) > 1.0000000133514319600180897396058e-10)\n    {\n        _4419 = fast::normalize(_4414);\n    }\n    else\n    {\n        _4419 = d;\n    }\n    return _4419;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4094;\n    if (lv == 0)\n    {\n        _4094 = 0.0;\n    }\n    else\n    {\n        _4094 = res + 2.0;\n    }\n    float _4104;\n    if (lv == 0)\n    {\n        _4104 = 0.0;\n    }\n    else\n    {\n        _4104 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4094, _4104)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4150;\n    if (res > 64.5)\n    {\n        _4150 = 5.0;\n    }\n    else\n    {\n        _4150 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4165 = fast::clamp(rough, 0.0, 1.0) * (_4150 - 1.0);\n    int _4172 = int(fast::min(floor(_4165), _4150 - 2.0));\n    float _4177 = _4165 - float(_4172);\n    float3 param = d;\n    float2 _4181 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4172;\n    float2 param_4 = _4181;\n    float3 _4191 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4177 < 0.00200000009499490261077880859375)\n    {\n        return _4191;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4172 + 1;\n    float2 param_8 = _4181;\n    return mix(_4191, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4177));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _670, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4437 = (1.0 - _670.fa_rpa_tile.w) - _670.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4441 = _4437 > 0.0005000000237487256526947021484375;\n    bool _4448;\n    if (_4441)\n    {\n        _4448 = _670.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4448 = _4441;\n    }\n    if (_4448)\n    {\n        float _4454 = rough * rough;\n        float _4485 = 0.60000002384185791015625 * _4454;\n        outc = mix(mix(_670.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_670.fa_env_horizon.xyz, _670.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4454)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4485, 0.0500000007450580596923828125 + _4485, d.y))), ((_670.fa_env_sky.xyz + _670.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4454 * 0.60000002384185791015625)) * _4437;\n    }\n    float4 _4549;\n    float4 _4570;\n    float4 _4584;\n    float4 _4598;\n    float4 _4612;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _670.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4437;\n        bool _4539;\n        if (_4441)\n        {\n            _4539 = _670.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4539 = _4441;\n        }\n        bool run = _4539;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4549 = _670.fa_rpa_tile;\n            }\n            else\n            {\n                _4549 = _670.fa_rpb_tile;\n            }\n            origin = _4549.xy;\n            res = _4549.z;\n            wgt = _4549.w;\n            run = _4549.w > 0.0;\n            if (t == 1)\n            {\n                _4570 = _670.fa_rpa_pos;\n            }\n            else\n            {\n                _4570 = _670.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4584 = _670.fa_rpa_bx;\n            }\n            else\n            {\n                _4584 = _670.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4598 = _670.fa_rpa_by;\n            }\n            else\n            {\n                _4598 = _670.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4612 = _670.fa_rpa_bz;\n            }\n            else\n            {\n                _4612 = _670.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4570;\n                float4 param_2 = _4584;\n                float4 param_3 = _4598;\n                float4 param_4 = _4612;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _670, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5377 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5377, _5377) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5377), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5405;\n            if (L.aniso >= 0.0)\n            {\n                _5405 = L.b;\n            }\n            else\n            {\n                _5405 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5405, v), _5405), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5436 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5436.x) + (float3(L.f90) * _5436.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5506 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5506.x) + _5506.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _670, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _670)\n{\n    return fast::max(floor(_670.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _670)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _670).y;\n    }\n    return float2(_670.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _670, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6356 = fa_xm_size(param, _670);\n    int param_1 = k;\n    float2 _6360 = fa_xm_origin(param_1, _670);\n    float2 _6366 = (uv * _6356) - float2(0.5);\n    float2 _6369 = fract(_6366);\n    float2 _6372 = floor(_6366);\n    float2 param_2 = _6356;\n    float2 param_3 = _6360;\n    float2 param_4 = _6372;\n    float2 param_5 = _6356;\n    float2 param_6 = _6360;\n    float2 param_7 = _6372 + float2(1.0, 0.0);\n    float2 param_8 = _6356;\n    float2 param_9 = _6360;\n    float2 param_10 = _6372 + float2(0.0, 1.0);\n    float2 param_11 = _6356;\n    float2 param_12 = _6360;\n    float2 param_13 = _6372 + float2(1.0);\n    float3 _6414 = float3(_6369.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6414), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6414), float3(_6369.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _670, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6433 = fast::max(_670.fa_tr_b.w - 1.0, 0.0);\n    float _6437 = fast::clamp(lod, 0.0, _6433);\n    int _6441 = int(floor(_6437));\n    int param = _6441;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _670, fa_shadow_smp, fa_screen_tex);\n    float _6451 = float(_6441);\n    float _6452 = _6437 - _6451;\n    bool _6454 = _6452 > 0.001000000047497451305389404296875;\n    bool _6461;\n    if (_6454)\n    {\n        _6461 = _6451 < _6433;\n    }\n    else\n    {\n        _6461 = _6454;\n    }\n    if (_6461)\n    {\n        int param_2 = _6441 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _670, fa_shadow_smp, fa_screen_tex), float3(_6452));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _670, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6487 = fa_env_brdf(param, param_1);\n    float3 _6511 = ((float3(1.0) - fast::clamp((f0 * _6487.x) + (float3(f90) * _6487.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6511;\n    float _6517 = fast::max(s.thickness, 0.0);\n    bool _6522 = _6517 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6522)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6517);\n    }\n    bool _6547 = _670.fa_tr_a.w > 1.5;\n    bool _6553;\n    if (_6547)\n    {\n        _6553 = _670.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6553 = _6547;\n    }\n    bool _6560;\n    if (!_6553)\n    {\n        _6560 = _670.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6560 = _6553;\n    }\n    if (_6560)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6575 = float4(fa_world_pos, 1.0);\n    float _6580 = dot(_670.fa_ct_vpw, _6575);\n    float2 uv0 = float2(0.5);\n    if (_6580 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6598 = float2(dot(_670.fa_ct_vpx, _6575), dot(_670.fa_ct_vpy, _6575)) / float2(_6580);\n        float _6606;\n        if (_670.fa_ct_a.y > 0.5)\n        {\n            _6606 = (_6598.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6606 = 0.5 - (_6598.y * 0.5);\n        }\n        uv0 = float2((_6598.x * 0.5) + 0.5, _6606);\n    }\n    if (_670.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6627 = fa_xm_size(param_2, _670);\n        float2 _6635 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6627);\n        if (fa_screen_tex.read(uint2(int2(_6635)), 0).w > 0.5)\n        {\n            int _6655 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6678 = abs(dx) > _6655;\n                    bool _6686;\n                    if (!_6678)\n                    {\n                        _6686 = abs(dy) > _6655;\n                    }\n                    else\n                    {\n                        _6686 = _6678;\n                    }\n                    if (_6686)\n                    {\n                        continue;\n                    }\n                    float4 _6707 = fa_screen_tex.read(uint2(int2(fast::clamp(_6635 + float2(float(dx), float(dy)), float2(0.0), _6627 - float2(1.0)))), 0);\n                    if (_6707.w > 0.5)\n                    {\n                        acc += _6707.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6511 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6522)\n    {\n        float4 _6755 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6517), 1.0);\n        float _6760 = dot(_670.fa_ct_vpw, _6755);\n        uv = float2(0.5);\n        if (_6760 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6777 = float2(dot(_670.fa_ct_vpx, _6755), dot(_670.fa_ct_vpy, _6755)) / float2(_6760);\n            float _6785;\n            if (_670.fa_ct_a.y > 0.5)\n            {\n                _6785 = (_6777.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6785 = 0.5 - (_6777.y * 0.5);\n            }\n            uv = float2((_6777.x * 0.5) + 0.5, _6785);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_670.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _670, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2332)\n{\n    if (_2332.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3291 = int(_2332.fa_shadow_cfg.x + 0.5);\n    float _3301 = dot(world - _2332.fa_shadow_eye.xyz, _2332.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3306 = _3291 > 0;\n    bool _3315;\n    if (_3306)\n    {\n        int param = _3291 - 1;\n        _3315 = _3301 <= fa_shadow_split_at(param, _2332);\n    }\n    else\n    {\n        _3315 = _3306;\n    }\n    if (_3315)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3321 = _3291 > 1;\n        bool _3328;\n        if (_3321)\n        {\n            _3328 = _3301 > _2332.fa_shadow_split.x;\n        }\n        else\n        {\n            _3328 = _3321;\n        }\n        if (_3328)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3334 = _3291 > 2;\n        bool _3341;\n        if (_3334)\n        {\n            _3341 = _3301 > _2332.fa_shadow_split.y;\n        }\n        else\n        {\n            _3341 = _3334;\n        }\n        if (_3341)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3347 = _3291 > 3;\n        bool _3354;\n        if (_3347)\n        {\n            _3354 = _3301 > _2332.fa_shadow_split.z;\n        }\n        else\n        {\n            _3354 = _3347;\n        }\n        if (_3354)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8079 = int2(frag) & int2(3);\n    int _8082 = _8079.x;\n    int _8085 = _8079.y;\n    int _8086 = _8085 & 1;\n    int _8099 = _8085 >> 1;\n    return (float((4 * ((2 * ((_8082 & 1) ^ _8086)) + _8086)) + ((2 * ((_8082 >> 1) ^ _8099)) + _8099)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _670, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8122 = _670.fa_retro.z > 0.5;\n    if (_8122)\n    {\n        float3 param = c;\n        float3 _8127 = fa_linear_to_srgb(param);\n        c = _8127;\n    }\n    float _8132 = exp2(_670.fa_retro.x) - 1.0;\n    float _8137;\n    if (_670.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8137 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8137 = 0.5;\n    }\n    c = floor((c * _8132) + float3(_8137)) / float3(_8132);\n    if (_8122)\n    {\n        float3 param_2 = c;\n        float3 _8163 = fa_srgb_to_linear(param_2);\n        c = _8163;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _670 [[buffer(1)]], constant fa_shadows& _2332 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    fa_inst_load();\n    float3 _9997 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _9997 = -_9997;\n    }\n    float2 param = in.fa_uv;\n    float2 _9276 = fa_retro_uv(param, _670, gl_FragCoord);\n    float3 _9286 = fast::normalize(_670.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _670, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _9997, in.fa_world_tangent, _9276, in.fa_vertex_color, _9286, short(gl_FrontFacing) };\n    Surface _9294 = fa_standard_surface(param_2, _670, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10028 = _9294.albedo;\n    float _10029 = _9294.alpha;\n    float3 _10030 = _9294.normal;\n    float _10031 = _9294.metallic;\n    float _10032 = _9294.roughness;\n    float _10033 = _9294.occlusion;\n    float3 _10034 = _9294.emission;\n    float _10035 = _9294.clearcoat;\n    float _10036 = _9294.clearcoat_roughness;\n    float3 _10037 = _9294.sheen_color;\n    float _10038 = _9294.sheen_roughness;\n    float _10039 = _9294.anisotropy;\n    float _10040 = _9294.anisotropy_rotation;\n    float _10041 = _9294.specular;\n    float _10042 = _9294.ior;\n    float3 _10043 = _9294.specular_color;\n    float _10044 = _9294.transmission;\n    float _10045 = _9294.thickness;\n    float3 _10046 = _9294.attenuation_color;\n    float _10047 = _9294.attenuation_distance;\n    float _10048 = _9294.hair;\n    float _10049 = _9294.hair_shift;\n    float _10050 = _9294.hair_secondary_shift;\n    float3 _10051 = _9294.hair_secondary_color;\n    float _10052 = _9294.hair_wrap;\n    float2 _10053 = _9294.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _9997, in.fa_world_tangent, _9276, in.fa_vertex_color, _9286, short(gl_FrontFacing) };\n    Surface param_4 = _9294;\n    surface(param_3, param_4);\n    _10028 = param_4.albedo;\n    _10029 = param_4.alpha;\n    _10030 = param_4.normal;\n    _10031 = param_4.metallic;\n    _10032 = param_4.roughness;\n    _10033 = param_4.occlusion;\n    _10034 = param_4.emission;\n    _10035 = param_4.clearcoat;\n    _10036 = param_4.clearcoat_roughness;\n    _10037 = param_4.sheen_color;\n    _10038 = param_4.sheen_roughness;\n    _10039 = param_4.anisotropy;\n    _10040 = param_4.anisotropy_rotation;\n    _10041 = param_4.specular;\n    _10042 = param_4.ior;\n    _10043 = param_4.specular_color;\n    _10044 = param_4.transmission;\n    _10045 = param_4.thickness;\n    _10046 = param_4.attenuation_color;\n    _10047 = param_4.attenuation_distance;\n    _10048 = param_4.hair;\n    _10049 = param_4.hair_shift;\n    _10050 = param_4.hair_secondary_shift;\n    _10051 = param_4.hair_secondary_color;\n    _10052 = param_4.hair_wrap;\n    _10053 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _9997;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _670, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10028 = param_7;\n    _10030 = param_8;\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_670.fa_emissive.w > 0.5)\n    {\n        result = _10028;\n    }\n    else\n    {\n        float3 _9334 = fast::normalize(_10030);\n        float _9341 = fast::clamp(_10031, 0.0, 1.0);\n        float _9345 = fast::clamp(_10032, 0.0500000007450580596923828125, 1.0);\n        float _9349 = _9345 * _9345;\n        float _9353 = _9349 * _9349;\n        float _9358 = fast::max(dot(_9334, _9286), 9.9999997473787516355514526367188e-05);\n        float _9364 = 1.0 - _9341;\n        float _9365 = fast::clamp(_10044, 0.0, 1.0) * _9364;\n        float3 _9374 = (_10028 * _9364) * (1.0 - _9365);\n        float3 _9381 = mix(float3(0.039999999105930328369140625), _10028, float3(_9341));\n        float3 f0 = _9381;\n        SurfaceInput param_9 = SurfaceInput{ in.fa_world_pos, _9997, in.fa_world_tangent, _9276, in.fa_vertex_color, _9286, short(gl_FrontFacing) };\n        Surface param_10 = Surface{ _10028, _10029, _10030, _10031, _10032, _10033, _10034, _10035, _10036, _10037, _10038, _10039, _10040, _10041, _10042, _10043, _10044, _10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053 };\n        float3 param_11 = _9334;\n        float3 param_12 = _9286;\n        float param_13 = _9341;\n        float param_14 = _9345;\n        float3 param_15 = _9381;\n        FaLayers _9397 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        float3 param_16 = _9334;\n        float3 lit = (fa_indirect_diffuse(param_16, _670, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _9374) * _10033;\n        if (_9397.on)\n        {\n            lit *= _9397.base_scale;\n        }\n        int _9419 = fa_cl_ndir + fa_cl_local;\n        float _9484;\n        for (int ln = 0; ln < _9419; ln++)\n        {\n            int param_17 = ln;\n            int _9432 = fa_cl_light(param_17, _670, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_18 = _9432;\n            if (fa_baked_keep(param_18, _670, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9432;\n            float3 param_20 = in.fa_world_pos;\n            float3 param_21 = _9997;\n            LightSample _9448 = fa_light_shadowed(param_19, param_20, param_21, fa_rt_slope, _670, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2332, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _9456 = fast::max(dot(_9334, _9448.direction), 0.0);\n            float _9462 = _9448.attenuation * _9448.shadow;\n            float3 _9467 = fast::normalize(_9448.direction + _9286);\n            float _9472 = fast::max(dot(_9334, _9467), 0.0);\n            float _9477 = fast::max(dot(_9286, _9467), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9397.on)\n                {\n                    _9484 = _9397.f90;\n                }\n                else\n                {\n                    _9484 = 1.0;\n                }\n                int param_22 = _9432;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _9334;\n                float3 param_25 = _9286;\n                float3 param_26 = _9374;\n                float3 param_27 = f0;\n                float param_28 = _9484;\n                float param_29 = _9345;\n                float param_30 = _9358;\n                float param_31 = _9462;\n                float3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, _670, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_9397.on)\n                {\n                    FaLayers param_32 = _9397;\n                    float3 param_33 = area;\n                    int param_34 = _9432;\n                    float3 param_35 = _9334;\n                    float3 param_36 = _9286;\n                    float3 param_37 = _9448.direction;\n                    float param_38 = _9358;\n                    float param_39 = _9462;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, _670, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9397.on)\n                {\n                    FaLayers param_40 = _9397;\n                    float3 param_41 = _9374;\n                    float3 param_42 = f0;\n                    float3 param_43 = _9334;\n                    float3 param_44 = _9286;\n                    float3 param_45 = _9448.direction;\n                    float3 param_46 = _9467;\n                    float param_47 = _9456;\n                    float param_48 = _9358;\n                    float param_49 = _9472;\n                    float param_50 = _9477;\n                    float param_51 = _9349;\n                    float param_52 = _9353;\n                    int param_53 = _9432;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53, _670, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _9462));\n                }\n                else\n                {\n                    float _9586 = ((_9472 * _9472) * (_9353 - 1.0)) + 1.0;\n                    int param_54 = _9432;\n                    lit += (((_9374 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _9477, 5.0))) * (((_9353 / ((3.1415927410125732421875 * _9586) * _9586)) * (0.5 / fast::max(mix((2.0 * _9456) * _9358, _9456 + _9358, _9349), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9456))) * (fa_light_rgb(param_54, _670, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_9456 * _9462));\n                }\n            }\n        }\n        FaLayers param_55 = _9397;\n        float3 param_56 = _9334;\n        float3 param_57 = _9286;\n        float3 param_58 = f0;\n        float param_59 = _9345;\n        float param_60 = _10033;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60, _670, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_9365 > 0.0)\n        {\n            float _9665;\n            if (_9397.on)\n            {\n                _9665 = _9397.f90;\n            }\n            else\n            {\n                _9665 = 1.0;\n            }\n            float _9673;\n            if (_9397.on)\n            {\n                _9673 = _9397.base_scale;\n            }\n            else\n            {\n                _9673 = 1.0;\n            }\n            Surface param_61 = Surface{ _10028, _10029, _10030, _10031, _10032, _10033, _10034, _10035, _10036, _10037, _10038, _10039, _10040, _10041, _10042, _10043, _10044, _10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053 };\n            float3 param_62 = _9334;\n            float3 param_63 = _9286;\n            float param_64 = _9345;\n            float3 param_65 = f0;\n            float param_66 = _9665;\n            float param_67 = _9673;\n            float param_68 = _9365;\n            float param_69 = fa_tr_blend;\n            float3 _9697 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69, _670, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_69;\n            lit += _9697;\n        }\n        result = lit;\n    }\n    float3 _9704 = result;\n    float3 _9705 = _9704 + _10034;\n    result = _9705;\n    float3 param_70 = _9705;\n    float3 param_71 = in.fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71, _2332);\n    bool _9714 = _670.fa_fog.w > 0.0;\n    bool _9721;\n    if (!_9714)\n    {\n        _9721 = _670.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _9721 = _9714;\n    }\n    if (_9721)\n    {\n        float3 _9730 = in.fa_world_pos - _670.fa_camera_pos.xyz;\n        float _9736 = dot(_9730, _670.fa_fog_c.xyz);\n        bool _9740 = _670.fa_fog_c.w > 0.5;\n        float _9741;\n        if (_9740)\n        {\n            _9741 = _9736;\n        }\n        else\n        {\n            _9741 = length(_9730);\n        }\n        float _9753 = _9741 - _670.fa_fog_b.x;\n        if (_9753 > 0.0)\n        {\n            float _9762 = _670.fa_fog.w * _9753;\n            float tau = _9762 * _9762;\n            if (_670.fa_fog_b.y > 0.0)\n            {\n                float _9778;\n                if (_9740)\n                {\n                    _9778 = in.fa_world_pos.y - (_670.fa_fog_c.y * _9736);\n                }\n                else\n                {\n                    _9778 = _670.fa_camera_pos.y;\n                }\n                float _9799 = mix(_9778, in.fa_world_pos.y, fast::clamp(_670.fa_fog_b.x / _9741, 0.0, 1.0));\n                float _9803 = in.fa_world_pos.y - _9799;\n                float _9808 = _9799 - _670.fa_fog_b.z;\n                float _9813 = in.fa_world_pos.y - _670.fa_fog_b.z;\n                bool _9816 = _9808 <= 0.0;\n                bool _9817 = !_9816;\n                bool _9823;\n                if (_9817)\n                {\n                    _9823 = _670.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9823 = _9816;\n                }\n                float _9824;\n                if (_9823)\n                {\n                    _9824 = _670.fa_fog_b.y;\n                }\n                else\n                {\n                    _9824 = _670.fa_fog_b.y * exp(-fast::min(_670.fa_fog_b.w * _9808, 80.0));\n                }\n                bool _9851;\n                if (_9817)\n                {\n                    _9851 = _670.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9851 = _9816;\n                }\n                float _9852;\n                if (_9851)\n                {\n                    _9852 = _670.fa_fog_b.y * _9808;\n                }\n                else\n                {\n                    _9852 = (_670.fa_fog_b.y * (1.0 - exp(-fast::min(_670.fa_fog_b.w * _9808, 80.0)))) / _670.fa_fog_b.w;\n                }\n                bool _9877 = _9813 <= 0.0;\n                bool _9884;\n                if (!_9877)\n                {\n                    _9884 = _670.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9884 = _9877;\n                }\n                float _9885;\n                if (_9884)\n                {\n                    _9885 = _670.fa_fog_b.y * _9813;\n                }\n                else\n                {\n                    _9885 = (_670.fa_fog_b.y * (1.0 - exp(-fast::min(_670.fa_fog_b.w * _9813, 80.0)))) / _670.fa_fog_b.w;\n                }\n                float _9912;\n                if (abs(_9803) < 0.001000000047497451305389404296875)\n                {\n                    _9912 = _9824;\n                }\n                else\n                {\n                    _9912 = (_9885 - _9852) / _9803;\n                }\n                tau += (_9753 * fast::max(_9912, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_670.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_9741 - _670.fa_retro_b.x) / fast::max(_670.fa_retro_b.y - _670.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _670.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9965 = 1.0 - fa_tr_blend;\n        result /= float3(_9965);\n        _10029 *= _9965;\n    }\n    if (_670.fa_retro.x > 0.0)\n    {\n        float3 param_72 = result;\n        float3 _9982 = fa_retro_depth(param_72, _670, gl_FragCoord);\n        result = _9982;\n    }\n    out.fa_frag_color = float4(result, _10029);\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_62",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_170",
            "msl_buffer_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2332",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _344, thread uint& gl_VertexIndex)\n{\n    int _347 = int(_344.fa_skin_info.y);\n    if (_347 < 0)\n    {\n        return;\n    }\n    int param = _347;\n    float4 _356 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _362 = min(int(_356.x), 64);\n    int _366 = int(_356.y);\n    int _371 = max(int(_356.z), 1);\n    int _375 = int(_356.w);\n    int _378 = _375 & 1;\n    int _379 = 1 + _378;\n    int _383 = _379 + ((_375 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _366)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _423;\n    for (int i = 0; i < _362; i++)\n    {\n        int param_1 = (_347 + 1) + (i >> 1);\n        float4 _418 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _423 = _418.xy;\n        }\n        else\n        {\n            _423 = _418.zw;\n        }\n        int _441 = ((int(_423.x) * _366) + int(gl_VertexIndex)) * _383;\n        int param_2 = _441;\n        int param_3 = _371;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _423.y);\n        if (shading)\n        {\n            if (_378 != 0)\n            {\n                int param_4 = _441 + 1;\n                int param_5 = _371;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _423.y);\n            }\n            if ((_375 & 2) != 0)\n            {\n                int param_6 = _441 + _379;\n                int param_7 = _371;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _423.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _500 = tangent;\n    float3 _502 = _500.xyz + dt;\n    tangent.x = _502.x;\n    tangent.y = _502.y;\n    tangent.z = _502.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _344, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _344, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _87)\n{\n    float3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _87.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _87, constant fa_material_vs& _193)\n{\n    v.world_pos.x += (_87.fa_time.x * _193.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _87)\n{\n    bool _95 = _87.fa_retro.x > 0.0;\n    bool _102;\n    if (_95)\n    {\n        _102 = p.w > 0.0;\n    }\n    else\n    {\n        _102 = _95;\n    }\n    if (_102)\n    {\n        float2 _116 = float2(_87.fa_retro.x * _87.fa_retro.y, _87.fa_retro.x) * 0.5;\n        float4 _117 = p;\n        float _120 = p.w;\n        float _131 = p.w;\n        float2 _132 = (floor(((_117.xy / float2(_120)) * _116) + float2(0.5)) / _116) * _131;\n        p.x = _132.x;\n        p.y = _132.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _87)\n{\n    float2 _144;\n    if (_87.fa_retro.z > 0.5)\n    {\n        _144 = uv * p.w;\n    }\n    else\n    {\n        _144 = uv;\n    }\n    return _144;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _87, constant fa_material_vs& _193, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _534 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _87);\n    float2 _690 = _534.uv;\n    VertexData param_6 = _534;\n    vertex0(param_6, _87, _193);\n    _690 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _87.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _567 = fa_retro_snap(param_7, _87);\n    float2 param_8 = _690;\n    float4 param_9 = _567;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _87);\n    gl_Position = _567;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _87 [[buffer(0)]], constant fa_skin& _344 [[buffer(3)]], constant fa_material_vs& _193 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _344, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _87, _193, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_87",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_193",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_344",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2332",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _154 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_154 >> 16) & 255), float((_154 >> 8) & 255), float(_154 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _325)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_325.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _354 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _354;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _354 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _354 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _74)\n{\n    float3 _216 = cross(model[1].xyz, model[2].xyz);\n    float _220 = (dot(model[0].xyz, _216) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_216 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _220, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _220), texcoord0 * _74.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _74, constant fa_material_vs& _180)\n{\n    v.world_pos.x += (_74.fa_time.x * _180.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _74)\n{\n    bool _82 = _74.fa_retro.x > 0.0;\n    bool _89;\n    if (_82)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _82;\n    }\n    if (_89)\n    {\n        float2 _103 = float2(_74.fa_retro.x * _74.fa_retro.y, _74.fa_retro.x) * 0.5;\n        float4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        float2 _119 = (floor(((_104.xy / float2(_107)) * _103) + float2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _74)\n{\n    float2 _131;\n    if (_74.fa_retro.z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _74, constant fa_material_vs& _180, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _448 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _74);\n    float2 _601 = _448.uv;\n    VertexData param_6 = _448;\n    vertex0(param_6, _74, _180);\n    _601 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _74.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _481 = fa_retro_snap(param_7, _74);\n    float2 param_8 = _601;\n    float4 param_9 = _481;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _74);\n    gl_Position = _481;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _74 [[buffer(0)]], constant fa_skin& _325 [[buffer(3)]], constant fa_material_vs& _180 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _562 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _325);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _562;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _74, _180, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_74",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_180",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_325",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2332",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _344, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _472 = int(_344.fa_skin_info.y);\n    if (_472 < 0)\n    {\n        return;\n    }\n    int param = _472;\n    float4 _481 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _487 = min(int(_481.x), 64);\n    int _491 = int(_481.y);\n    int _496 = max(int(_481.z), 1);\n    int _500 = int(_481.w);\n    int _503 = _500 & 1;\n    int _504 = 1 + _503;\n    int _508 = _504 + ((_500 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _491)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _548;\n    for (int i = 0; i < _487; i++)\n    {\n        int param_1 = (_472 + 1) + (i >> 1);\n        float4 _543 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _548 = _543.xy;\n        }\n        else\n        {\n            _548 = _543.zw;\n        }\n        int _566 = ((int(_548.x) * _491) + int(gl_VertexIndex)) * _508;\n        int param_2 = _566;\n        int param_3 = _496;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _548.y);\n        if (shading)\n        {\n            if (_503 != 0)\n            {\n                int param_4 = _566 + 1;\n                int param_5 = _496;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _548.y);\n            }\n            if ((_500 & 2) != 0)\n            {\n                int param_6 = _566 + _504;\n                int param_7 = _496;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _548.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _625 = tangent;\n    float3 _627 = _625.xyz + dt;\n    tangent.x = _627.x;\n    tangent.y = _627.y;\n    tangent.z = _627.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _344, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _344, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _344)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_344.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _373 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _373;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _373 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _373 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _235 = cross(model[1].xyz, model[2].xyz);\n    float _239 = (dot(model[0].xyz, _235) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_235 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _239, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _239), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _93, constant fa_material_vs& _199)\n{\n    v.world_pos.x += (_93.fa_time.x * _199.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _101 = _93.fa_retro.x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / float2(_126)) * _122) + float2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _150;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, constant fa_material_vs& _199, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _659 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float2 _827 = _659.uv;\n    VertexData param_6 = _659;\n    vertex0(param_6, _93, _199);\n    _827 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _93.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _692 = fa_retro_snap(param_7, _93);\n    float2 param_8 = _827;\n    float4 param_9 = _692;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _93);\n    gl_Position = _692;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _344 [[buffer(3)]], constant fa_material_vs& _199 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _344, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _793 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _344);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _793;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _93, _199, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_93",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_199",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_344",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2332",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _80)\n{\n    return _80.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _80)\n{\n    float3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _80.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _193)\n{\n    v.world_pos.x += (fa_vtime.x * _193.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _80)\n{\n    bool _88 = _80.fa_retro.x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        float2 _109 = float2(_80.fa_retro.x * _80.fa_retro.y, _80.fa_retro.x) * 0.5;\n        float4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        float2 _125 = (floor(((_110.xy / float2(_113)) * _109) + float2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _80)\n{\n    float2 _137;\n    if (_80.fa_retro.z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _80, constant fa_material_vs& _193, constant fa_vel_params& _360, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _364;\n    if (has_prev)\n    {\n        _364 = _360.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _364 = has_prev;\n    }\n    fa_vtime = fa_time_now(_80);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _379 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _80);\n    float2 _627 = _379.uv;\n    VertexData param_6 = _379;\n    vertex0(param_6, fa_vtime, _193);\n    _627 = param_6.uv;\n    float4 _394 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _80.fa_view_proj * _394;\n    float4 _415 = fa_retro_snap(param_7, _80);\n    float2 param_8 = _627;\n    float4 param_9 = _415;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _80);\n    fa_pre_depth = -(_80.fa_light_vp * _394).z;\n    fa_pre_r0 = float3(_80.fa_light_vp[0].x, _80.fa_light_vp[1].x, _80.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_80.fa_light_vp[0].y, _80.fa_light_vp[1].y, _80.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_80.fa_light_vp[0].z, _80.fa_light_vp[1].z, _80.fa_light_vp[2].z);\n    gl_Position = _415;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_364)\n    {\n        fa_vtime.x = _360.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _80);\n        vertex0(param_16, fa_vtime, _193);\n        fa_vel_cur = float3((_360.fa_vel_vp * _394).xyw);\n        fa_vel_prev = float3((_360.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _80 [[buffer(0)]], constant fa_vel_params& _360 [[buffer(2)]], constant fa_material_vs& _193 [[buffer(4)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _80, _193, _360, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _194, thread float4& gl_FragCoord)\n{\n    float2 _200;\n    if (_194.fa_retro_b.z > 0.5)\n    {\n        _200 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _177 = fa_linear_to_srgb(param);\n        c = _177;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _186 = fa_srgb_to_linear(param_1);\n            c = _186;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _61;\n    if (bool(i.front_facing))\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = fast::normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = fast::normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (bool(i.front_facing))\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _194, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_194.fa_env_horizon.w));\n    float param = _194.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _253 = fa_tex_fix(param_2, param_3);\n    float4 _938 = base_t;\n    _938.x = _253.x;\n    _938.y = _253.y;\n    _938.z = _253.z;\n    base_t = _938;\n    float4 _269 = (_938 * _194.fa_base_color) * i.vertex_color;\n    float3 _881 = i.world_normal;\n    float2 _904 = float2(0.0);\n    if (_194.fa_maps.z > 0.5)\n    {\n        float param_4 = _194.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_194.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _308 = fa_tex_fix(param_6, param_7);\n        float3 m = (_308 * 2.0) - float3(1.0);\n        bool _316 = _194.fa_layers_f.w > 0.5;\n        bool _323;\n        if (_316)\n        {\n            _323 = _194.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _323 = _316;\n        }\n        if (_323)\n        {\n            _904 = m.xy;\n        }\n        else\n        {\n            float3 _332 = m;\n            float2 _334 = _332.xy * _194.fa_maps.x;\n            float3 _946 = _332;\n            _946.x = _334.x;\n            _946.y = _334.y;\n            m = _946;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _946;\n            _881 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_194.fa_env_horizon.w));\n    float param_10 = _194.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _365 = fa_tex_fix(param_12, param_13);\n    float4 _949 = mrt;\n    _949.x = _365.x;\n    _949.y = _365.y;\n    _949.z = _365.z;\n    mrt = _949;\n    float4 _397 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_194.fa_env_horizon.w));\n    float param_14 = _194.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _397.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _409 = fa_tex_fix(param_16, param_17);\n    float param_18 = _194.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_194.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _441 = fa_tex_fix(param_20, param_21);\n    float _886 = _194.fa_layers_a.x;\n    float _887 = _194.fa_layers_a.y;\n    float _890 = _194.fa_layers_a.z;\n    float _889 = _194.fa_layers_b.w;\n    float _892 = _194.fa_layers_c.x;\n    if (_194.fa_layers_c.z > 0.5)\n    {\n        if (mod(_194.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _886 *= _409.y;\n            _887 *= _409.z;\n            _889 *= _397.w;\n        }\n        if (_194.fa_layers_c.z > 1.5)\n        {\n            _890 *= mrt.x;\n            _892 *= mrt.w;\n        }\n    }\n    return Surface{ _269.xyz, _269.w, _881, fast::clamp(_194.fa_pbr.x * _365.z, 0.0, 1.0), fast::clamp(_194.fa_pbr.y * _365.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_194.fa_maps.y * (_409.x - 1.0)), _194.fa_emissive.xyz + (_194.fa_model_emissive.xyz * _441), _886, _887, _194.fa_layers_b.xyz, _889, _890, _194.fa_layers_a.w, _892, _194.fa_layers_c.y, _194.fa_layers_d.xyz, _194.fa_tr_a.x, _194.fa_tr_a.y, _194.fa_tr_b.xyz, _194.fa_tr_a.z, _194.fa_layers_e.x, _194.fa_layers_e.y, _194.fa_layers_e.z, _194.fa_layers_f.xyz, _194.fa_layers_e.w, _904 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _194 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    fa_inst_load();\n    float3 _752 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _752 = -_752;\n    }\n    float2 param = in.fa_uv;\n    float2 _601 = fa_retro_uv(param, _194, gl_FragCoord);\n    float3 _611 = fast::normalize(_194.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _752, in.fa_world_tangent, _601, in.fa_vertex_color, _611, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _752, in.fa_world_tangent, _601, in.fa_vertex_color, _611, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _194, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _626 = fast::normalize(param_3.normal);\n    float3 _641 = fast::normalize(float3(dot(in.fa_pre_r0, _626), dot(in.fa_pre_r1, _626), dot(in.fa_pre_r2, _626)));\n    float _653 = _641.z;\n    float2 e = _641.xy / float2((abs(_641.x) + abs(_641.y)) + abs(_653));\n    if (_653 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _696 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _703;\n    if (_696)\n    {\n        _703 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _703 = _696;\n    }\n    if (_703)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_80",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_193",
            "msl_buffer_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_360",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _371, thread uint& gl_VertexIndex)\n{\n    int _374 = int(_371.fa_skin_info.y);\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    float4 _383 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _393)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        float4 _445 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + int(gl_VertexIndex)) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _527 = tangent;\n    float3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _371, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _371, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _110)\n{\n    return _110.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _110)\n{\n    float3 _257 = cross(model[1].xyz, model[2].xyz);\n    float _261 = (dot(model[0].xyz, _257) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_257 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _261, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _261), texcoord0 * _110.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _221)\n{\n    v.world_pos.x += (fa_vtime.x * _221.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _110)\n{\n    bool _117 = _110.fa_retro.x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        float2 _138 = float2(_110.fa_retro.x * _110.fa_retro.y, _110.fa_retro.x) * 0.5;\n        float4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        float2 _154 = (floor(((_139.xy / float2(_142)) * _138) + float2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _110)\n{\n    float2 _166;\n    if (_110.fa_retro.z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _556 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _561 = min(int(_556.x), 64);\n    int _565 = int(_556.y);\n    int _570 = max(int(_556.z), 1);\n    int _574 = int(_556.w);\n    int _582 = (1 + (_574 & 1)) + ((_574 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _565)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _613;\n    for (int i = 0; i < _561; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _608 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _613 = _608.xy;\n        }\n        else\n        {\n            _613 = _608.zw;\n        }\n        int param_2 = ((int(_613.x) * _565) + int(gl_VertexIndex)) * _582;\n        int param_3 = _570;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _613.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _371, thread uint& gl_VertexIndex)\n{\n    int _649 = int(_371.fa_skin_info.z);\n    if (_649 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _649;\n    int param_1 = int(_371.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _371, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, fa_morph_tex, _371, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _110, constant fa_material_vs& _221, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _371, thread uint& gl_VertexIndex, constant fa_vel_params& _755, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _759;\n    if (has_prev)\n    {\n        _759 = _755.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _759 = has_prev;\n    }\n    fa_vtime = fa_time_now(_110);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _774 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _110);\n    float2 _1038 = _774.uv;\n    VertexData param_6 = _774;\n    vertex0(param_6, fa_vtime, _221);\n    _1038 = param_6.uv;\n    float4 _789 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _110.fa_view_proj * _789;\n    float4 _810 = fa_retro_snap(param_7, _110);\n    float2 param_8 = _1038;\n    float4 param_9 = _810;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _110);\n    fa_pre_depth = -(_110.fa_light_vp * _789).z;\n    fa_pre_r0 = float3(_110.fa_light_vp[0].x, _110.fa_light_vp[1].x, _110.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_110.fa_light_vp[0].y, _110.fa_light_vp[1].y, _110.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_110.fa_light_vp[0].z, _110.fa_light_vp[1].z, _110.fa_light_vp[2].z);\n    gl_Position = _810;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_759)\n    {\n        fa_vtime.x = _755.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, fa_morph_tex, _371, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _110);\n        vertex0(param_16, fa_vtime, _221);\n        fa_vel_cur = float3((_755.fa_vel_vp * _789).xyw);\n        fa_vel_prev = float3((_755.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _110 [[buffer(0)]], constant fa_vel_params& _755 [[buffer(2)]], constant fa_skin& _371 [[buffer(3)]], constant fa_material_vs& _221 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _371, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _110, _221, fa_pal_tex, fa_pal_smp, fa_morph_tex, _371, gl_VertexIndex, _755, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_110",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_221",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_371",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_755",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _355)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_355.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _383 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _383;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _383 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _383 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _100)\n{\n    return _100.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _100)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _100.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _211)\n{\n    v.world_pos.x += (fa_vtime.x * _211.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _100)\n{\n    bool _107 = _100.fa_retro.x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_100.fa_retro.x * _100.fa_retro.y, _100.fa_retro.x) * 0.5;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / float2(_132)) * _128) + float2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _100)\n{\n    float2 _156;\n    if (_100.fa_retro.z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _355, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_355.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _503 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _503;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _503 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _503 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _355, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _831 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _355, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _831;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _100, constant fa_material_vs& _211, sampler fa_pal_smp, constant fa_skin& _355, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _641, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _645;\n    if (has_prev)\n    {\n        _645 = _641.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _645 = has_prev;\n    }\n    fa_vtime = fa_time_now(_100);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _660 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _100);\n    float2 _933 = _660.uv;\n    VertexData param_6 = _660;\n    vertex0(param_6, fa_vtime, _211);\n    _933 = param_6.uv;\n    float4 _675 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _100.fa_view_proj * _675;\n    float4 _696 = fa_retro_snap(param_7, _100);\n    float2 param_8 = _933;\n    float4 param_9 = _696;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _100);\n    fa_pre_depth = -(_100.fa_light_vp * _675).z;\n    fa_pre_r0 = float3(_100.fa_light_vp[0].x, _100.fa_light_vp[1].x, _100.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_100.fa_light_vp[0].y, _100.fa_light_vp[1].y, _100.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_100.fa_light_vp[0].z, _100.fa_light_vp[1].z, _100.fa_light_vp[2].z);\n    gl_Position = _696;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_645)\n    {\n        fa_vtime.x = _641.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _355, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _100);\n        vertex0(param_16, fa_vtime, _211);\n        fa_vel_cur = float3((_641.fa_vel_vp * _675).xyw);\n        fa_vel_prev = float3((_641.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _100 [[buffer(0)]], constant fa_vel_params& _641 [[buffer(2)]], constant fa_skin& _355 [[buffer(3)]], constant fa_material_vs& _211 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _891 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _355);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _891;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _100, _211, fa_pal_smp, _355, fa_prev_pal_tex, _641, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_100",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_211",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_355",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_641",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _203 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_203 >> 16) & 255), float((_203 >> 8) & 255), float(_203 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _379, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _626 = int(_379.fa_skin_info.y);\n    if (_626 < 0)\n    {\n        return;\n    }\n    int param = _626;\n    float4 _635 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _641 = min(int(_635.x), 64);\n    int _645 = int(_635.y);\n    int _650 = max(int(_635.z), 1);\n    int _654 = int(_635.w);\n    int _657 = _654 & 1;\n    int _658 = 1 + _657;\n    int _662 = _658 + ((_654 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _645)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _702;\n    for (int i = 0; i < _641; i++)\n    {\n        int param_1 = (_626 + 1) + (i >> 1);\n        float4 _697 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _702 = _697.xy;\n        }\n        else\n        {\n            _702 = _697.zw;\n        }\n        int _720 = ((int(_702.x) * _645) + int(gl_VertexIndex)) * _662;\n        int param_2 = _720;\n        int param_3 = _650;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _702.y);\n        if (shading)\n        {\n            if (_657 != 0)\n            {\n                int param_4 = _720 + 1;\n                int param_5 = _650;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _702.y);\n            }\n            if ((_654 & 2) != 0)\n            {\n                int param_6 = _720 + _658;\n                int param_7 = _650;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _702.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _779 = tangent;\n    float3 _781 = _779.xyz + dt;\n    tangent.x = _781.x;\n    tangent.y = _781.y;\n    tangent.z = _781.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _379, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _379, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _379)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_379.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _407 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _407;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _407 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _407 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _124)\n{\n    return _124.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _124)\n{\n    float3 _271 = cross(model[1].xyz, model[2].xyz);\n    float _275 = (dot(model[0].xyz, _271) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_271 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _275, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _275), texcoord0 * _124.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _235)\n{\n    v.world_pos.x += (fa_vtime.x * _235.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _124)\n{\n    bool _131 = _124.fa_retro.x > 0.0;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        float2 _152 = float2(_124.fa_retro.x * _124.fa_retro.y, _124.fa_retro.x) * 0.5;\n        float4 _153 = p;\n        float _156 = p.w;\n        float _167 = p.w;\n        float2 _168 = (floor(((_153.xy / float2(_156)) * _152) + float2(0.5)) / _152) * _167;\n        p.x = _168.x;\n        p.y = _168.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _124)\n{\n    float2 _180;\n    if (_124.fa_retro.z > 0.5)\n    {\n        _180 = uv * p.w;\n    }\n    else\n    {\n        _180 = uv;\n    }\n    return _180;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _379, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_379.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _527 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _527;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _527 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _527 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _808 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _813 = min(int(_808.x), 64);\n    int _817 = int(_808.y);\n    int _822 = max(int(_808.z), 1);\n    int _826 = int(_808.w);\n    int _834 = (1 + (_826 & 1)) + ((_826 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _817)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _865;\n    for (int i = 0; i < _813; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _860 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _865 = _860.xy;\n        }\n        else\n        {\n            _865 = _860.zw;\n        }\n        int param_2 = ((int(_865.x) * _817) + int(gl_VertexIndex)) * _834;\n        int param_3 = _822;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _865.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _379, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _901 = int(_379.fa_skin_info.z);\n    if (_901 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _901;\n    int param_1 = int(_379.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _379, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1191 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _379, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1191) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, _379, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _124, constant fa_material_vs& _235, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _379, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1002, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1006;\n    if (has_prev)\n    {\n        _1006 = _1002.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1006 = has_prev;\n    }\n    fa_vtime = fa_time_now(_124);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1021 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _124);\n    float2 _1311 = _1021.uv;\n    VertexData param_6 = _1021;\n    vertex0(param_6, fa_vtime, _235);\n    _1311 = param_6.uv;\n    float4 _1036 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _124.fa_view_proj * _1036;\n    float4 _1057 = fa_retro_snap(param_7, _124);\n    float2 param_8 = _1311;\n    float4 param_9 = _1057;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _124);\n    fa_pre_depth = -(_124.fa_light_vp * _1036).z;\n    fa_pre_r0 = float3(_124.fa_light_vp[0].x, _124.fa_light_vp[1].x, _124.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_124.fa_light_vp[0].y, _124.fa_light_vp[1].y, _124.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_124.fa_light_vp[0].z, _124.fa_light_vp[1].z, _124.fa_light_vp[2].z);\n    gl_Position = _1057;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1006)\n    {\n        fa_vtime.x = _1002.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, _379, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _124);\n        vertex0(param_16, fa_vtime, _235);\n        fa_vel_cur = float3((_1002.fa_vel_vp * _1036).xyw);\n        fa_vel_prev = float3((_1002.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _124 [[buffer(0)]], constant fa_vel_params& _1002 [[buffer(2)]], constant fa_skin& _379 [[buffer(3)]], constant fa_material_vs& _235 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _379, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1273 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _379);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1273;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _124, _235, fa_pal_tex, fa_pal_smp, _379, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1002, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_124",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_235",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_379",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1002",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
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
    },
    "shadow": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _79)\n{\n    float3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * _79.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _79, constant fa_material_vs& _88)\n{\n    v.world_pos.x += (_79.fa_time.x * _88.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _79 [[buffer(0)]], constant fa_material_vs& _88 [[buffer(4)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _79);\n    vertex0(param_6, _79, _88);\n    out.gl_Position = _79.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_79",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_88",
            "msl_buffer_n": 4
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _79 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_79 >> 16) & 255), float((_79 >> 8) & 255), float(_79 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _267, thread uint& gl_VertexIndex)\n{\n    int _270 = int(_267.fa_skin_info.y);\n    if (_270 < 0)\n    {\n        return;\n    }\n    int param = _270;\n    float4 _279 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _285 = min(int(_279.x), 64);\n    int _289 = int(_279.y);\n    int _294 = max(int(_279.z), 1);\n    int _298 = int(_279.w);\n    int _301 = _298 & 1;\n    int _302 = 1 + _301;\n    int _306 = _302 + ((_298 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _289)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _346;\n    for (int i = 0; i < _285; i++)\n    {\n        int param_1 = (_270 + 1) + (i >> 1);\n        float4 _341 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _346 = _341.xy;\n        }\n        else\n        {\n            _346 = _341.zw;\n        }\n        int _364 = ((int(_346.x) * _289) + int(gl_VertexIndex)) * _306;\n        int param_2 = _364;\n        int param_3 = _294;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _346.y);\n        if (shading)\n        {\n            if (_301 != 0)\n            {\n                int param_4 = _364 + 1;\n                int param_5 = _294;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _346.y);\n            }\n            if ((_298 & 2) != 0)\n            {\n                int param_6 = _364 + _302;\n                int param_7 = _294;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _346.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _423 = tangent;\n    float3 _425 = _423.xyz + dt;\n    tangent.x = _425.x;\n    tangent.y = _425.y;\n    tangent.z = _425.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _267, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _267, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _102)\n{\n    float3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * _102.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _102, constant fa_material_vs& _111)\n{\n    v.world_pos.x += (_102.fa_time.x * _111.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _102 [[buffer(0)]], constant fa_skin& _267 [[buffer(3)]], constant fa_material_vs& _111 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _267, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _102);\n    vertex0(param_9, _102, _111);\n    out.gl_Position = _102.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_102",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_111",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_267",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _248)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_248.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _277 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _277;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _277 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _277 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _66 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_66 >> 16) & 255), float((_66 >> 8) & 255), float(_66 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _134 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _134) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_134 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _89, constant fa_material_vs& _98)\n{\n    v.world_pos.x += (_89.fa_time.x * _98.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_skin& _248 [[buffer(3)]], constant fa_material_vs& _98 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _424 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _248);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _424;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _89);\n    vertex0(param_9, _89, _98);\n    out.gl_Position = _89.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_89",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_98",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_248",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _267)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_267.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _296 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _296;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _296 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _296 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _267, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _395 = int(_267.fa_skin_info.y);\n    if (_395 < 0)\n    {\n        return;\n    }\n    int param = _395;\n    float4 _404 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _410 = min(int(_404.x), 64);\n    int _414 = int(_404.y);\n    int _419 = max(int(_404.z), 1);\n    int _423 = int(_404.w);\n    int _426 = _423 & 1;\n    int _427 = 1 + _426;\n    int _431 = _427 + ((_423 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _414)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _471;\n    for (int i = 0; i < _410; i++)\n    {\n        int param_1 = (_395 + 1) + (i >> 1);\n        float4 _466 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _471 = _466.xy;\n        }\n        else\n        {\n            _471 = _466.zw;\n        }\n        int _489 = ((int(_471.x) * _414) + int(gl_VertexIndex)) * _431;\n        int param_2 = _489;\n        int param_3 = _419;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _471.y);\n        if (shading)\n        {\n            if (_426 != 0)\n            {\n                int param_4 = _489 + 1;\n                int param_5 = _419;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _471.y);\n            }\n            if ((_423 & 2) != 0)\n            {\n                int param_6 = _489 + _427;\n                int param_7 = _419;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _471.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _548 = tangent;\n    float3 _550 = _548.xyz + dt;\n    tangent.x = _550.x;\n    tangent.y = _550.y;\n    tangent.z = _550.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _267, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _267, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _108)\n{\n    float3 _153 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _153) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_153 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * _108.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _108, constant fa_material_vs& _117)\n{\n    v.world_pos.x += (_108.fa_time.x * _117.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _108 [[buffer(0)]], constant fa_skin& _267 [[buffer(3)]], constant fa_material_vs& _117 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _635 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _267);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _267, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _635;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _108);\n    vertex0(param_12, _108, _117);\n    out.gl_Position = _108.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_108",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_117",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_267",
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
