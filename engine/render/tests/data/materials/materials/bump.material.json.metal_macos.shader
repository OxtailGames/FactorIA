{
  "format": "factoria.shader/1",
  "engine": "0.58.0",
  "template": "7277defae64fb0d735fde4788178600ac8bf6eb52fab7cdcdfb838aa3f625125",
  "slang": "metal_macos",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _182)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _182.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _71 = _62.fa_retro.x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        float2 _92 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        float2 _108 = (floor(((_93.xy / float2(_96)) * _92) + float2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _120;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _182, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _306 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float2 _447 = _306.uv;\n    VertexData param_6 = _306;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _182);\n    _447 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _62.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _339 = fa_retro_snap(param_7, _62);\n    float2 param_8 = _447;\n    float4 param_9 = _339;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _62);\n    gl_Position = _339;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], constant fa_material_vs& _182 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], sampler fa_vs_height_smp [[sampler(6)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, fa_vs_height, fa_vs_height_smp, _182, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _4930 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _670, thread float4& gl_FragCoord)\n{\n    float2 _8077;\n    if (_670.fa_retro_b.z > 0.5)\n    {\n        _8077 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8077 = uv;\n    }\n    return _8077;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1608 = _670.fa_cl_info.x < 0.0;\n    bool _1615;\n    if (!_1608)\n    {\n        _1615 = _670.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1615 = _1608;\n    }\n    bool _1623;\n    if (!_1615)\n    {\n        _1623 = _670.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1623 = _1615;\n    }\n    bool _1630;\n    if (!_1623)\n    {\n        _1630 = _670.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1630 = _1623;\n    }\n    bool _1637;\n    if (!_1630)\n    {\n        _1637 = _670.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1637 = _1630;\n    }\n    if (_1637)\n    {\n        return float4(0.0);\n    }\n    float4 _1647 = float4(world_pos, 1.0);\n    float _1653 = dot(_670.fa_cl_vpw, _1647);\n    if (!(_1653 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1675 = float2(dot(_670.fa_cl_vpx, _1647), dot(_670.fa_cl_vpy, _1647)) / float2(_1653);\n    int _1679 = int(_670.fa_cl_grid.x);\n    int _1683 = int(_670.fa_cl_grid.y);\n    int param = (int(_670.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_670.fa_cl_fwd.xyz, world_pos) + _670.fa_cl_fwd.w, _670.fa_cl_grid.w) / _670.fa_cl_grid.w) * _670.fa_cl_grid.z)), 0, int(_670.fa_cl_info.y) - 1) * _1683) + clamp(int(floor(((_1675.y * 0.5) + 0.5) * _670.fa_cl_grid.y)), 0, _1683 - 1)) * _1679)) + clamp(int(floor(((_1675.x * 0.5) + 0.5) * _670.fa_cl_grid.x)), 0, _1679 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1759 = fa_cluster_texel(param, _670, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1759.x), int(_1759.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6859 = dot(_670.fa_ct_fwd.xyz, world_pos) + _670.fa_ct_fwd.w;\n    float _6862 = fwidth(_6859);\n    bool _6865 = _670.fa_ct_b.y > 0.5;\n    bool _6872;\n    if (!_6865)\n    {\n        _6872 = _670.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6872 = _6865;\n    }\n    if (_6872)\n    {\n        fa_rt_slope = fast::min(1.5 * _6862, 0.100000001490116119384765625 * _6859);\n    }\n    fa_cl_ndir = int(_670.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6888 = fa_cluster_lookup(param, _670, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6888.x;\n    fa_cl_local = _6888.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8061 = fa_linear_to_srgb(param);\n        c = _8061;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8069 = fa_srgb_to_linear(param_1);\n            c = _8069;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _553;\n    if (bool(i.front_facing))\n    {\n        _553 = i.world_normal;\n    }\n    else\n    {\n        _553 = -i.world_normal;\n    }\n    float3 _577 = fast::normalize(i.world_tangent.xyz - (_553 * dot(_553, i.world_tangent.xyz)));\n    float3 _604 = fast::normalize(((_577 * m.x) + ((cross(_553, _577) * i.world_tangent.w) * m.y)) + (_553 * m.z));\n    float3 _607;\n    if (bool(i.front_facing))\n    {\n        _607 = _604;\n    }\n    else\n    {\n        _607 = -_604;\n    }\n    return _607;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _670, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n    float param = _670.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8209 = fa_tex_fix(param_2, param_3);\n    float4 _10730 = base_t;\n    _10730.x = _8209.x;\n    _10730.y = _8209.y;\n    _10730.z = _8209.z;\n    base_t = _10730;\n    float4 _8223 = (_10730 * _670.fa_base_color) * i.vertex_color;\n    float3 _10457 = i.world_normal;\n    float2 _10480 = float2(0.0);\n    if (_670.fa_maps.z > 0.5)\n    {\n        float param_4 = _670.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8258 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8258 * 2.0) - float3(1.0);\n        bool _8265 = _670.fa_layers_f.w > 0.5;\n        bool _8272;\n        if (_8265)\n        {\n            _8272 = _670.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8272 = _8265;\n        }\n        if (_8272)\n        {\n            _10480 = m.xy;\n        }\n        else\n        {\n            float3 _8281 = m;\n            float2 _8283 = _8281.xy * _670.fa_maps.x;\n            float3 _10738 = _8281;\n            _10738.x = _8283.x;\n            _10738.y = _8283.y;\n            m = _10738;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10738;\n            _10457 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n    float param_10 = _670.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8313 = fa_tex_fix(param_12, param_13);\n    float4 _10741 = mrt;\n    _10741.x = _8313.x;\n    _10741.y = _8313.y;\n    _10741.z = _8313.z;\n    mrt = _10741;\n    float4 _8343 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w));\n    float param_14 = _670.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8343.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8354 = fa_tex_fix(param_16, param_17);\n    float param_18 = _670.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_670.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8386 = fa_tex_fix(param_20, param_21);\n    float _10462 = _670.fa_layers_a.x;\n    float _10463 = _670.fa_layers_a.y;\n    float _10466 = _670.fa_layers_a.z;\n    float _10465 = _670.fa_layers_b.w;\n    float _10468 = _670.fa_layers_c.x;\n    if (_670.fa_layers_c.z > 0.5)\n    {\n        if (mod(_670.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _10462 *= _8354.y;\n            _10463 *= _8354.z;\n            _10465 *= _8343.w;\n        }\n        if (_670.fa_layers_c.z > 1.5)\n        {\n            _10466 *= mrt.x;\n            _10468 *= mrt.w;\n        }\n    }\n    return Surface{ _8223.xyz, _8223.w, _10457, fast::clamp(_670.fa_pbr.x * _8313.z, 0.0, 1.0), fast::clamp(_670.fa_pbr.y * _8313.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_670.fa_maps.y * (_8354.x - 1.0)), _670.fa_emissive.xyz + (_670.fa_model_emissive.xyz * _8386), _10462, _10463, _670.fa_layers_b.xyz, _10465, _10466, _670.fa_layers_a.w, _10468, _670.fa_layers_c.y, _670.fa_layers_d.xyz, _670.fa_tr_a.x, _670.fa_tr_a.y, _670.fa_tr_b.xyz, _670.fa_tr_a.z, _670.fa_layers_e.x, _670.fa_layers_e.y, _670.fa_layers_e.z, _670.fa_layers_f.xyz, _670.fa_layers_e.w, _10480 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> height, sampler height_smp)\n{\n    s.albedo *= mix(0.5, 1.0, height.sample(height_smp, i.uv).x);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1839 = rect.zw - rect.xy;\n    float2 _1843 = _1839 * atlas;\n    float2 _1847 = ddx * _1843;\n    float2 _1851 = ddy * _1843;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1839)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1847, _1847), dot(_1851, _1851)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1884 = _670.fa_counts.y < 0.5;\n    bool _1891;\n    if (!_1884)\n    {\n        _1891 = _670.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1891 = _1884;\n    }\n    if (_1891)\n    {\n        return;\n    }\n    float3 _1897 = dfdx(world_pos);\n    float3 _1900 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1904 = fa_cluster_texel(param, _670, fa_light_tex, fa_shadow_smp);\n    int _1908 = int(_1904.w);\n    if (_1908 < 1)\n    {\n        return;\n    }\n    int _1918 = int(_670.fa_counts.y + 0.5);\n    int param_1 = _1918;\n    float4 _1922 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1925 = _1922.yz;\n    int _1929 = int(_1922.w);\n    int param_2 = _1918 + 1;\n    float4 _1934 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1935 = _1934.x;\n    int _1941 = int(_670.fa_counts.w + 0.5) - 1;\n    int _1945 = int(_1904.z);\n    float3 _2210;\n    for (int k = 0; k < _1908; k++)\n    {\n        int _1958 = _1945 + k;\n        int param_3 = _1929 + (_1958 >> 2);\n        int _1975 = (_1918 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1958 & 3]) * 7);\n        int param_4 = _1975 + 6;\n        float4 _1980 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1980.w + 0.5) >> _1941) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1975;\n        float4 _1995 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1975 + 1;\n        float4 _2000 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1975 + 2;\n        float4 _2005 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2008 = _1995.xyz;\n        float _2013 = dot(_2008, world_pos) + _1995.w;\n        float3 _2015 = _2000.xyz;\n        float _2020 = dot(_2015, world_pos) + _2000.w;\n        float3 _2022 = _2005.xyz;\n        float _2027 = dot(_2022, world_pos) + _2005.w;\n        bool _2032 = abs(_2013) > 0.5;\n        bool _2040;\n        if (!_2032)\n        {\n            _2040 = abs(_2020) > 0.5;\n        }\n        else\n        {\n            _2040 = _2032;\n        }\n        bool _2048;\n        if (!_2040)\n        {\n            _2048 = abs(_2027) > 0.5;\n        }\n        else\n        {\n            _2048 = _2040;\n        }\n        if (_2048)\n        {\n            continue;\n        }\n        float _2063 = fast::clamp(dot(geo_normal, fast::normalize(_2022)) * _1980.z, 0.0, 1.0);\n        if (_2063 <= 0.0)\n        {\n            continue;\n        }\n        float _2083 = (fast::clamp((0.5 - abs(_2027)) * 10.0, 0.0, 1.0) * _2063) * _1980.x;\n        float2 _2091 = float2(_2013 + 0.5, 0.5 - _2020);\n        float2 _2101 = float2(dot(_2008, _1897), dot(_2015, _1897));\n        float2 _2111 = float2(dot(_2008, _1900), dot(_2015, _1900));\n        int param_8 = _1975 + 5;\n        float4 _2116 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1975 + 3;\n        float4 _2121 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1975 + 4;\n        float4 _2126 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2116.xyz;\n        bool _2136 = _2121.z > _2121.x;\n        if (_2136)\n        {\n            float4 param_11 = _2121;\n            float2 param_12 = _2091;\n            float2 param_13 = _1925;\n            float2 param_14 = _2101;\n            float2 param_15 = _2111;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1935 > 0.5) && (_1935 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2162 = fa_dc_to_linear(param_16);\n                float4 _10557 = tx;\n                _10557.x = _2162.x;\n                _10557.y = _2162.y;\n                _10557.z = _2162.z;\n                tx = _10557;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2083 * tex_a) * _2116.w, 0.0, 1.0)));\n        if (_2126.z > _2126.x)\n        {\n            float4 param_17 = _2126;\n            float2 param_18 = _2091;\n            float2 param_19 = _1925;\n            float2 param_20 = _2101;\n            float2 param_21 = _2111;\n            float4 _2206 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1935 > 1.5)\n            {\n                float3 param_22 = _2206.xyz;\n                float3 _2216 = fa_dc_to_srgb(param_22);\n                _2210 = _2216;\n            }\n            else\n            {\n                _2210 = _2206.xyz;\n            }\n            float3 _2225 = (_2210 * 2.0) - float3(1.0);\n            float2 _2230 = _2225.xy * _1980.y;\n            float3 _2252 = (fast::normalize(_2008) * _2230.x) + (fast::normalize(_2015) * _2230.y);\n            float3 _2255 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2255, fast::normalize((_2255 * fast::max(_2225.z, 0.0500000007450580596923828125)) + (_2252 - (_2255 * dot(_2255, _2252)))), float3(fast::clamp(_2083 * (_2136 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _4855 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4863 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4866 = int(_4855);\n    int _4869 = int(_4863);\n    float _4879 = _4863 - float(_4869);\n    int _4934 = (_4866 * 9) + _4869;\n    int _4954 = ((_4866 + 1) * 9) + _4869;\n    return mix(mix(_4930[_4934], _4930[_4934 + 1], _4879), mix(_4930[_4954], _4930[_4954 + 1], _4879), _4855 - float(_4866));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _10366 = false;\n    float _10367 = 1.0;\n    float _10368 = 1.0;\n    float _10369 = 1.0;\n    float _10370 = 0.0;\n    float _10371 = 0.0;\n    float _10372 = 0.0;\n    float _10373 = 0.0;\n    float _10375 = 1.0;\n    bool _10376 = false;\n    float3 _10377 = float3(0.0);\n    float _10378 = 1.0;\n    float _10379 = 1.0;\n    float _10380 = 1.0;\n    float _10381 = 0.0;\n    float _10382 = 0.0;\n    float3 _10383 = float3(1.0, 0.0, 0.0);\n    float3 _10384 = float3(0.0, 0.0, 1.0);\n    float _10385 = 1.0;\n    float _10386 = 1.0;\n    bool _10387 = false;\n    float _10388 = 0.0;\n    float3 _10389 = float3(1.0, 0.0, 0.0);\n    float _10390 = 0.0;\n    float _10391 = 0.0;\n    float3 _10392 = float3(1.0);\n    float _10393 = 0.0;\n    float _5014 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5018 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5023 = (_5014 != 1.0) || (_5018 != 1.5);\n    bool _5032;\n    if (!_5023)\n    {\n        _5032 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5032 = _5023;\n    }\n    if (_5032)\n    {\n        float _5040 = (_5018 - 1.0) / (_5018 + 1.0);\n        f0 = mix(fast::min(float3(_5040 * _5040) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5014, s.albedo, float3(metallic));\n        _10367 = mix(_5014, 1.0, metallic);\n        _10366 = true;\n    }\n    float _5067 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5067 > 0.0)\n    {\n        float _5075 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10370 = _5067;\n        _10371 = _5075;\n        float _5082 = _5075 * _5075;\n        _10372 = _5082;\n        _10373 = _5082 * _5082;\n        float _5094 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10375 = _5094;\n        _10368 = 1.0 - (_5067 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5094, 0.0, 1.0), 5.0))));\n        _10366 = true;\n    }\n    float3 _5113 = fast::max(s.sheen_color, float3(0.0));\n    float _5122 = fast::max(_5113.x, fast::max(_5113.y, _5113.z));\n    if (_5122 > 0.0)\n    {\n        float _5130 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10376 = true;\n        _10377 = _5113;\n        _10378 = _5130;\n        _10379 = _5130 * _5130;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5130;\n        float _5147 = fa_sheen_albedo(param, param_1);\n        _10381 = _5147;\n        _10380 = 1.0 - fast::min(_5122 * _5147, 1.0);\n        _10366 = true;\n    }\n    _10369 = _10368 * _10380;\n    float _5166 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5166 != 0.0)\n    {\n        float3 _5181 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5181;\n        if (dot(_5181, _5181) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5197 = t;\n        float3 _5198 = fast::normalize(_5197);\n        t = _5198;\n        float3 _5223 = fast::normalize((_5198 * cos(s.anisotropy_rotation)) + ((cross(n, _5198) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10383 = _5223;\n        _10384 = cross(n, _5223);\n        float _5233 = roughness * roughness;\n        float _5239 = mix(_5233, 1.0, _5166 * _5166);\n        bool _5241 = _5166 > 0.0;\n        _10385 = _5241 ? _5239 : _5233;\n        _10386 = _5241 ? _5233 : _5239;\n        _10382 = _5166;\n        _10366 = true;\n    }\n    float _5258 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5258 > 0.0)\n    {\n        float3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5288 = t_1;\n        float3 _5289 = fast::normalize(_5288);\n        t_1 = _5289;\n        float3 _5298 = cross(n, _5289) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10389 = fast::normalize((t_1 * s.hair_flow.x) + (_5298 * s.hair_flow.y));\n        }\n        else\n        {\n            _10389 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5298 * sin(s.anisotropy_rotation)));\n        }\n        _10387 = true;\n        _10388 = _5258;\n        _10390 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _10391 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10392 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _10393 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5258;\n        _10366 = true;\n    }\n    return FaLayers{ short(_10366), _10367, _10368, _10369, _10370, _10371, _10372, _10373, i.world_normal, _10375, short(_10376), _10377, _10378, _10379, _10380, _10381, _10382, _10383, _10384, _10385, _10386, short(_10387), _10388, _10389, _10390, _10391, _10392, _10393 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _670, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_670.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4022 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4022;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _670, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4668 = (1.0 - _670.fa_rpa_tile.w) - _670.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _4673 = _670.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_4668 > 0.0005000000237487256526947021484375)\n    {\n        if (_4673)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _670.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _670, fa_env_smp, fa_probe_atlas) * _4668;\n            }\n        }\n        else\n        {\n            amb = _670.fa_ambient.xyz * _4668;\n        }\n    }\n    bool _4724 = _670.fa_rpa_tile.w > 0.0;\n    if (_4724)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _670.fa_rpa_tile.xy;\n            float param_4 = _670.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _670, fa_env_smp, fa_probe_atlas) * _670.fa_rpa_tile.w);\n        }\n    }\n    bool _4755 = _670.fa_rpb_tile.w > 0.0;\n    if (_4755)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _670.fa_rpb_tile.xy;\n            float param_7 = _670.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _670, fa_env_smp, fa_probe_atlas) * _670.fa_rpb_tile.w);\n        }\n    }\n    if ((_4673 || _4724) || _4755)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4042 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4045 = _4042.x;\n    float _4047 = _4042.z;\n    float2 e = float2(_4045, _4047);\n    if (_4042.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4047)) * ((_4045 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4045)) * ((_4047 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _8509 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _8514 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _8519 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _8524 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _8527 = _8524.z < 0.5;\n    bool _8535;\n    if (!_8527)\n    {\n        _8535 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _8535 = _8527;\n    }\n    if (_8535)\n    {\n        return float3(0.0);\n    }\n    float _8542 = fast::max(_8509.w, 9.9999997473787516355514526367188e-05);\n    float3 _8545 = _8514.xyz;\n    float3 _8549 = _8509.xyz;\n    float3 _8553 = (fa_world_pos - _8549) / float3(_8542);\n    float3 _8562 = fast::min(_8553 + float3(0.5), (_8545 - float3(0.5)) - _8553);\n    float _8571 = fast::min(_8562.x, fast::min(_8562.y, _8562.z));\n    if (!(_8571 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _8586 = _8545 - float3(1.0);\n    float3 _8587 = fast::clamp(_8553, float3(0.0), _8586);\n    float3 _8595 = fast::min(floor(_8587), fast::max(_8545 - float3(2.0), float3(0.0)));\n    float3 _8599 = _8587 - _8595;\n    float3 _8610 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8542));\n    int _8615 = int(_8519.y + 0.5);\n    float _8620 = 0.3257350027561187744140625 * n.y;\n    float _8624 = 0.3257350027561187744140625 * n.z;\n    float _8628 = 0.3257350027561187744140625 * n.x;\n    float _8635 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8642 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8651 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8658 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8671 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _8678 = 8 + int(_8524.w);\n    float _8705;\n    float _8718;\n    float _8732;\n    for (int k = 0; k < _8678; k++)\n    {\n        float _8691 = float(k & 1);\n        float _8695 = float((k >> 1) & 1);\n        float _8699 = float((k >> 2) & 1);\n        if (_8691 > 0.5)\n        {\n            _8705 = _8599.x;\n        }\n        else\n        {\n            _8705 = 1.0 - _8599.x;\n        }\n        if (_8695 > 0.5)\n        {\n            _8718 = _8599.y;\n        }\n        else\n        {\n            _8718 = 1.0 - _8599.y;\n        }\n        if (_8699 > 0.5)\n        {\n            _8732 = _8599.z;\n        }\n        else\n        {\n            _8732 = 1.0 - _8599.z;\n        }\n        float _8742 = (_8705 * _8718) * _8732;\n        if (!(_8742 > 0.0))\n        {\n            continue;\n        }\n        float3 _8755 = fast::min(_8595 + float3(_8691, _8695, _8699), _8586);\n        int _8775 = int(((_8519.x + _8755.x) + (_8514.x * (_8755.y + (_8514.y * _8755.z)))) + 0.5);\n        float2 _8790 = float2(float(_8775 % _8615) * 10.0, 1024.0 + (float(_8775 / _8615) * 11.0));\n        float2 param_4 = _8790 + float2(9.5, 10.5);\n        float4 _8798 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _8801 = _8798.y < 0.5;\n        bool _8810;\n        if (!_8801)\n        {\n            _8810 = _8798.x > _8524.y;\n        }\n        else\n        {\n            _8810 = _8801;\n        }\n        if (_8810)\n        {\n            continue;\n        }\n        float3 _8822 = _8610 - (_8549 + (_8755 * _8542));\n        float _8825 = length(_8822);\n        float3 _8831 = _8822 / float3(fast::max(_8825, 9.9999997473787516355514526367188e-05));\n        float _8841 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_8831, n) + 1.0) * 0.5);\n        float w = _8742 * (_8841 * _8841);\n        float3 param_5 = _8831;\n        float2 param_6 = (_8790 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _8860 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _8867 = _8825 / fast::max(_8519.z, 9.9999997473787516355514526367188e-05);\n        float _8870 = _8860.x;\n        if (_8867 > _8870)\n        {\n            float _8883 = fast::max(_8860.y - (_8870 * _8870), 0.0);\n            float _8888 = _8867 - _8870;\n            float _8897 = _8883 / fast::max(_8883 + (_8888 * _8888), 9.9999999600419720025001879548654e-13);\n            w *= ((_8897 * _8897) * _8897);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _8790 + float2(0.5, 10.5);\n        float2 param_8 = _8790 + float2(1.5, 10.5);\n        float2 param_9 = _8790 + float2(2.5, 10.5);\n        float2 param_10 = _8790 + float2(3.5, 10.5);\n        float2 param_11 = _8790 + float2(4.5, 10.5);\n        float2 param_12 = _8790 + float2(5.5, 10.5);\n        float2 param_13 = _8790 + float2(6.5, 10.5);\n        float2 param_14 = _8790 + float2(7.5, 10.5);\n        float2 param_15 = _8790 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _8620)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _8624)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _8628)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _8635)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _8642)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _8651)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _8658)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _8671)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_8571 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9022;\n    if (_670.fa_gi.z > 0.5)\n    {\n        _9022 = _8524.x;\n    }\n    else\n    {\n        _9022 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_8519.w * _9022);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    float3 _9046 = fast::normalize(_670.fa_camera_pos.xyz - fa_world_pos);\n    int _9051 = int(_670.fa_gi.x + 0.5);\n    int _9056 = int(_670.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9056) && (k < 8); k++)\n    {\n        int param = _9051 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9046;\n        float3 _9081 = fa_gi_grid(param, param_1, param_2, param_3, _670, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9086 = param_3 * left;\n        acc += (_9081 * _9086);\n        left -= _9086;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_670.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _9115 = fa_gi_light(param, param_1, _670, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _9115;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _670, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_670.fa_gi_px.x > 0.5)\n    {\n        float4 _9157 = float4(fa_world_pos, 1.0);\n        float2 _9176 = float2(dot(_670.fa_ct_vpx, _9157), dot(_670.fa_ct_vpy, _9157)) / float2(fast::max(dot(_670.fa_ct_vpw, _9157), 9.9999997473787516355514526367188e-05));\n        float _9185;\n        if (_670.fa_ct_a.y > 0.5)\n        {\n            _9185 = (_9176.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9185 = 0.5 - (_9176.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_9176.x * 0.5) + 0.5, _9185) * _670.fa_ct_a.zw), int2(0), int2(_670.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_670.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _670.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _670, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_670.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _670, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_670.fa_cl_info.x) + int(_670.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _670, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _670)\n{\n    return li * ((_670.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _670) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6829;\n    if (fa_lm.z > 0.5)\n    {\n        _6829 = 0.0;\n    }\n    else\n    {\n        _6829 = 1.0 - fast::clamp(_670.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _6840 = _6829 < 1.0;\n    bool _6846;\n    if (_6840)\n    {\n        int param = li;\n        _6846 = fa_light_baked(param, _670, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _6846 = _6840;\n    }\n    return _6846 ? _6829 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _670) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _857 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _870 = (c - (ru * hx)) - p;\n        float3 _876 = ru * (2.0 * hx);\n        float _882 = fast::max(dot(_876, _876), 9.9999999392252902907785028219223e-09);\n        float _886 = dot(_870, _876);\n        float t = fast::clamp((-_886) / _882, 0.0, 1.0);\n        if (_857)\n        {\n            float _901 = dot(r, _876);\n            float _907 = _882 - (_901 * _901);\n            if (abs(_907) > (9.9999997473787516355514526367188e-06 * _882))\n            {\n                t = fast::clamp(((dot(r, _870) * _901) - _886) / _907, 0.0, 1.0);\n            }\n        }\n        return (p + _870) + (_876 * t);\n    }\n    float3 q = p;\n    float _939 = dot(r, axis);\n    bool _947;\n    if (_857)\n    {\n        _947 = abs(_939) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _947 = _857;\n    }\n    if (_947)\n    {\n        float _957 = dot(c - p, axis) / _939;\n        if (_957 > 0.0)\n        {\n            q = p + (r * _957);\n        }\n    }\n    float3 _970 = q - c;\n    float2 xy = float2(dot(_970, ru), dot(_970, uu));\n    if (shape > 0.5)\n    {\n        float _985 = length(xy);\n        if (_985 > hx)\n        {\n            xy *= (hx / _985);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _619 = abs(d);\n    float _621 = _619.x;\n    float _623 = _619.y;\n    bool _624 = _621 >= _623;\n    bool _632;\n    if (_624)\n    {\n        _632 = _621 >= _619.z;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    int _633;\n    if (_632)\n    {\n        _633 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _647;\n        if (_623 >= _619.z)\n        {\n            _647 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _647 = (d.z > 0.0) ? 4 : 5;\n        }\n        _633 = _647;\n    }\n    return _633;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _777 = dot(d, right);\n    float _781 = dot(d, up);\n    float _792;\n    if (((_777 * _777) + (_781 * _781)) > 1.0000000133514319600180897396058e-10)\n    {\n        _792 = precise::atan2(_781, _777) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _792 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_792 - floor(_792)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area)\n{\n    int param = li;\n    int _1023 = fa_light_base(param, _670);\n    bool _1027 = _670.fa_ambient.w > 4.5;\n    int param_1 = _1023;\n    float4 _1031 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1023 + 1;\n    float4 _1036 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1039 = _1036.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1051 = _1027 && (_1039 > 2.5);\n    fa_light_is_area = _1051;\n    bool _1053 = _1039 < 0.5;\n    float3 l;\n    if (_1053)\n    {\n        l = fast::normalize(_1031.xyz);\n        if (_1027)\n        {\n            int param_3 = _1023 + 6;\n            float4 _1067 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1067.z > 0.5)\n            {\n                int param_4 = _1023 + 4;\n                float4 _1077 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1023 + 5;\n                float4 _1082 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1067.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1077.xyz) * _1077.w, (-dot(world_pos, _1082.xyz)) * _1082.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1112 = _1031.xyz;\n        float3 _1114 = _1112 - world_pos;\n        float3 to_light = _1114;\n        float _1117 = length(_1114);\n        float reach = _1117;\n        bool front = true;\n        if (_1051)\n        {\n            int param_8 = _1023 + 7;\n            reach = fast::max(_1117 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1023 + 4;\n            float4 _1141 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1023 + 5;\n            float4 _1146 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1023 + 6;\n            float4 _1151 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1152 = _1151.w;\n            int param_12 = _1023 + 2;\n            float3 _1159 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1161 = _1152 > 1.5;\n            bool _1169;\n            if (!_1161)\n            {\n                _1169 = dot(_1159, to_light) < 0.0;\n            }\n            else\n            {\n                _1169 = _1161;\n            }\n            front = _1169;\n            float3 r = float3(0.0);\n            float3 _1178 = _670.fa_camera_pos.xyz - world_pos;\n            bool _1182 = dot(n, n) > 0.5;\n            bool _1190;\n            if (_1182)\n            {\n                _1190 = dot(_1178, _1178) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1190 = _1182;\n            }\n            if (_1190)\n            {\n                r = reflect(-fast::normalize(_1178), fast::normalize(n));\n            }\n            float3 param_13 = _1112;\n            float3 param_14 = _1159;\n            float3 param_15 = _1141.xyz;\n            float3 param_16 = _1146.xyz;\n            float param_17 = _1141.w;\n            float param_18 = _1146.w;\n            float param_19 = _1152;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1226 = length(to_light);\n        dist = _1226;\n        l = to_light / float3(fast::max(_1226, 9.9999997473787516355514526367188e-05));\n        float _1240 = reach / fast::max(_1031.w, 0.001000000047497451305389404296875);\n        float _1246 = fast::clamp(1.0 - (_1240 * _1240), 0.0, 1.0);\n        float _1248;\n        if (front)\n        {\n            _1248 = _1246 * _1246;\n        }\n        else\n        {\n            _1248 = 0.0;\n        }\n        atten = _1248;\n        bool _1259 = _1039 < 2.5;\n        if ((_1039 > 1.5) && _1259)\n        {\n            int param_22 = _1023 + 2;\n            float4 _1267 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1277 = _1267.w;\n            int param_23 = _1023 + 3;\n            float4 _1282 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1283 = _1282.x;\n            float cos_inner = _1283;\n            if (_1283 > 1.5)\n            {\n                cos_inner = mix(_1277, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1277, cos_inner, dot(-l, fast::normalize(_1267.xyz)));\n        }\n        if (_1027 && (_1039 < 1.5))\n        {\n            int param_24 = _1023 + 6;\n            float4 _1307 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1307.z > 0.5)\n            {\n                float3 _1315 = -to_light;\n                int param_25 = _1023 + 4;\n                int param_26 = _1023 + 5;\n                float3 _1329 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1333 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1342 = float3(dot(_1315, _1329), dot(_1315, _1333), dot(_1315, cross(_1329, _1333)));\n                float3 param_27 = _1342;\n                int _1346 = fa_cube_face(param_27);\n                int param_28 = _1346;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1373 = float2(dot(_1342, cross(param_29, param_30)), dot(_1342, param_30)) / float2(fast::max(dot(_1342, param_29), 9.9999997473787516355514526367188e-05));\n                int _1377 = _1346 / 3;\n                float2 param_31 = _1307.xy + (float2(float(_1346 - (_1377 * 3)), float(_1377)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1373.x), 0.5 - (0.5 * _1373.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1023 + 7;\n            float4 _1407 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1407.z > 0.5)\n            {\n                int param_34 = _1023 + 2;\n                int param_35 = _1023 + 4;\n                int param_36 = _1023 + 5;\n                float2 param_37 = _1407.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1027 && _1259)\n            {\n                int param_42 = _1023 + 6;\n                float4 _1454 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1023 + 7;\n                float4 _1459 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1462 = _1454.z > 0.5;\n                bool _1469;\n                if (!_1462)\n                {\n                    _1469 = _1459.z > 0.5;\n                }\n                else\n                {\n                    _1469 = _1462;\n                }\n                if (_1469)\n                {\n                    int param_44 = _1023 + 2;\n                    float4 _1476 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1480 = fast::normalize(_1476.xyz);\n                    int param_45 = _1023 + 4;\n                    float4 _1485 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1023 + 5;\n                    float4 _1490 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1462)\n                    {\n                        float3 _1498 = -to_light;\n                        float _1505 = _1476.w;\n                        float _1521 = 0.5 / fast::max(dot(_1498, _1480) * (sqrt(fast::max(1.0 - (_1505 * _1505), 0.0)) / fast::max(_1505, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1454.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1498, _1485.xyz) * _1521), 0.5 - (dot(_1498, _1490.xyz) * _1521));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1459.z > 0.5)\n                    {\n                        float2 param_49 = _1459.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1480;\n                        float3 param_52 = _1485.xyz;\n                        float3 param_53 = _1490.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10354 = _1036.xyz * atten;\n    if (_1027)\n    {\n        _10354 *= fa_light_tint;\n    }\n    int _1590;\n    if (_1053)\n    {\n        _1590 = 0;\n    }\n    else\n    {\n        _1590 = ((_1039 > 1.5) && (_1039 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _10354, atten, 1.0, dist, _1590 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2332)\n{\n    float _2322;\n    if (i == 0)\n    {\n        _2322 = _2332.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2338;\n        if (i == 1)\n        {\n            _2338 = _2332.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2346;\n            if (i == 2)\n            {\n                _2346 = _2332.fa_shadow_split.z;\n            }\n            else\n            {\n                _2346 = _2332.fa_shadow_split.w;\n            }\n            _2338 = _2346;\n        }\n        _2322 = _2338;\n    }\n    return _2322;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2379 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2383;\n    if (conv.x < 0.5)\n    {\n        _2383 = _2379;\n    }\n    else\n    {\n        _2383 = (conv.y * conv.z) / (conv.z - (_2379 * (conv.z - conv.y)));\n    }\n    return _2383;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(thread float4& gl_FragCoord)\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2429 = fa_shadow_noise(gl_FragCoord) * 6.283185482025146484375;\n    float2 _2435 = float2(cos(_2429), sin(_2429));\n    float2 dir = _2435;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2444;\n        if (k < 0.0)\n        {\n            _2444 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2444 = k;\n        }\n        float _2463 = fast::clamp((_2444 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2482 = sqrt((float(i) + 0.5) * 0.0625) * _2463;\n            float2 param_3 = uv + (dir * (_2332.fa_shadow_bias.zw * _2482));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2496 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2496 < (zr - (_2482 * plane)))\n            {\n                sum += _2496;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2524 = sum / cnt;\n        float _2534;\n        if (k < 0.0)\n        {\n            _2534 = (-k) / fast::max(_2524, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2534 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2524, 0.0) * unit) * _2534) / texel_m, 1.5, 16.0);\n        dir = _2435;\n    }\n    float lit = 0.0;\n    int _2560 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2560; i_1++)\n    {\n        float _2579 = sqrt((float(i_1) + 0.5) / float(_2560)) * radius;\n        float2 param_7 = uv + (dir * (_2332.fa_shadow_bias.zw * _2579));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2579 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2560);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex)\n{\n    float _2625 = fast::max(_2332.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2630 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2636 = sqrt(1.0 - (_2630 * _2630));\n    float _2644 = fast::min(_2636 / fast::max(_2630, 0.20000000298023223876953125), 4.0);\n    float _2649;\n    if (_2332.fa_shadow_bias.y > 0.0)\n    {\n        _2649 = _2332.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2649 = 1.5 * _2332.fa_shadow_info[ci].x;\n    }\n    float4 _2674 = _2332.fa_shadow_mat[ci] * float4(world + (n * (_2649 * _2636)), 1.0);\n    float _2681 = _2674.x;\n    bool _2684 = _2681 < _2332.fa_shadow_rect[ci].x;\n    bool _2693;\n    if (!_2684)\n    {\n        _2693 = _2681 > _2332.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2693 = _2684;\n    }\n    bool _2702;\n    if (!_2693)\n    {\n        _2702 = _2674.y < _2332.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2702 = _2693;\n    }\n    bool _2711;\n    if (!_2702)\n    {\n        _2711 = _2674.y > _2332.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2711 = _2702;\n    }\n    bool _2718;\n    if (!_2711)\n    {\n        _2718 = _2674.z > 1.0;\n    }\n    else\n    {\n        _2718 = _2711;\n    }\n    if (_2718)\n    {\n        return -1.0;\n    }\n    float _2726;\n    if (_2332.fa_shadow_bias.x > 0.0)\n    {\n        _2726 = _2332.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2726 = 1.5 * _2332.fa_shadow_info[ci].x;\n    }\n    float2 param = _2674.xy;\n    float4 param_1 = _2332.fa_shadow_rect[ci];\n    float param_2 = _2674.z - ((_2726 * (1.0 + (0.5 * _2644))) / _2625);\n    float param_3 = _2332.fa_shadow_info[ci].x;\n    float param_4 = _2625;\n    float param_5 = _2625 * 0.25;\n    float param_6 = ((_2332.fa_shadow_info[ci].x * fast::min(_2644, 3.0)) * 0.5) / _2625;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2332.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2332.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _670, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex)\n{\n    if (_670.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3104 = int(_2332.fa_shadow_cfg.x + 0.5);\n    if (_3104 < 1)\n    {\n        return 1.0;\n    }\n    float _3119 = dot(world - _2332.fa_shadow_eye.xyz, _2332.fa_shadow_fwd.xyz);\n    int param = _3104 - 1;\n    if (_3119 > fa_shadow_split_at(param, _2332))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3131 = _3104 > 1;\n    bool _3138;\n    if (_3131)\n    {\n        _3138 = _3119 > _2332.fa_shadow_split.x;\n    }\n    else\n    {\n        _3138 = _3131;\n    }\n    if (_3138)\n    {\n        ci = 1;\n    }\n    bool _3142 = _3104 > 2;\n    bool _3149;\n    if (_3142)\n    {\n        _3149 = _3119 > _2332.fa_shadow_split.y;\n    }\n    else\n    {\n        _3149 = _3142;\n    }\n    if (_3149)\n    {\n        ci = 2;\n    }\n    bool _3153 = _3104 > 3;\n    bool _3160;\n    if (_3153)\n    {\n        _3160 = _3119 > _2332.fa_shadow_split.z;\n    }\n    else\n    {\n        _3160 = _3153;\n    }\n    if (_3160)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3171 = min(_3104, 4);\n    float _3212;\n    for (int c = ci; c < _3171; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3191 = fa_shadow_cascade(param_1, param_2, param_3, param_4, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3191;\n            break;\n        }\n        if (_3191 < 0.0)\n        {\n            continue;\n        }\n        s = _3191;\n        ci = c;\n        if (_2332.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3212 = fa_shadow_split_at(param_5, _2332);\n            }\n            else\n            {\n                _3212 = _2332.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3231 = _2332.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2332) - _3212, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3119 - (fa_shadow_split_at(param_7, _2332) - _3231)) / _3231, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3263;\n        if ((ci + 1) < _3104)\n        {\n            _3263 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3263 = 1.0;\n        }\n        s = mix(s, _3263, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _670, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3371 = _670.fa_ct_b.y > 0.5;\n    bool _3377;\n    if (_3371)\n    {\n        _3377 = _670.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3377 = _3371;\n    }\n    if (_3377)\n    {\n        float _3391 = dot(_670.fa_ct_fwd.xyz, fa_world_pos) + _670.fa_ct_fwd.w;\n        float4 _3399 = float4(fa_world_pos, 1.0);\n        float _3405 = dot(_670.fa_ct_vpw, _3399);\n        if (_3405 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3424 = float2(dot(_670.fa_ct_vpx, _3399), dot(_670.fa_ct_vpy, _3399)) / float2(_3405);\n            float _3429 = (_3424.x * 0.5) + 0.5;\n            float _3433;\n            if (_670.fa_ct_a.y > 0.5)\n            {\n                _3433 = (_3424.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3433 = 0.5 - (_3424.y * 0.5);\n            }\n            bool _3449 = _3429 >= 0.0;\n            bool _3455;\n            if (_3449)\n            {\n                _3455 = _3429 < 1.0;\n            }\n            else\n            {\n                _3455 = _3449;\n            }\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3433 >= 0.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3433 < 1.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            if (_3467)\n            {\n                float4 _3492 = fa_screen_tex.read(uint2(clamp(int2(float2(_3429, _3433) * _670.fa_ct_a.zw), int2(0), int2(_670.fa_ct_a.zw) - int2(1))), 0);\n                bool _3495 = _3492.w > 0.5;\n                bool _3511;\n                if (_3495)\n                {\n                    _3511 = abs(_3391 - _3492.x) <= (((0.00200000009499490261077880859375 * _3391) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3511 = _3495;\n                }\n                if (_3511)\n                {\n                    rt_hit = true;\n                    rt_vis = _3492.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3518 = !rt_hit;\n    bool _3525;\n    if (!_3518)\n    {\n        _3525 = _670.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3525 = _3518;\n    }\n    if (_3525)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2, _670, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3541;\n        if (_670.fa_ct_b.z > 0.5)\n        {\n            _3541 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3541 = rt_vis;\n        }\n        return _3541;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3564 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _3567 = _3564.w > 0.5;\n    bool _3577;\n    if (_3567)\n    {\n        _3577 = abs(d - _3564.x) <= tol;\n    }\n    else\n    {\n        _3577 = _3567;\n    }\n    if (_3577)\n    {\n        best = fast::min(best, mod(floor(_3564.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex)\n{\n    bool _2784 = _670.fa_pbr.z < 0.5;\n    bool _2791;\n    if (!_2784)\n    {\n        _2791 = _2332.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2791 = _2784;\n    }\n    if (_2791)\n    {\n        return 1.0;\n    }\n    int param = (int(_2332.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2804 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2805 = _2804.x;\n    if (_2805 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2814 = int(_2805 + 0.5);\n    int param_1 = _2814;\n    float4 _2818 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2814 + 1;\n    float4 _2823 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2826 = _2818.y;\n    if (_2826 > 0.0)\n    {\n        float _2843 = 1.0 - smoothstep(0.75 * _2826, _2826, length(world - _2332.fa_shadow_eye.xyz));\n        fade = _2843;\n        if (_2843 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2818.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2867 = (_2814 + 2) + (face * 6);\n    int param_4 = _2867;\n    int param_5 = _2867 + 1;\n    int param_6 = _2867 + 3;\n    float4 _2881 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2867 + 4;\n    float4 _2886 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2867 + 5;\n    float4 _2891 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _2903 = _2891.x * fast::max(dot(_2881, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2908 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2931 = fast::clamp(dot(n, _2881.xyz), -1.0, 1.0);\n    float _2950 = fast::min(sqrt(1.0 - (_2931 * _2931)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2881, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2953 = _2823.y;\n    float _2955;\n    if (_2953 > 0.0)\n    {\n        _2955 = _2953;\n    }\n    else\n    {\n        _2955 = 1.5 * _2903;\n    }\n    float4 _2975 = float4(world + (n * (_2955 * sqrt(1.0 - (_2908 * _2908)))), 1.0);\n    float _2979 = dot(_2881, _2975);\n    float _2982 = _2891.y;\n    if (_2979 < _2982)\n    {\n        return 1.0;\n    }\n    float2 _2997 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _2975), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _2975)) / float2(_2979);\n    float _2999 = _2997.x;\n    bool _3002 = _2999 < _2886.x;\n    bool _3011;\n    if (!_3002)\n    {\n        _3011 = _2999 > _2886.z;\n    }\n    else\n    {\n        _3011 = _3002;\n    }\n    bool _3020;\n    if (!_3011)\n    {\n        _3020 = _2997.y < _2886.y;\n    }\n    else\n    {\n        _3020 = _3011;\n    }\n    bool _3029;\n    if (!_3020)\n    {\n        _3029 = _2997.y > _2886.w;\n    }\n    else\n    {\n        _3029 = _3020;\n    }\n    if (_3029)\n    {\n        return 1.0;\n    }\n    float _3035 = _2823.x;\n    float _3037;\n    if (_3035 > 0.0)\n    {\n        _3037 = _3035;\n    }\n    else\n    {\n        _3037 = 1.5 * _2903;\n    }\n    float2 param_9 = _2997;\n    float4 param_10 = _2886;\n    float param_11 = _2979 - (_3037 * (1.0 + (0.5 * _2950)));\n    float param_12 = _2903;\n    float param_13 = 1.0;\n    float param_14 = _2891.z * 0.25;\n    float param_15 = (_2903 * fast::min(_2950, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _2982, _2891.z);\n    int param_17 = int(_2818.z + 0.5);\n    float param_18 = _2818.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3597 = _670.fa_ct_b.w > 0.5;\n    bool _3603;\n    if (_3597)\n    {\n        _3603 = _670.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3603 = _3597;\n    }\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = _2332.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    if (_3609)\n    {\n        int param = (int(_2332.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _3621 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _3622 = _3621.z;\n        if (_3622 > 0.5)\n        {\n            traced = true;\n            float _3635 = dot(_670.fa_ct_fwd.xyz, world) + _670.fa_ct_fwd.w;\n            float _3641 = ((0.00200000009499490261077880859375 * _3635) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _3647 = float4(world, 1.0);\n            float _3652 = dot(_670.fa_ct_vpw, _3647);\n            if (_3652 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _3669 = float2(dot(_670.fa_ct_vpx, _3647), dot(_670.fa_ct_vpy, _3647)) / float2(_3652);\n                float _3674 = (_3669.x * 0.5) + 0.5;\n                float _3678;\n                if (_670.fa_ct_a.y > 0.5)\n                {\n                    _3678 = (_3669.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3678 = 0.5 - (_3669.y * 0.5);\n                }\n                bool _3694 = _3674 >= 0.0;\n                bool _3700;\n                if (_3694)\n                {\n                    _3700 = _3674 < 1.0;\n                }\n                else\n                {\n                    _3700 = _3694;\n                }\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3678 >= 0.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3678 < 1.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                if (_3712)\n                {\n                    int2 _3719 = int2(_670.fa_ct_a.zw);\n                    int2 _3730 = clamp(int2(float2(_3674, _3678) * _670.fa_ct_a.zw), int2(0), _3719 - int2(1));\n                    float _3734;\n                    if (_3622 < 1.5)\n                    {\n                        _3734 = 1.0;\n                    }\n                    else\n                    {\n                        _3734 = (_3622 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _3749 = fa_screen_tex.read(uint2(_3730), 0);\n                    bool _3752 = _3749.w > 0.5;\n                    bool _3762;\n                    if (_3752)\n                    {\n                        _3762 = abs(_3635 - _3749.x) <= _3641;\n                    }\n                    else\n                    {\n                        _3762 = _3752;\n                    }\n                    if (_3762)\n                    {\n                        best = mod(floor(_3749.z / _3734), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _3730 + int2(-1);\n                        int2 param_2 = _3719;\n                        float param_3 = _3635;\n                        float param_4 = _3641;\n                        float param_5 = _3734;\n                        float param_6 = best;\n                        float _3788 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _3788;\n                        int2 param_7 = _3730 + int2(0, -1);\n                        int2 param_8 = _3719;\n                        float param_9 = _3635;\n                        float param_10 = _3641;\n                        float param_11 = _3734;\n                        float param_12 = _3788;\n                        float _3803 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _3803;\n                        int2 param_13 = _3730 + int2(1, -1);\n                        int2 param_14 = _3719;\n                        float param_15 = _3635;\n                        float param_16 = _3641;\n                        float param_17 = _3734;\n                        float param_18 = _3803;\n                        float _3818 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _3818;\n                        int2 param_19 = _3730 + int2(-1, 0);\n                        int2 param_20 = _3719;\n                        float param_21 = _3635;\n                        float param_22 = _3641;\n                        float param_23 = _3734;\n                        float param_24 = _3818;\n                        float _3833 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _3833;\n                        int2 param_25 = _3730 + int2(1, 0);\n                        int2 param_26 = _3719;\n                        float param_27 = _3635;\n                        float param_28 = _3641;\n                        float param_29 = _3734;\n                        float param_30 = _3833;\n                        float _3848 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _3848;\n                        int2 param_31 = _3730 + int2(-1, 1);\n                        int2 param_32 = _3719;\n                        float param_33 = _3635;\n                        float param_34 = _3641;\n                        float param_35 = _3734;\n                        float param_36 = _3848;\n                        float _3863 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _3863;\n                        int2 param_37 = _3730 + int2(0, 1);\n                        int2 param_38 = _3719;\n                        float param_39 = _3635;\n                        float param_40 = _3641;\n                        float param_41 = _3734;\n                        float param_42 = _3863;\n                        float _3878 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _3878;\n                        int2 param_43 = _3730 + int2(1);\n                        int2 param_44 = _3719;\n                        float param_45 = _3635;\n                        float param_46 = _3641;\n                        float param_47 = _3734;\n                        float param_48 = _3878;\n                        float _3893 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _3893;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3896 = !traced;\n    bool _3903;\n    if (!_3896)\n    {\n        _3903 = _670.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _3903 = _3896;\n    }\n    if (_3903)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, _670, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_screen_tex)\n{\n    bool _6043 = _670.fa_ct_a.x < 0.5;\n    bool _6050;\n    if (!_6043)\n    {\n        _6050 = _2332.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6050 = _6043;\n    }\n    if (_6050)\n    {\n        return 1.0;\n    }\n    int param = (int(_2332.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6063 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6064 = _6063.y;\n    float len = _6064;\n    if (_6064 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6076 = length(world - _670.fa_camera_pos.xyz);\n    float _6085 = 1.0 - smoothstep(0.5 * _670.fa_ct_b.x, _670.fa_ct_b.x, _6076);\n    if (_6085 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6091 = len;\n    float _6094 = fast::min(_6091, 0.89999997615814208984375 * dist);\n    len = _6094;\n    float _6099 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6076);\n    float _6104 = _6099 + (0.5 * _6094);\n    float3 _6110 = world + (gn * _6099);\n    float _6112 = fa_shadow_noise(gl_FragCoord);\n    float occ = 0.0;\n    float _6173;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6127 = (float(k) + _6112) * 0.083333335816860198974609375;\n        float3 _6135 = _6110 + (l * (_6127 * len));\n        float4 _6141 = float4(_6135, 1.0);\n        float _6146 = dot(_670.fa_ct_vpw, _6141);\n        if (_6146 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6164 = float2(dot(_670.fa_ct_vpx, _6141), dot(_670.fa_ct_vpy, _6141)) / float2(_6146);\n        float _6168 = _6164.x * 0.5;\n        float _6169 = _6168 + 0.5;\n        if (_670.fa_ct_a.y > 0.5)\n        {\n            _6173 = (_6164.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6173 = 0.5 - (_6164.y * 0.5);\n        }\n        bool _6189 = _6169 < 0.0;\n        bool _6196;\n        if (!_6189)\n        {\n            _6196 = _6169 >= 1.0;\n        }\n        else\n        {\n            _6196 = _6189;\n        }\n        bool _6203;\n        if (!_6196)\n        {\n            _6203 = _6173 < 0.0;\n        }\n        else\n        {\n            _6203 = _6196;\n        }\n        bool _6210;\n        if (!_6203)\n        {\n            _6210 = _6173 >= 1.0;\n        }\n        else\n        {\n            _6210 = _6203;\n        }\n        if (_6210)\n        {\n            break;\n        }\n        float4 _6234 = fa_screen_tex.read(uint2(clamp(int2(float2(_6169, _6173) * _670.fa_ct_a.zw), int2(0), int2(_670.fa_ct_a.zw) - int2(1))), 0);\n        if (_6234.w < 0.5)\n        {\n            continue;\n        }\n        float _6252 = (dot(_670.fa_ct_fwd.xyz, _6135) + _670.fa_ct_fwd.w) - _6234.x;\n        if ((_6252 > _6099) && (_6252 < _6104))\n        {\n            occ = fast::max(occ, (1.0 - (_6127 * _6127)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6169, 0.5 - _6168), fast::min(_6173, 1.0 - _6173))));\n        }\n    }\n    return 1.0 - (occ * _6085);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2332, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6914 = fa_baked_keep(param, _670, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6914 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _670, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6940 = fa_light_sample_n(param_2, param_3, param_4, _670, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area);\n    float3 _10437 = _6940.color;\n    float _10438 = _6940.attenuation;\n    float _10439 = _6940.shadow;\n    bool _6943 = _6940.type == 0;\n    if (_6943 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6940.direction;\n        float _6954 = fa_shadow_factor(param_5, param_6, fa_rt_slope, _670, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _10439 = _6954;\n        _10437 *= _6954;\n    }\n    else\n    {\n        bool _6965 = _6940.type != 0;\n        bool _6971;\n        if (_6965)\n        {\n            _6971 = _10438 > 0.0;\n        }\n        else\n        {\n            _6971 = _6965;\n        }\n        if (_6971)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _670);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6940.direction;\n            float _6990 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, _670, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2332, fa_shadow_tex, fa_screen_tex);\n            _10439 = _6990;\n            _10437 *= _6990;\n        }\n    }\n    bool _7000 = _670.fa_ct_a.x > 0.5;\n    bool _7006;\n    if (_7000)\n    {\n        _7006 = _10438 > 0.0;\n    }\n    else\n    {\n        _7006 = _7000;\n    }\n    if (_7006)\n    {\n        float _7013;\n        if (_6943)\n        {\n            _7013 = 1000000000.0;\n        }\n        else\n        {\n            _7013 = _6940._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6940.direction;\n        float param_18 = _7013;\n        float _7031 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _670, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2332, fa_screen_tex);\n        _10439 *= _7031;\n        _10437 *= _7031;\n    }\n    float _7044 = _10438;\n    float _7045 = _7044 * _6914;\n    _10438 = _7045;\n    float3 _7049 = _10437;\n    float3 _7050 = _7049 * _6914;\n    _10437 = _7050;\n    return LightSample{ _6940.direction, _7050, _7045, _10439, _6940._distance, _6940.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7084 = v - (n * dot(v, n));\n    float3 t = _7084;\n    float _7088 = dot(_7084, _7084);\n    float l2 = _7088;\n    if (_7088 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7098;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7098 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7098 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7098;\n        l2 = dot(_7098, _7098);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _7485;\n    if ((j == 0) || (j == 7))\n    {\n        _7485 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7495;\n        if ((j == 3) || (j == 4))\n        {\n            _7495 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7495 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7485 = _7495;\n    }\n    float _7516;\n    if ((j == 1) || (j == 2))\n    {\n        _7516 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7525;\n        if ((j == 5) || (j == 6))\n        {\n            _7525 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7525 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7516 = _7525;\n    }\n    return (pc + (ex * _7485)) + (ey * _7516);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7133 = dot(a, a);\n    float _7137 = dot(b, b);\n    if ((_7133 < 1.0000000195414813782625560981111e-24) || (_7137 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7151 = a * rsqrt(_7133);\n    float3 _7156 = b * rsqrt(_7137);\n    float _7160 = dot(_7151, _7156);\n    float _7163 = abs(_7160);\n    float g = (((((((((((0.0416471660137176513671875 * _7163) - 0.1924748718738555908203125) * _7163) + 0.4179156124591827392578125) * _7163) - 0.616057217121124267578125) * _7163) + 0.777722418308258056640625) * _7163) - 0.999542415142059326171875) * _7163) + 1.570791721343994140625;\n    if (_7160 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7160 * _7160), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7151, _7156) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7220 = a.z > 0.0;\n    bool _7224 = b.z > 0.0;\n    if (_7220 && _7224)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7220 != _7224)\n        {\n            float3 _7259 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7259.z = 0.0;\n            if (_7220)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7259;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7259;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7259;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7259;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7308 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7334 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7360 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7386 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7308;\n    float3 param_1 = _7334;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7334;\n    float3 param_7 = _7360;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7360;\n    float3 param_13 = _7386;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7386;\n    float3 param_19 = _7308;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _7554 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _7572;\n    for (int k = 0; k < (2 * _7554); k++)\n    {\n        bool _7569 = k >= _7554;\n        if (_7569)\n        {\n            _7572 = k - _7554;\n        }\n        else\n        {\n            _7572 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_7554 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7618 = 2 * _7572;\n            int param_4 = _7618 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7618 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7618 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_7569));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _7666 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7569)\n        {\n            float2 _10707 = sum;\n            _10707.y = _10707.y + _7666;\n            sum = _10707;\n        }\n        else\n        {\n            float2 _10710 = sum;\n            _10710.x = _10710.x + _7666;\n            sum = _10710;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _7690 = fa_light_base(param, _670);\n    int param_1 = _7690;\n    int param_2 = _7690 + 1;\n    int param_3 = _7690 + 2;\n    int param_4 = _7690 + 4;\n    float4 _7712 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _7690 + 5;\n    float4 _7717 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _7690 + 6;\n    float4 _7722 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _7723 = _7722.w;\n    float3 _7728 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _7730 = _7723 < 1.5;\n    bool _7737;\n    if (_7730)\n    {\n        _7737 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _7728) >= 0.0;\n    }\n    else\n    {\n        _7737 = _7730;\n    }\n    if (_7737)\n    {\n        return float3(0.0);\n    }\n    bool _7746 = (_7723 > 0.5) && _7730;\n    float _7750 = _7746 ? 1.0539000034332275390625 : 1.0;\n    float3 _7753 = _7712.xyz;\n    float _7755 = _7712.w;\n    float3 _7761 = _7717.xyz;\n    float _7763 = _7717.w;\n    float3 up = _7761 * (_7763 * _7750);\n    float _7769;\n    if (_7746)\n    {\n        _7769 = (3.1415927410125732421875 * _7755) * _7755;\n    }\n    else\n    {\n        _7769 = (4.0 * _7755) * _7763;\n    }\n    if (_7723 > 1.5)\n    {\n        float3 _7795 = cross(_7753, -_7728);\n        float3 perp = _7795;\n        float _7799 = dot(_7795, _7795);\n        float3 _7802;\n        if (_7799 > 1.0000000133514319600180897396058e-10)\n        {\n            _7802 = perp * rsqrt(_7799);\n        }\n        else\n        {\n            _7802 = _7761;\n        }\n        perp = _7802;\n        up = _7802 * _7763;\n    }\n    float _7823 = fast::max(_7769, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _7833 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _7833;\n    float3 param_10 = n;\n    float3 param_11 = _7728;\n    float3 param_12 = _7833;\n    float3 param_13 = n;\n    float3 param_14 = _7753 * (_7755 * _7750);\n    float3 param_15 = _7833;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _7864 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _7864;\n    float2 param_21 = _7864 + float2(64.0, 0.0);\n    float4 _7874 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _7723;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _7886 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7886.x) + (((f0 * _7874.x) + ((float3(f90) - f0) * _7874.y)) * _7886.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_7728, _7728)) + _7823) / _7823) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _670) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _5654 = 1.0 / alpha;\n    return ((2.0 + _5654) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5654)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _5689 = fast::max(dot(L.nc, l), 0.0);\n    float _5695 = fast::max(dot(L.nc, h), 0.0);\n    float _5704 = ((_5695 * _5695) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5704) * _5704)) * (0.5 / fast::max(mix((2.0 * _5689) * L.coat_ndv, _5689 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5689)) * _5689;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _670, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7923;\n    if (bool(L.sheen_on))\n    {\n        _7923 = L.sheen_scale;\n    }\n    else\n    {\n        _7923 = 1.0;\n    }\n    float3 result = base * (L.keep * _7923);\n    float3 _7936 = fast::normalize(l + v);\n    int param = li;\n    float3 _7947 = fa_light_rgb(param, _670, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _7956 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _7936), 0.0);\n        float param_3 = _7956;\n        float param_4 = ndv;\n        result += ((L.sheen * _7947) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7956)) * _7956) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _7936;\n        float param_8 = fast::max(dot(v, _7936), 0.0);\n        result += (_7947 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _5557 = tdh / at;\n    float _5561 = bdh / ab;\n    float _5573 = ((_5557 * _5557) + (_5561 * _5561)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5573) * _5573);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _5757 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5761 = fast::max(_5757 * 0.25, 1.0);\n    float _5783 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _5787 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5783) * powr(sqrt(fast::max(1.0 - (_5783 * _5783), 0.0)), _5757)) * (_5757 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5787) * powr(sqrt(fast::max(1.0 - (_5787 * _5787), 0.0)), _5761)) * (_5761 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _5834 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _5847 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5913 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5913) * _5913);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _5847;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5834));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _4819 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4822 = _4819.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_4822 * _4822, exp2((-9.27999973297119140625) * ndv)) * _4822) + _4819.y)) + _4819.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4262 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4269 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4276 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4282 = dot(bx.xyz, d);\n    float _4286 = dot(by.xyz, d);\n    float _4290 = dot(bz.xyz, d);\n    float _4296;\n    if (_4282 > 9.9999999747524270787835121154785e-07)\n    {\n        _4296 = (1.0 - _4262) / _4282;\n    }\n    else\n    {\n        float _4310;\n        if (_4282 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4310 = ((-1.0) - _4262) / _4282;\n        }\n        else\n        {\n            _4310 = 1000000015047466219876688855040.0;\n        }\n        _4296 = _4310;\n    }\n    float tx = _4296;\n    float _4327;\n    if (_4286 > 9.9999999747524270787835121154785e-07)\n    {\n        _4327 = (1.0 - _4269) / _4286;\n    }\n    else\n    {\n        float _4340;\n        if (_4286 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4340 = ((-1.0) - _4269) / _4286;\n        }\n        else\n        {\n            _4340 = 1000000015047466219876688855040.0;\n        }\n        _4327 = _4340;\n    }\n    float ty = _4327;\n    float _4356;\n    if (_4290 > 9.9999999747524270787835121154785e-07)\n    {\n        _4356 = (1.0 - _4276) / _4290;\n    }\n    else\n    {\n        float _4369;\n        if (_4290 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4369 = ((-1.0) - _4276) / _4290;\n        }\n        else\n        {\n            _4369 = 1000000015047466219876688855040.0;\n        }\n        _4356 = _4369;\n    }\n    float _4381 = tx;\n    float _4384 = (_4381 > 0.0) ? _4381 : 1000000015047466219876688855040.0;\n    tx = _4384;\n    float _4385 = ty;\n    float _4388 = (_4385 > 0.0) ? _4385 : 1000000015047466219876688855040.0;\n    ty = _4388;\n    float _4398 = fast::min(_4384, fast::min(_4388, (_4356 > 0.0) ? _4356 : 1000000015047466219876688855040.0));\n    if (_4398 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4414 = (fa_world_pos + (d * _4398)) - posw.xyz;\n    float3 _4419;\n    if (dot(_4414, _4414) > 1.0000000133514319600180897396058e-10)\n    {\n        _4419 = fast::normalize(_4414);\n    }\n    else\n    {\n        _4419 = d;\n    }\n    return _4419;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4094;\n    if (lv == 0)\n    {\n        _4094 = 0.0;\n    }\n    else\n    {\n        _4094 = res + 2.0;\n    }\n    float _4104;\n    if (lv == 0)\n    {\n        _4104 = 0.0;\n    }\n    else\n    {\n        _4104 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4094, _4104)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4150;\n    if (res > 64.5)\n    {\n        _4150 = 5.0;\n    }\n    else\n    {\n        _4150 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4165 = fast::clamp(rough, 0.0, 1.0) * (_4150 - 1.0);\n    int _4172 = int(fast::min(floor(_4165), _4150 - 2.0));\n    float _4177 = _4165 - float(_4172);\n    float3 param = d;\n    float2 _4181 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4172;\n    float2 param_4 = _4181;\n    float3 _4191 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4177 < 0.00200000009499490261077880859375)\n    {\n        return _4191;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4172 + 1;\n    float2 param_8 = _4181;\n    return mix(_4191, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4177));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _670, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4437 = (1.0 - _670.fa_rpa_tile.w) - _670.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4441 = _4437 > 0.0005000000237487256526947021484375;\n    bool _4448;\n    if (_4441)\n    {\n        _4448 = _670.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4448 = _4441;\n    }\n    if (_4448)\n    {\n        float _4454 = rough * rough;\n        float _4485 = 0.60000002384185791015625 * _4454;\n        outc = mix(mix(_670.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_670.fa_env_horizon.xyz, _670.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4454)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _4485, 0.0500000007450580596923828125 + _4485, d.y))), ((_670.fa_env_sky.xyz + _670.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4454 * 0.60000002384185791015625)) * _4437;\n    }\n    float4 _4549;\n    float4 _4570;\n    float4 _4584;\n    float4 _4598;\n    float4 _4612;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _670.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4437;\n        bool _4539;\n        if (_4441)\n        {\n            _4539 = _670.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _4539 = _4441;\n        }\n        bool run = _4539;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4549 = _670.fa_rpa_tile;\n            }\n            else\n            {\n                _4549 = _670.fa_rpb_tile;\n            }\n            origin = _4549.xy;\n            res = _4549.z;\n            wgt = _4549.w;\n            run = _4549.w > 0.0;\n            if (t == 1)\n            {\n                _4570 = _670.fa_rpa_pos;\n            }\n            else\n            {\n                _4570 = _670.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _4584 = _670.fa_rpa_bx;\n            }\n            else\n            {\n                _4584 = _670.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _4598 = _670.fa_rpa_by;\n            }\n            else\n            {\n                _4598 = _670.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _4612 = _670.fa_rpa_bz;\n            }\n            else\n            {\n                _4612 = _670.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _4570;\n                float4 param_2 = _4584;\n                float4 param_3 = _4598;\n                float4 param_4 = _4612;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _670, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5377 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5377, _5377) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5377), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5405;\n            if (L.aniso >= 0.0)\n            {\n                _5405 = L.b;\n            }\n            else\n            {\n                _5405 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5405, v), _5405), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5436 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5436.x) + (float3(L.f90) * _5436.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _5506 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _5506.x) + _5506.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _670, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _670)\n{\n    return fast::max(floor(_670.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _670)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _670).y;\n    }\n    return float2(_670.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _670, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6356 = fa_xm_size(param, _670);\n    int param_1 = k;\n    float2 _6360 = fa_xm_origin(param_1, _670);\n    float2 _6366 = (uv * _6356) - float2(0.5);\n    float2 _6369 = fract(_6366);\n    float2 _6372 = floor(_6366);\n    float2 param_2 = _6356;\n    float2 param_3 = _6360;\n    float2 param_4 = _6372;\n    float2 param_5 = _6356;\n    float2 param_6 = _6360;\n    float2 param_7 = _6372 + float2(1.0, 0.0);\n    float2 param_8 = _6356;\n    float2 param_9 = _6360;\n    float2 param_10 = _6372 + float2(0.0, 1.0);\n    float2 param_11 = _6356;\n    float2 param_12 = _6360;\n    float2 param_13 = _6372 + float2(1.0);\n    float3 _6414 = float3(_6369.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6414), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6414), float3(_6369.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _670, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6433 = fast::max(_670.fa_tr_b.w - 1.0, 0.0);\n    float _6437 = fast::clamp(lod, 0.0, _6433);\n    int _6441 = int(floor(_6437));\n    int param = _6441;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _670, fa_shadow_smp, fa_screen_tex);\n    float _6451 = float(_6441);\n    float _6452 = _6437 - _6451;\n    bool _6454 = _6452 > 0.001000000047497451305389404296875;\n    bool _6461;\n    if (_6454)\n    {\n        _6461 = _6451 < _6433;\n    }\n    else\n    {\n        _6461 = _6454;\n    }\n    if (_6461)\n    {\n        int param_2 = _6441 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _670, fa_shadow_smp, fa_screen_tex), float3(_6452));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _670, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6487 = fa_env_brdf(param, param_1);\n    float3 _6511 = ((float3(1.0) - fast::clamp((f0 * _6487.x) + (float3(f90) * _6487.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _6511;\n    float _6517 = fast::max(s.thickness, 0.0);\n    bool _6522 = _6517 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6522)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _6517);\n    }\n    bool _6547 = _670.fa_tr_a.w > 1.5;\n    bool _6553;\n    if (_6547)\n    {\n        _6553 = _670.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _6553 = _6547;\n    }\n    bool _6560;\n    if (!_6553)\n    {\n        _6560 = _670.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _6560 = _6553;\n    }\n    if (_6560)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _6575 = float4(fa_world_pos, 1.0);\n    float _6580 = dot(_670.fa_ct_vpw, _6575);\n    float2 uv0 = float2(0.5);\n    if (_6580 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _6598 = float2(dot(_670.fa_ct_vpx, _6575), dot(_670.fa_ct_vpy, _6575)) / float2(_6580);\n        float _6606;\n        if (_670.fa_ct_a.y > 0.5)\n        {\n            _6606 = (_6598.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6606 = 0.5 - (_6598.y * 0.5);\n        }\n        uv0 = float2((_6598.x * 0.5) + 0.5, _6606);\n    }\n    if (_670.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _6627 = fa_xm_size(param_2, _670);\n        float2 _6635 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _6627);\n        if (fa_screen_tex.read(uint2(int2(_6635)), 0).w > 0.5)\n        {\n            int _6655 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6678 = abs(dx) > _6655;\n                    bool _6686;\n                    if (!_6678)\n                    {\n                        _6686 = abs(dy) > _6655;\n                    }\n                    else\n                    {\n                        _6686 = _6678;\n                    }\n                    if (_6686)\n                    {\n                        continue;\n                    }\n                    float4 _6707 = fa_screen_tex.read(uint2(int2(fast::clamp(_6635 + float2(float(dx), float(dy)), float2(0.0), _6627 - float2(1.0)))), 0);\n                    if (_6707.w > 0.5)\n                    {\n                        acc += _6707.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6511 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_6522)\n    {\n        float4 _6755 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _6517), 1.0);\n        float _6760 = dot(_670.fa_ct_vpw, _6755);\n        uv = float2(0.5);\n        if (_6760 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _6777 = float2(dot(_670.fa_ct_vpx, _6755), dot(_670.fa_ct_vpy, _6755)) / float2(_6760);\n            float _6785;\n            if (_670.fa_ct_a.y > 0.5)\n            {\n                _6785 = (_6777.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6785 = 0.5 - (_6777.y * 0.5);\n            }\n            uv = float2((_6777.x * 0.5) + 0.5, _6785);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_670.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _670, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2332)\n{\n    if (_2332.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3291 = int(_2332.fa_shadow_cfg.x + 0.5);\n    float _3301 = dot(world - _2332.fa_shadow_eye.xyz, _2332.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3306 = _3291 > 0;\n    bool _3315;\n    if (_3306)\n    {\n        int param = _3291 - 1;\n        _3315 = _3301 <= fa_shadow_split_at(param, _2332);\n    }\n    else\n    {\n        _3315 = _3306;\n    }\n    if (_3315)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3321 = _3291 > 1;\n        bool _3328;\n        if (_3321)\n        {\n            _3328 = _3301 > _2332.fa_shadow_split.x;\n        }\n        else\n        {\n            _3328 = _3321;\n        }\n        if (_3328)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3334 = _3291 > 2;\n        bool _3341;\n        if (_3334)\n        {\n            _3341 = _3301 > _2332.fa_shadow_split.y;\n        }\n        else\n        {\n            _3341 = _3334;\n        }\n        if (_3341)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3347 = _3291 > 3;\n        bool _3354;\n        if (_3347)\n        {\n            _3354 = _3301 > _2332.fa_shadow_split.z;\n        }\n        else\n        {\n            _3354 = _3347;\n        }\n        if (_3354)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8093 = int2(frag) & int2(3);\n    int _8096 = _8093.x;\n    int _8099 = _8093.y;\n    int _8100 = _8099 & 1;\n    int _8113 = _8099 >> 1;\n    return (float((4 * ((2 * ((_8096 & 1) ^ _8100)) + _8100)) + ((2 * ((_8096 >> 1) ^ _8113)) + _8113)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _670, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8136 = _670.fa_retro.z > 0.5;\n    if (_8136)\n    {\n        float3 param = c;\n        float3 _8141 = fa_linear_to_srgb(param);\n        c = _8141;\n    }\n    float _8146 = exp2(_670.fa_retro.x) - 1.0;\n    float _8151;\n    if (_670.fa_retro.y > 0.5)\n    {\n        float2 param_1 = gl_FragCoord.xy;\n        _8151 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8151 = 0.5;\n    }\n    c = floor((c * _8146) + float3(_8151)) / float3(_8146);\n    if (_8136)\n    {\n        float3 param_2 = c;\n        float3 _8177 = fa_srgb_to_linear(param_2);\n        c = _8177;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _670 [[buffer(1)]], constant fa_shadows& _2332 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> height [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler height_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    fa_inst_load();\n    float3 _10011 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _10011 = -_10011;\n    }\n    float2 param = in.fa_uv;\n    float2 _9290 = fa_retro_uv(param, _670, gl_FragCoord);\n    float3 _9300 = fast::normalize(_670.fa_camera_pos.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _670, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _10011, in.fa_world_tangent, _9290, in.fa_vertex_color, _9300, short(gl_FrontFacing) };\n    Surface _9308 = fa_standard_surface(param_2, _670, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _10042 = _9308.albedo;\n    float _10043 = _9308.alpha;\n    float3 _10044 = _9308.normal;\n    float _10045 = _9308.metallic;\n    float _10046 = _9308.roughness;\n    float _10047 = _9308.occlusion;\n    float3 _10048 = _9308.emission;\n    float _10049 = _9308.clearcoat;\n    float _10050 = _9308.clearcoat_roughness;\n    float3 _10051 = _9308.sheen_color;\n    float _10052 = _9308.sheen_roughness;\n    float _10053 = _9308.anisotropy;\n    float _10054 = _9308.anisotropy_rotation;\n    float _10055 = _9308.specular;\n    float _10056 = _9308.ior;\n    float3 _10057 = _9308.specular_color;\n    float _10058 = _9308.transmission;\n    float _10059 = _9308.thickness;\n    float3 _10060 = _9308.attenuation_color;\n    float _10061 = _9308.attenuation_distance;\n    float _10062 = _9308.hair;\n    float _10063 = _9308.hair_shift;\n    float _10064 = _9308.hair_secondary_shift;\n    float3 _10065 = _9308.hair_secondary_color;\n    float _10066 = _9308.hair_wrap;\n    float2 _10067 = _9308.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _10011, in.fa_world_tangent, _9290, in.fa_vertex_color, _9300, short(gl_FrontFacing) };\n    Surface param_4 = _9308;\n    surface(param_3, param_4, height, height_smp);\n    _10042 = param_4.albedo;\n    _10043 = param_4.alpha;\n    _10044 = param_4.normal;\n    _10045 = param_4.metallic;\n    _10046 = param_4.roughness;\n    _10047 = param_4.occlusion;\n    _10048 = param_4.emission;\n    _10049 = param_4.clearcoat;\n    _10050 = param_4.clearcoat_roughness;\n    _10051 = param_4.sheen_color;\n    _10052 = param_4.sheen_roughness;\n    _10053 = param_4.anisotropy;\n    _10054 = param_4.anisotropy_rotation;\n    _10055 = param_4.specular;\n    _10056 = param_4.ior;\n    _10057 = param_4.specular_color;\n    _10058 = param_4.transmission;\n    _10059 = param_4.thickness;\n    _10060 = param_4.attenuation_color;\n    _10061 = param_4.attenuation_distance;\n    _10062 = param_4.hair;\n    _10063 = param_4.hair_shift;\n    _10064 = param_4.hair_secondary_shift;\n    _10065 = param_4.hair_secondary_color;\n    _10066 = param_4.hair_wrap;\n    _10067 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _10011;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _670, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _10042 = param_7;\n    _10044 = param_8;\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_670.fa_emissive.w > 0.5)\n    {\n        result = _10042;\n    }\n    else\n    {\n        float3 _9348 = fast::normalize(_10044);\n        float _9355 = fast::clamp(_10045, 0.0, 1.0);\n        float _9359 = fast::clamp(_10046, 0.0500000007450580596923828125, 1.0);\n        float _9363 = _9359 * _9359;\n        float _9367 = _9363 * _9363;\n        float _9372 = fast::max(dot(_9348, _9300), 9.9999997473787516355514526367188e-05);\n        float _9378 = 1.0 - _9355;\n        float _9379 = fast::clamp(_10058, 0.0, 1.0) * _9378;\n        float3 _9388 = (_10042 * _9378) * (1.0 - _9379);\n        float3 _9395 = mix(float3(0.039999999105930328369140625), _10042, float3(_9355));\n        float3 f0 = _9395;\n        SurfaceInput param_9 = SurfaceInput{ in.fa_world_pos, _10011, in.fa_world_tangent, _9290, in.fa_vertex_color, _9300, short(gl_FrontFacing) };\n        Surface param_10 = Surface{ _10042, _10043, _10044, _10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067 };\n        float3 param_11 = _9348;\n        float3 param_12 = _9300;\n        float param_13 = _9355;\n        float param_14 = _9359;\n        float3 param_15 = _9395;\n        FaLayers _9411 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        float3 param_16 = _9348;\n        float3 lit = (fa_indirect_diffuse(param_16, _670, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _9388) * _10047;\n        if (_9411.on)\n        {\n            lit *= _9411.base_scale;\n        }\n        int _9433 = fa_cl_ndir + fa_cl_local;\n        float _9498;\n        for (int ln = 0; ln < _9433; ln++)\n        {\n            int param_17 = ln;\n            int _9446 = fa_cl_light(param_17, _670, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_18 = _9446;\n            if (fa_baked_keep(param_18, _670, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9446;\n            float3 param_20 = in.fa_world_pos;\n            float3 param_21 = _10011;\n            LightSample _9462 = fa_light_shadowed(param_19, param_20, param_21, fa_rt_slope, _670, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2332, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _9470 = fast::max(dot(_9348, _9462.direction), 0.0);\n            float _9476 = _9462.attenuation * _9462.shadow;\n            float3 _9481 = fast::normalize(_9462.direction + _9300);\n            float _9486 = fast::max(dot(_9348, _9481), 0.0);\n            float _9491 = fast::max(dot(_9300, _9481), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9411.on)\n                {\n                    _9498 = _9411.f90;\n                }\n                else\n                {\n                    _9498 = 1.0;\n                }\n                int param_22 = _9446;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _9348;\n                float3 param_25 = _9300;\n                float3 param_26 = _9388;\n                float3 param_27 = f0;\n                float param_28 = _9498;\n                float param_29 = _9359;\n                float param_30 = _9372;\n                float param_31 = _9476;\n                float3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, _670, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_9411.on)\n                {\n                    FaLayers param_32 = _9411;\n                    float3 param_33 = area;\n                    int param_34 = _9446;\n                    float3 param_35 = _9348;\n                    float3 param_36 = _9300;\n                    float3 param_37 = _9462.direction;\n                    float param_38 = _9372;\n                    float param_39 = _9476;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, _670, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9411.on)\n                {\n                    FaLayers param_40 = _9411;\n                    float3 param_41 = _9388;\n                    float3 param_42 = f0;\n                    float3 param_43 = _9348;\n                    float3 param_44 = _9300;\n                    float3 param_45 = _9462.direction;\n                    float3 param_46 = _9481;\n                    float param_47 = _9470;\n                    float param_48 = _9372;\n                    float param_49 = _9486;\n                    float param_50 = _9491;\n                    float param_51 = _9363;\n                    float param_52 = _9367;\n                    int param_53 = _9446;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53, _670, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _9476));\n                }\n                else\n                {\n                    float _9600 = ((_9486 * _9486) * (_9367 - 1.0)) + 1.0;\n                    int param_54 = _9446;\n                    lit += (((_9388 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _9491, 5.0))) * (((_9367 / ((3.1415927410125732421875 * _9600) * _9600)) * (0.5 / fast::max(mix((2.0 * _9470) * _9372, _9470 + _9372, _9363), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9470))) * (fa_light_rgb(param_54, _670, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_9470 * _9476));\n                }\n            }\n        }\n        FaLayers param_55 = _9411;\n        float3 param_56 = _9348;\n        float3 param_57 = _9300;\n        float3 param_58 = f0;\n        float param_59 = _9359;\n        float param_60 = _10047;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60, _670, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_9379 > 0.0)\n        {\n            float _9679;\n            if (_9411.on)\n            {\n                _9679 = _9411.f90;\n            }\n            else\n            {\n                _9679 = 1.0;\n            }\n            float _9687;\n            if (_9411.on)\n            {\n                _9687 = _9411.base_scale;\n            }\n            else\n            {\n                _9687 = 1.0;\n            }\n            Surface param_61 = Surface{ _10042, _10043, _10044, _10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067 };\n            float3 param_62 = _9348;\n            float3 param_63 = _9300;\n            float param_64 = _9359;\n            float3 param_65 = f0;\n            float param_66 = _9679;\n            float param_67 = _9687;\n            float param_68 = _9379;\n            float param_69 = fa_tr_blend;\n            float3 _9711 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69, _670, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_69;\n            lit += _9711;\n        }\n        result = lit;\n    }\n    float3 _9718 = result;\n    float3 _9719 = _9718 + _10048;\n    result = _9719;\n    float3 param_70 = _9719;\n    float3 param_71 = in.fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71, _2332);\n    bool _9728 = _670.fa_fog.w > 0.0;\n    bool _9735;\n    if (!_9728)\n    {\n        _9735 = _670.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _9735 = _9728;\n    }\n    if (_9735)\n    {\n        float3 _9744 = in.fa_world_pos - _670.fa_camera_pos.xyz;\n        float _9750 = dot(_9744, _670.fa_fog_c.xyz);\n        bool _9754 = _670.fa_fog_c.w > 0.5;\n        float _9755;\n        if (_9754)\n        {\n            _9755 = _9750;\n        }\n        else\n        {\n            _9755 = length(_9744);\n        }\n        float _9767 = _9755 - _670.fa_fog_b.x;\n        if (_9767 > 0.0)\n        {\n            float _9776 = _670.fa_fog.w * _9767;\n            float tau = _9776 * _9776;\n            if (_670.fa_fog_b.y > 0.0)\n            {\n                float _9792;\n                if (_9754)\n                {\n                    _9792 = in.fa_world_pos.y - (_670.fa_fog_c.y * _9750);\n                }\n                else\n                {\n                    _9792 = _670.fa_camera_pos.y;\n                }\n                float _9813 = mix(_9792, in.fa_world_pos.y, fast::clamp(_670.fa_fog_b.x / _9755, 0.0, 1.0));\n                float _9817 = in.fa_world_pos.y - _9813;\n                float _9822 = _9813 - _670.fa_fog_b.z;\n                float _9827 = in.fa_world_pos.y - _670.fa_fog_b.z;\n                bool _9830 = _9822 <= 0.0;\n                bool _9831 = !_9830;\n                bool _9837;\n                if (_9831)\n                {\n                    _9837 = _670.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9837 = _9830;\n                }\n                float _9838;\n                if (_9837)\n                {\n                    _9838 = _670.fa_fog_b.y;\n                }\n                else\n                {\n                    _9838 = _670.fa_fog_b.y * exp(-fast::min(_670.fa_fog_b.w * _9822, 80.0));\n                }\n                bool _9865;\n                if (_9831)\n                {\n                    _9865 = _670.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9865 = _9830;\n                }\n                float _9866;\n                if (_9865)\n                {\n                    _9866 = _670.fa_fog_b.y * _9822;\n                }\n                else\n                {\n                    _9866 = (_670.fa_fog_b.y * (1.0 - exp(-fast::min(_670.fa_fog_b.w * _9822, 80.0)))) / _670.fa_fog_b.w;\n                }\n                bool _9891 = _9827 <= 0.0;\n                bool _9898;\n                if (!_9891)\n                {\n                    _9898 = _670.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9898 = _9891;\n                }\n                float _9899;\n                if (_9898)\n                {\n                    _9899 = _670.fa_fog_b.y * _9827;\n                }\n                else\n                {\n                    _9899 = (_670.fa_fog_b.y * (1.0 - exp(-fast::min(_670.fa_fog_b.w * _9827, 80.0)))) / _670.fa_fog_b.w;\n                }\n                float _9926;\n                if (abs(_9817) < 0.001000000047497451305389404296875)\n                {\n                    _9926 = _9838;\n                }\n                else\n                {\n                    _9926 = (_9899 - _9866) / _9817;\n                }\n                tau += (_9767 * fast::max(_9926, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_670.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_9755 - _670.fa_retro_b.x) / fast::max(_670.fa_retro_b.y - _670.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _670.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9979 = 1.0 - fa_tr_blend;\n        result /= float3(_9979);\n        _10043 *= _9979;\n    }\n    if (_670.fa_retro.x > 0.0)\n    {\n        float3 param_72 = result;\n        float3 _9996 = fa_retro_depth(param_72, _670, gl_FragCoord);\n        result = _9996;\n    }\n    out.fa_frag_color = float4(result, _10043);\n    return out;\n}\n\n",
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
            "inst_name": "_182",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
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
      }
    },
    "mesh_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _351, thread uint& gl_VertexIndex)\n{\n    int _354 = int(_351.fa_skin_info.y);\n    if (_354 < 0)\n    {\n        return;\n    }\n    int param = _354;\n    float4 _363 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _369 = min(int(_363.x), 64);\n    int _373 = int(_363.y);\n    int _378 = max(int(_363.z), 1);\n    int _382 = int(_363.w);\n    int _385 = _382 & 1;\n    int _386 = 1 + _385;\n    int _390 = _386 + ((_382 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _373)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _430;\n    for (int i = 0; i < _369; i++)\n    {\n        int param_1 = (_354 + 1) + (i >> 1);\n        float4 _425 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _430 = _425.xy;\n        }\n        else\n        {\n            _430 = _425.zw;\n        }\n        int _448 = ((int(_430.x) * _373) + int(gl_VertexIndex)) * _390;\n        int param_2 = _448;\n        int param_3 = _378;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _430.y);\n        if (shading)\n        {\n            if (_385 != 0)\n            {\n                int param_4 = _448 + 1;\n                int param_5 = _378;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _430.y);\n            }\n            if ((_382 & 2) != 0)\n            {\n                int param_6 = _448 + _386;\n                int param_7 = _378;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _430.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _507 = tangent;\n    float3 _509 = _507.xyz + dt;\n    tangent.x = _509.x;\n    tangent.y = _509.y;\n    tangent.z = _509.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _351, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _351, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _87)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _87.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _205)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _205.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _87)\n{\n    bool _95 = _87.fa_retro.x > 0.0;\n    bool _102;\n    if (_95)\n    {\n        _102 = p.w > 0.0;\n    }\n    else\n    {\n        _102 = _95;\n    }\n    if (_102)\n    {\n        float2 _116 = float2(_87.fa_retro.x * _87.fa_retro.y, _87.fa_retro.x) * 0.5;\n        float4 _117 = p;\n        float _120 = p.w;\n        float _131 = p.w;\n        float2 _132 = (floor(((_117.xy / float2(_120)) * _116) + float2(0.5)) / _116) * _131;\n        p.x = _132.x;\n        p.y = _132.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _87)\n{\n    float2 _144;\n    if (_87.fa_retro.z > 0.5)\n    {\n        _144 = uv * p.w;\n    }\n    else\n    {\n        _144 = uv;\n    }\n    return _144;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _87, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _205, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _541 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _87);\n    float2 _697 = _541.uv;\n    VertexData param_6 = _541;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _205);\n    _697 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _87.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _574 = fa_retro_snap(param_7, _87);\n    float2 param_8 = _697;\n    float4 param_9 = _574;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _87);\n    gl_Position = _574;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _87 [[buffer(0)]], constant fa_skin& _351 [[buffer(3)]], constant fa_material_vs& _205 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _351, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _87, fa_vs_height, fa_vs_height_smp, _205, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "inst_name": "_205",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_351",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _154 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_154 >> 16) & 255), float((_154 >> 8) & 255), float(_154 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _332)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_332.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _361 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _361;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _361 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _361 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _74)\n{\n    float3 _228 = cross(model[1].xyz, model[2].xyz);\n    float _232 = (dot(model[0].xyz, _228) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_228 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _232, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _232), texcoord0 * _74.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _192)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _192.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _74)\n{\n    bool _82 = _74.fa_retro.x > 0.0;\n    bool _89;\n    if (_82)\n    {\n        _89 = p.w > 0.0;\n    }\n    else\n    {\n        _89 = _82;\n    }\n    if (_89)\n    {\n        float2 _103 = float2(_74.fa_retro.x * _74.fa_retro.y, _74.fa_retro.x) * 0.5;\n        float4 _104 = p;\n        float _107 = p.w;\n        float _118 = p.w;\n        float2 _119 = (floor(((_104.xy / float2(_107)) * _103) + float2(0.5)) / _103) * _118;\n        p.x = _119.x;\n        p.y = _119.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _74)\n{\n    float2 _131;\n    if (_74.fa_retro.z > 0.5)\n    {\n        _131 = uv * p.w;\n    }\n    else\n    {\n        _131 = uv;\n    }\n    return _131;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _74, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _192, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _455 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _74);\n    float2 _608 = _455.uv;\n    VertexData param_6 = _455;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _192);\n    _608 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _74.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _488 = fa_retro_snap(param_7, _74);\n    float2 param_8 = _608;\n    float4 param_9 = _488;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _74);\n    gl_Position = _488;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _74 [[buffer(0)]], constant fa_skin& _332 [[buffer(3)]], constant fa_material_vs& _192 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _569 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _332);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _569;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _74, fa_vs_height, fa_vs_height_smp, _192, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "inst_name": "_192",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_332",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
              "msl_texture_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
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
    "mesh_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _351, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _479 = int(_351.fa_skin_info.y);\n    if (_479 < 0)\n    {\n        return;\n    }\n    int param = _479;\n    float4 _488 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _494 = min(int(_488.x), 64);\n    int _498 = int(_488.y);\n    int _503 = max(int(_488.z), 1);\n    int _507 = int(_488.w);\n    int _510 = _507 & 1;\n    int _511 = 1 + _510;\n    int _515 = _511 + ((_507 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _498)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _555;\n    for (int i = 0; i < _494; i++)\n    {\n        int param_1 = (_479 + 1) + (i >> 1);\n        float4 _550 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _555 = _550.xy;\n        }\n        else\n        {\n            _555 = _550.zw;\n        }\n        int _573 = ((int(_555.x) * _498) + int(gl_VertexIndex)) * _515;\n        int param_2 = _573;\n        int param_3 = _503;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _555.y);\n        if (shading)\n        {\n            if (_510 != 0)\n            {\n                int param_4 = _573 + 1;\n                int param_5 = _503;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _555.y);\n            }\n            if ((_507 & 2) != 0)\n            {\n                int param_6 = _573 + _511;\n                int param_7 = _503;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _555.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _632 = tangent;\n    float3 _634 = _632.xyz + dt;\n    tangent.x = _634.x;\n    tangent.y = _634.y;\n    tangent.z = _634.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _351, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _351, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _351)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_351.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _380 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _380;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _380 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _380 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _211)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _211.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _101 = _93.fa_retro.x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        float2 _122 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        float2 _138 = (floor(((_123.xy / float2(_126)) * _122) + float2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _150;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _211, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _666 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float2 _834 = _666.uv;\n    VertexData param_6 = _666;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _211);\n    _834 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _93.fa_view_proj * float4(param_6.world_pos, 1.0);\n    float4 _699 = fa_retro_snap(param_7, _93);\n    float2 param_8 = _834;\n    float4 param_9 = _699;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _93);\n    gl_Position = _699;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _351 [[buffer(3)]], constant fa_material_vs& _211 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _351, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _800 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _351);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _800;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _93, fa_vs_height, fa_vs_height_smp, _211, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position);\n    out.fa_lm = float3(0.0);\n    return out;\n}\n\n",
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
            "inst_name": "_211",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_351",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _80)\n{\n    return _80.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _80)\n{\n    float3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * _80.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _204)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _204.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _80)\n{\n    bool _88 = _80.fa_retro.x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        float2 _109 = float2(_80.fa_retro.x * _80.fa_retro.y, _80.fa_retro.x) * 0.5;\n        float4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        float2 _125 = (floor(((_110.xy / float2(_113)) * _109) + float2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _80)\n{\n    float2 _137;\n    if (_80.fa_retro.z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _80, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _204, constant fa_vel_params& _371, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _375;\n    if (has_prev)\n    {\n        _375 = _371.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _375 = has_prev;\n    }\n    fa_vtime = fa_time_now(_80);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _390 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _80);\n    float2 _639 = _390.uv;\n    VertexData param_6 = _390;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _204);\n    _639 = param_6.uv;\n    float4 _405 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _80.fa_view_proj * _405;\n    float4 _426 = fa_retro_snap(param_7, _80);\n    float2 param_8 = _639;\n    float4 param_9 = _426;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _80);\n    fa_pre_depth = -(_80.fa_light_vp * _405).z;\n    fa_pre_r0 = float3(_80.fa_light_vp[0].x, _80.fa_light_vp[1].x, _80.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_80.fa_light_vp[0].y, _80.fa_light_vp[1].y, _80.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_80.fa_light_vp[0].z, _80.fa_light_vp[1].z, _80.fa_light_vp[2].z);\n    gl_Position = _426;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_375)\n    {\n        fa_vtime.x = _371.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _80);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _204);\n        fa_vel_cur = float3((_371.fa_vel_vp * _405).xyw);\n        fa_vel_prev = float3((_371.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _80 [[buffer(0)]], constant fa_vel_params& _371 [[buffer(2)]], constant fa_material_vs& _204 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], sampler fa_vs_height_smp [[sampler(6)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _80, fa_vs_height, fa_vs_height_smp, _204, _371, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _216, thread float4& gl_FragCoord)\n{\n    float2 _222;\n    if (_216.fa_retro_b.z > 0.5)\n    {\n        _222 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _200 = fa_linear_to_srgb(param);\n        c = _200;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _208 = fa_srgb_to_linear(param_1);\n            c = _208;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _61;\n    if (bool(i.front_facing))\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    float3 _86 = fast::normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    float3 _114 = fast::normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    float3 _117;\n    if (bool(i.front_facing))\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _216, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_216.fa_env_horizon.w));\n    float param = _216.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _268 = fa_tex_fix(param_2, param_3);\n    float4 _952 = base_t;\n    _952.x = _268.x;\n    _952.y = _268.y;\n    _952.z = _268.z;\n    base_t = _952;\n    float4 _284 = (_952 * _216.fa_base_color) * i.vertex_color;\n    float3 _895 = i.world_normal;\n    float2 _918 = float2(0.0);\n    if (_216.fa_maps.z > 0.5)\n    {\n        float param_4 = _216.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_216.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _322 = fa_tex_fix(param_6, param_7);\n        float3 m = (_322 * 2.0) - float3(1.0);\n        bool _330 = _216.fa_layers_f.w > 0.5;\n        bool _337;\n        if (_330)\n        {\n            _337 = _216.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _337 = _330;\n        }\n        if (_337)\n        {\n            _918 = m.xy;\n        }\n        else\n        {\n            float3 _346 = m;\n            float2 _348 = _346.xy * _216.fa_maps.x;\n            float3 _960 = _346;\n            _960.x = _348.x;\n            _960.y = _348.y;\n            m = _960;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _960;\n            _895 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_216.fa_env_horizon.w));\n    float param_10 = _216.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _379 = fa_tex_fix(param_12, param_13);\n    float4 _963 = mrt;\n    _963.x = _379.x;\n    _963.y = _379.y;\n    _963.z = _379.z;\n    mrt = _963;\n    float4 _411 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_216.fa_env_horizon.w));\n    float param_14 = _216.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _411.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _423 = fa_tex_fix(param_16, param_17);\n    float param_18 = _216.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_216.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _455 = fa_tex_fix(param_20, param_21);\n    float _900 = _216.fa_layers_a.x;\n    float _901 = _216.fa_layers_a.y;\n    float _904 = _216.fa_layers_a.z;\n    float _903 = _216.fa_layers_b.w;\n    float _906 = _216.fa_layers_c.x;\n    if (_216.fa_layers_c.z > 0.5)\n    {\n        if (mod(_216.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _900 *= _423.y;\n            _901 *= _423.z;\n            _903 *= _411.w;\n        }\n        if (_216.fa_layers_c.z > 1.5)\n        {\n            _904 *= mrt.x;\n            _906 *= mrt.w;\n        }\n    }\n    return Surface{ _284.xyz, _284.w, _895, fast::clamp(_216.fa_pbr.x * _379.z, 0.0, 1.0), fast::clamp(_216.fa_pbr.y * _379.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_216.fa_maps.y * (_423.x - 1.0)), _216.fa_emissive.xyz + (_216.fa_model_emissive.xyz * _455), _900, _901, _216.fa_layers_b.xyz, _903, _904, _216.fa_layers_a.w, _906, _216.fa_layers_c.y, _216.fa_layers_d.xyz, _216.fa_tr_a.x, _216.fa_tr_a.y, _216.fa_tr_b.xyz, _216.fa_tr_a.z, _216.fa_layers_e.x, _216.fa_layers_e.y, _216.fa_layers_e.z, _216.fa_layers_f.xyz, _216.fa_layers_e.w, _918 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> height, sampler height_smp)\n{\n    s.albedo *= mix(0.5, 1.0, height.sample(height_smp, i.uv).x);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _216 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> height [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler height_smp [[sampler(2)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    fa_inst_load();\n    float3 _766 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _766 = -_766;\n    }\n    float2 param = in.fa_uv;\n    float2 _615 = fa_retro_uv(param, _216, gl_FragCoord);\n    float3 _625 = fast::normalize(_216.fa_camera_pos.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _766, in.fa_world_tangent, _615, in.fa_vertex_color, _625, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _766, in.fa_world_tangent, _615, in.fa_vertex_color, _625, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _216, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, height, height_smp);\n    float3 _640 = fast::normalize(param_3.normal);\n    float3 _655 = fast::normalize(float3(dot(in.fa_pre_r0, _640), dot(in.fa_pre_r1, _640), dot(in.fa_pre_r2, _640)));\n    float _667 = _655.z;\n    float2 e = _655.xy / float2((abs(_655.x) + abs(_655.y)) + abs(_667));\n    if (_667 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _710 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _717;\n    if (_710)\n    {\n        _717 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _717 = _710;\n    }\n    if (_717)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_204",
            "msl_buffer_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_371",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _377, thread uint& gl_VertexIndex)\n{\n    int _380 = int(_377.fa_skin_info.y);\n    if (_380 < 0)\n    {\n        return;\n    }\n    int param = _380;\n    float4 _389 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _395 = min(int(_389.x), 64);\n    int _399 = int(_389.y);\n    int _404 = max(int(_389.z), 1);\n    int _408 = int(_389.w);\n    int _411 = _408 & 1;\n    int _412 = 1 + _411;\n    int _416 = _412 + ((_408 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _399)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _456;\n    for (int i = 0; i < _395; i++)\n    {\n        int param_1 = (_380 + 1) + (i >> 1);\n        float4 _451 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _456 = _451.xy;\n        }\n        else\n        {\n            _456 = _451.zw;\n        }\n        int _474 = ((int(_456.x) * _399) + int(gl_VertexIndex)) * _416;\n        int param_2 = _474;\n        int param_3 = _404;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _456.y);\n        if (shading)\n        {\n            if (_411 != 0)\n            {\n                int param_4 = _474 + 1;\n                int param_5 = _404;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _456.y);\n            }\n            if ((_408 & 2) != 0)\n            {\n                int param_6 = _474 + _412;\n                int param_7 = _404;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _456.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _533 = tangent;\n    float3 _535 = _533.xyz + dt;\n    tangent.x = _535.x;\n    tangent.y = _535.y;\n    tangent.z = _535.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _377, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _377, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _110)\n{\n    return _110.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _110)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _110.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _232)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _232.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _110)\n{\n    bool _117 = _110.fa_retro.x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        float2 _138 = float2(_110.fa_retro.x * _110.fa_retro.y, _110.fa_retro.x) * 0.5;\n        float4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        float2 _154 = (floor(((_139.xy / float2(_142)) * _138) + float2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _110)\n{\n    float2 _166;\n    if (_110.fa_retro.z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _562 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _567 = min(int(_562.x), 64);\n    int _571 = int(_562.y);\n    int _576 = max(int(_562.z), 1);\n    int _580 = int(_562.w);\n    int _588 = (1 + (_580 & 1)) + ((_580 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _571)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _619;\n    for (int i = 0; i < _567; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _614 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _619 = _614.xy;\n        }\n        else\n        {\n            _619 = _614.zw;\n        }\n        int param_2 = ((int(_619.x) * _571) + int(gl_VertexIndex)) * _588;\n        int param_3 = _576;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _619.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _377, thread uint& gl_VertexIndex)\n{\n    int _655 = int(_377.fa_skin_info.z);\n    if (_655 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _655;\n    int param_1 = int(_377.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _377, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, fa_morph_tex, _377, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _110, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _232, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _377, thread uint& gl_VertexIndex, constant fa_vel_params& _761, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _765;\n    if (has_prev)\n    {\n        _765 = _761.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _765 = has_prev;\n    }\n    fa_vtime = fa_time_now(_110);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _780 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _110);\n    float2 _1045 = _780.uv;\n    VertexData param_6 = _780;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _232);\n    _1045 = param_6.uv;\n    float4 _795 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _110.fa_view_proj * _795;\n    float4 _816 = fa_retro_snap(param_7, _110);\n    float2 param_8 = _1045;\n    float4 param_9 = _816;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _110);\n    fa_pre_depth = -(_110.fa_light_vp * _795).z;\n    fa_pre_r0 = float3(_110.fa_light_vp[0].x, _110.fa_light_vp[1].x, _110.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_110.fa_light_vp[0].y, _110.fa_light_vp[1].y, _110.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_110.fa_light_vp[0].z, _110.fa_light_vp[1].z, _110.fa_light_vp[2].z);\n    gl_Position = _816;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_765)\n    {\n        fa_vtime.x = _761.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, fa_morph_tex, _377, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _110);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _232);\n        fa_vel_cur = float3((_761.fa_vel_vp * _795).xyw);\n        fa_vel_prev = float3((_761.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _110 [[buffer(0)]], constant fa_vel_params& _761 [[buffer(2)]], constant fa_skin& _377 [[buffer(3)]], constant fa_material_vs& _232 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _377, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _110, fa_vs_height, fa_vs_height_smp, _232, fa_pal_tex, fa_pal_smp, fa_morph_tex, _377, gl_VertexIndex, _761, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_232",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_377",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_761",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _361)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_361.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _389 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _389;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _389 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _389 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _100)\n{\n    return _100.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _100)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _100.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _222)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _222.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _100)\n{\n    bool _107 = _100.fa_retro.x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        float2 _128 = float2(_100.fa_retro.x * _100.fa_retro.y, _100.fa_retro.x) * 0.5;\n        float4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        float2 _144 = (floor(((_129.xy / float2(_132)) * _128) + float2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _100)\n{\n    float2 _156;\n    if (_100.fa_retro.z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _361, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_361.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _509 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _509;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _509 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _509 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _361, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _838 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _361, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _838;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _100, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _222, sampler fa_pal_smp, constant fa_skin& _361, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _647, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _651;\n    if (has_prev)\n    {\n        _651 = _647.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _651 = has_prev;\n    }\n    fa_vtime = fa_time_now(_100);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _666 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _100);\n    float2 _940 = _666.uv;\n    VertexData param_6 = _666;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _222);\n    _940 = param_6.uv;\n    float4 _681 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _100.fa_view_proj * _681;\n    float4 _702 = fa_retro_snap(param_7, _100);\n    float2 param_8 = _940;\n    float4 param_9 = _702;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _100);\n    fa_pre_depth = -(_100.fa_light_vp * _681).z;\n    fa_pre_r0 = float3(_100.fa_light_vp[0].x, _100.fa_light_vp[1].x, _100.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_100.fa_light_vp[0].y, _100.fa_light_vp[1].y, _100.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_100.fa_light_vp[0].z, _100.fa_light_vp[1].z, _100.fa_light_vp[2].z);\n    gl_Position = _702;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_651)\n    {\n        fa_vtime.x = _647.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _361, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _100);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _222);\n        fa_vel_cur = float3((_647.fa_vel_vp * _681).xyw);\n        fa_vel_prev = float3((_647.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _100 [[buffer(0)]], constant fa_vel_params& _647 [[buffer(2)]], constant fa_skin& _361 [[buffer(3)]], constant fa_material_vs& _222 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _898 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _361);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _898;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _100, fa_vs_height, fa_vs_height_smp, _222, fa_pal_smp, _361, fa_prev_pal_tex, _647, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_222",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_361",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_647",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
              "msl_texture_n": 1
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
              "msl_texture_n": 2
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_joints [[attribute(9)]];\n    float4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _203 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_203 >> 16) & 255), float((_203 >> 8) & 255), float(_203 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _385, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _632 = int(_385.fa_skin_info.y);\n    if (_632 < 0)\n    {\n        return;\n    }\n    int param = _632;\n    float4 _641 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _647 = min(int(_641.x), 64);\n    int _651 = int(_641.y);\n    int _656 = max(int(_641.z), 1);\n    int _660 = int(_641.w);\n    int _663 = _660 & 1;\n    int _664 = 1 + _663;\n    int _668 = _664 + ((_660 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _651)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _708;\n    for (int i = 0; i < _647; i++)\n    {\n        int param_1 = (_632 + 1) + (i >> 1);\n        float4 _703 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _708 = _703.xy;\n        }\n        else\n        {\n            _708 = _703.zw;\n        }\n        int _726 = ((int(_708.x) * _651) + int(gl_VertexIndex)) * _668;\n        int param_2 = _726;\n        int param_3 = _656;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _708.y);\n        if (shading)\n        {\n            if (_663 != 0)\n            {\n                int param_4 = _726 + 1;\n                int param_5 = _656;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _708.y);\n            }\n            if ((_660 & 2) != 0)\n            {\n                int param_6 = _726 + _664;\n                int param_7 = _656;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _708.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _785 = tangent;\n    float3 _787 = _785.xyz + dt;\n    tangent.x = _787.x;\n    tangent.y = _787.y;\n    tangent.z = _787.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _385, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _385, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _385)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_385.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _413 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _413;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _413 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _413 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _124)\n{\n    return _124.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _124)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * _124.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _246)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _246.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _124)\n{\n    bool _131 = _124.fa_retro.x > 0.0;\n    bool _138;\n    if (_131)\n    {\n        _138 = p.w > 0.0;\n    }\n    else\n    {\n        _138 = _131;\n    }\n    if (_138)\n    {\n        float2 _152 = float2(_124.fa_retro.x * _124.fa_retro.y, _124.fa_retro.x) * 0.5;\n        float4 _153 = p;\n        float _156 = p.w;\n        float _167 = p.w;\n        float2 _168 = (floor(((_153.xy / float2(_156)) * _152) + float2(0.5)) / _152) * _167;\n        p.x = _168.x;\n        p.y = _168.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _124)\n{\n    float2 _180;\n    if (_124.fa_retro.z > 0.5)\n    {\n        _180 = uv * p.w;\n    }\n    else\n    {\n        _180 = uv;\n    }\n    return _180;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _385, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_385.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _533 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _533;\n        r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_1 = _533 + 1;\n        r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n        int param_2 = _533 + 2;\n        r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _814 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _819 = min(int(_814.x), 64);\n    int _823 = int(_814.y);\n    int _828 = max(int(_814.z), 1);\n    int _832 = int(_814.w);\n    int _840 = (1 + (_832 & 1)) + ((_832 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _823)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _871;\n    for (int i = 0; i < _819; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _866 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _871 = _866.xy;\n        }\n        else\n        {\n            _871 = _866.zw;\n        }\n        int param_2 = ((int(_871.x) * _823) + int(gl_VertexIndex)) * _840;\n        int param_3 = _828;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _871.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _385, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _907 = int(_385.fa_skin_info.z);\n    if (_907 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _907;\n    int param_1 = int(_385.fa_skin_info.y);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _385, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    float4 param_3 = fa_joints;\n    float4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1198 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _385, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1198) * fa_morph_prev_shift(fa_pal_tex, fa_pal_smp, _385, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _124, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _246, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _385, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1008, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread float4& fa_joints, thread float4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1012;\n    if (has_prev)\n    {\n        _1012 = _1008.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1012 = has_prev;\n    }\n    fa_vtime = fa_time_now(_124);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1027 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _124);\n    float2 _1318 = _1027.uv;\n    VertexData param_6 = _1027;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _246);\n    _1318 = param_6.uv;\n    float4 _1042 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 param_7 = _124.fa_view_proj * _1042;\n    float4 _1063 = fa_retro_snap(param_7, _124);\n    float2 param_8 = _1318;\n    float4 param_9 = _1063;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _124);\n    fa_pre_depth = -(_124.fa_light_vp * _1042).z;\n    fa_pre_r0 = float3(_124.fa_light_vp[0].x, _124.fa_light_vp[1].x, _124.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_124.fa_light_vp[0].y, _124.fa_light_vp[1].y, _124.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_124.fa_light_vp[0].z, _124.fa_light_vp[1].z, _124.fa_light_vp[2].z);\n    gl_Position = _1063;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1012)\n    {\n        fa_vtime.x = _1008.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_tex, fa_pal_smp, _385, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _124);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _246);\n        fa_vel_cur = float3((_1008.fa_vel_vp * _1042).xyw);\n        fa_vel_prev = float3((_1008.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _124 [[buffer(0)]], constant fa_vel_params& _1008 [[buffer(2)]], constant fa_skin& _385 [[buffer(3)]], constant fa_material_vs& _246 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], texture2d<float> fa_morph_tex [[texture(3)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _385, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    float4 param_3 = in.fa_joints;\n    float4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1280 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _385);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1280;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, _124, fa_vs_height, fa_vs_height_smp, _246, fa_pal_tex, fa_pal_smp, _385, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1008, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_246",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_385",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1008",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_216",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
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
              "msl_texture_n": 1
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
              "msl_texture_n": 2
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
              "msl_texture_n": 3
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          },
          {
            "slot": 3,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _191)\n{\n    float3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * _191.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _97)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _97.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _191 [[buffer(0)]], constant fa_material_vs& _97 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], sampler fa_vs_height_smp [[sampler(6)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _191);\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _97);\n    out.gl_Position = _191.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_97",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_191",
            "msl_buffer_n": 0
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _79 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_79 >> 16) & 255), float((_79 >> 8) & 255), float(_79 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _274, thread uint& gl_VertexIndex)\n{\n    int _277 = int(_274.fa_skin_info.y);\n    if (_277 < 0)\n    {\n        return;\n    }\n    int param = _277;\n    float4 _286 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _292 = min(int(_286.x), 64);\n    int _296 = int(_286.y);\n    int _301 = max(int(_286.z), 1);\n    int _305 = int(_286.w);\n    int _308 = _305 & 1;\n    int _309 = 1 + _308;\n    int _313 = _309 + ((_305 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _296)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _353;\n    for (int i = 0; i < _292; i++)\n    {\n        int param_1 = (_277 + 1) + (i >> 1);\n        float4 _348 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _353 = _348.xy;\n        }\n        else\n        {\n            _353 = _348.zw;\n        }\n        int _371 = ((int(_353.x) * _296) + int(gl_VertexIndex)) * _313;\n        int param_2 = _371;\n        int param_3 = _301;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _353.y);\n        if (shading)\n        {\n            if (_308 != 0)\n            {\n                int param_4 = _371 + 1;\n                int param_5 = _301;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _353.y);\n            }\n            if ((_305 & 2) != 0)\n            {\n                int param_6 = _371 + _309;\n                int param_7 = _301;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _353.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _430 = tangent;\n    float3 _432 = _430.xyz + dt;\n    tangent.x = _432.x;\n    tangent.y = _432.y;\n    tangent.z = _432.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _274, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, fa_morph_tex, _274, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _214)\n{\n    float3 _158 = cross(model[1].xyz, model[2].xyz);\n    float _162 = (dot(model[0].xyz, _158) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_158 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _162, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _162), texcoord0 * _214.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _120)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _120.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _214 [[buffer(0)]], constant fa_skin& _274 [[buffer(3)]], constant fa_material_vs& _120 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, _274, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _214);\n    vertex0(param_9, fa_vs_height, fa_vs_height_smp, _120);\n    out.gl_Position = _214.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_120",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_214",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_274",
            "msl_buffer_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _255)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_255.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _284 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _284;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _284 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _284 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _66 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_66 >> 16) & 255), float((_66 >> 8) & 255), float(_66 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _201)\n{\n    float3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _149 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _149, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _149), texcoord0 * _201.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _107)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _107.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _201 [[buffer(0)]], constant fa_skin& _255 [[buffer(3)]], constant fa_material_vs& _107 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _431 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _255);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _431;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _201);\n    vertex0(param_9, fa_vs_height, fa_vs_height_smp, _107);\n    out.gl_Position = _201.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_107",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_201",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_255",
            "msl_buffer_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float4 fa_joints [[attribute(5)]];\n    float4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const float4& joints, thread const float4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _274)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_274.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _303 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _303;\n        r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_1 = _303 + 1;\n        r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * weights[i]);\n        int param_2 = _303 + 2;\n        r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * weights[i]);\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _274, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _402 = int(_274.fa_skin_info.y);\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _421)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _478;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _473 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _478 = _473.xy;\n        }\n        else\n        {\n            _478 = _473.zw;\n        }\n        int _496 = ((int(_478.x) * _421) + int(gl_VertexIndex)) * _438;\n        int param_2 = _496;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _478.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _496 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _478.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _496 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _478.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _555 = tangent;\n    float3 _557 = _555.xyz + dt;\n    tangent.x = _557.x;\n    tangent.y = _557.y;\n    tangent.z = _557.z;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _274, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_pal_tex, fa_pal_smp, _274, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _220)\n{\n    float3 _164 = cross(model[1].xyz, model[2].xyz);\n    float _168 = (dot(model[0].xyz, _164) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_164 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _168, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _168), texcoord0 * _220.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _126)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _126.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _220 [[buffer(0)]], constant fa_skin& _274 [[buffer(3)]], constant fa_material_vs& _126 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 param = in.fa_joints;\n    float4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _642 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _274);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _274, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _642;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _220);\n    vertex0(param_12, fa_vs_height, fa_vs_height_smp, _126);\n    out.gl_Position = _220.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_126",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_220",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_274",
            "msl_buffer_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 6
          },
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
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
