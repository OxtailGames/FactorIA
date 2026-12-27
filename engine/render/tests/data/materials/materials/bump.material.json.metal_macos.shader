{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "ced0b3934f660b261f23c4c8a6bd15a0e58f9f94832ed49a9e60d18c6d0d304e",
  "slang": "metal_macos",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _67.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _214)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _214.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex)\n{\n    bool _76 = _67.fa_stereo.x > 0.5;\n    bool _86;\n    if (_76)\n    {\n        _86 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67.fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67.fa_view_proj;\n    }\n    return _88;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _67)\n{\n    bool _105 = _67.fa_retro.x > 0.0;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67.fa_retro.x * _67.fa_retro.y, _67.fa_retro.x) * 0.5;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / float2(_129)) * _125) + float2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _67)\n{\n    float2 _153;\n    if (_67.fa_retro.z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _214, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _337 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _67);\n    float2 _508 = _337.uv;\n    VertexData param_6 = _337;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _214);\n    _508 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _366 = fa_view_proj_eye(_67, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _366;\n    float4 param_7 = _366;\n    float4 _369 = fa_retro_snap(param_7, _67);\n    clip = _369;\n    float2 param_8 = _508;\n    float4 param_9 = _369;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _67);\n    float inside = 1.0;\n    if (_67.fa_stereo.x > 0.5)\n    {\n        float _388 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _530 = clip;\n        inside = _530.w + (_388 * _530.x);\n        _530.x = (0.5 * _530.x) + ((0.5 * _388) * _530.w);\n        clip = _530;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _67 [[buffer(0)]], constant fa_material_vs& _214 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], sampler fa_vs_height_smp [[sampler(6)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _67, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _214, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _6510 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _844, thread float4& gl_FragCoord)\n{\n    float2 _9785;\n    if (_844.fa_retro_b.z > 0.5)\n    {\n        _9785 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9785 = uv;\n    }\n    return _9785;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1795 = _844.fa_cl_info.x < 0.0;\n    bool _1802;\n    if (!_1795)\n    {\n        _1802 = _844.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1802 = _1795;\n    }\n    bool _1810;\n    if (!_1802)\n    {\n        _1810 = _844.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1810 = _1802;\n    }\n    bool _1817;\n    if (!_1810)\n    {\n        _1817 = _844.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1817 = _1810;\n    }\n    bool _1824;\n    if (!_1817)\n    {\n        _1824 = _844.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1824 = _1817;\n    }\n    if (_1824)\n    {\n        return float4(0.0);\n    }\n    float4 _1834 = float4(world_pos, 1.0);\n    float _1840 = dot(_844.fa_cl_vpw, _1834);\n    if (!(_1840 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1862 = float2(dot(_844.fa_cl_vpx, _1834), dot(_844.fa_cl_vpy, _1834)) / float2(_1840);\n    int _1866 = int(_844.fa_cl_grid.x);\n    int _1870 = int(_844.fa_cl_grid.y);\n    int param = (int(_844.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_844.fa_cl_fwd.xyz, world_pos) + _844.fa_cl_fwd.w, _844.fa_cl_grid.w) / _844.fa_cl_grid.w) * _844.fa_cl_grid.z)), 0, int(_844.fa_cl_info.y) - 1) * _1870) + clamp(int(floor(((_1862.y * 0.5) + 0.5) * _844.fa_cl_grid.y)), 0, _1870 - 1)) * _1866)) + clamp(int(floor(((_1862.x * 0.5) + 0.5) * _844.fa_cl_grid.x)), 0, _1866 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1946 = fa_cluster_texel(param, _844, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1946.x), int(_1946.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8490 = dot(_844.fa_ct_fwd.xyz, world_pos) + _844.fa_ct_fwd.w;\n    float _8493 = fwidth(_8490);\n    bool _8496 = _844.fa_ct_b.y > 0.5;\n    bool _8503;\n    if (!_8496)\n    {\n        _8503 = _844.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8503 = _8496;\n    }\n    if (_8503)\n    {\n        fa_rt_slope = fast::min(1.5 * _8493, 0.100000001490116119384765625 * _8490);\n    }\n    fa_cl_ndir = int(_844.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8518 = fa_cluster_lookup(param, _844, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8518.x;\n    fa_cl_local = _8518.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _9769 = fa_linear_to_srgb(param);\n        c = _9769;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _9777 = fa_srgb_to_linear(param_1);\n            c = _9777;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _652;\n    if (bool(i.front_facing))\n    {\n        _652 = i.world_normal;\n    }\n    else\n    {\n        _652 = -i.world_normal;\n    }\n    float3 _676 = fast::normalize(i.world_tangent.xyz - (_652 * dot(_652, i.world_tangent.xyz)));\n    float3 _703 = fast::normalize(((_676 * m.x) + ((cross(_652, _676) * i.world_tangent.w) * m.y)) + (_652 * m.z));\n    float3 _706;\n    if (bool(i.front_facing))\n    {\n        _706 = _703;\n    }\n    else\n    {\n        _706 = -_703;\n    }\n    return _706;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _844, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_844.fa_env_horizon.w));\n    float param = _844.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9931 = fa_tex_fix(param_2, param_3);\n    float4 _13438 = base_t;\n    _13438.x = _9931.x;\n    _13438.y = _9931.y;\n    _13438.z = _9931.z;\n    base_t = _13438;\n    float4 _9945 = (_13438 * _844.fa_base_color) * i.vertex_color;\n    float3 _13109 = i.world_normal;\n    float2 _13132 = float2(0.0);\n    if (_844.fa_maps.z > 0.5)\n    {\n        float param_4 = _844.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_844.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9980 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9980 * 2.0) - float3(1.0);\n        bool _9987 = _844.fa_layers_f.w > 0.5;\n        bool _9994;\n        if (_9987)\n        {\n            _9994 = _844.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _9994 = _9987;\n        }\n        if (_9994)\n        {\n            _13132 = m.xy;\n        }\n        else\n        {\n            float3 _10003 = m;\n            float2 _10005 = _10003.xy * _844.fa_maps.x;\n            float3 _13446 = _10003;\n            _13446.x = _10005.x;\n            _13446.y = _10005.y;\n            m = _13446;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13446;\n            _13109 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_844.fa_env_horizon.w));\n    float param_10 = _844.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10035 = fa_tex_fix(param_12, param_13);\n    float4 _13449 = mrt;\n    _13449.x = _10035.x;\n    _13449.y = _10035.y;\n    _13449.z = _10035.z;\n    mrt = _13449;\n    float4 _10065 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_844.fa_env_horizon.w));\n    float param_14 = _844.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _10065.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10076 = fa_tex_fix(param_16, param_17);\n    float param_18 = _844.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_844.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10108 = fa_tex_fix(param_20, param_21);\n    float _13114 = _844.fa_layers_a.x;\n    float _13115 = _844.fa_layers_a.y;\n    float _13118 = _844.fa_layers_a.z;\n    float _13117 = _844.fa_layers_b.w;\n    float _13120 = _844.fa_layers_c.x;\n    if (_844.fa_layers_c.z > 0.5)\n    {\n        if (mod(_844.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _13114 *= _10076.y;\n            _13115 *= _10076.z;\n            _13117 *= _10065.w;\n        }\n        if (_844.fa_layers_c.z > 1.5)\n        {\n            _13118 *= mrt.x;\n            _13120 *= mrt.w;\n        }\n    }\n    return Surface{ _9945.xyz, _9945.w, _13109, fast::clamp(_844.fa_pbr.x * _10035.z, 0.0, 1.0), fast::clamp(_844.fa_pbr.y * _10035.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_844.fa_maps.y * (_10076.x - 1.0)), _844.fa_emissive.xyz + (_844.fa_model_emissive.xyz * _10108), _13114, _13115, _844.fa_layers_b.xyz, _13117, _13118, _844.fa_layers_a.w, _13120, _844.fa_layers_c.y, _844.fa_layers_d.xyz, _844.fa_tr_a.x, _844.fa_tr_a.y, _844.fa_tr_b.xyz, _844.fa_tr_a.z, _844.fa_layers_e.x, _844.fa_layers_e.y, _844.fa_layers_e.z, _844.fa_layers_f.xyz, _844.fa_layers_e.w, _13132 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> height, sampler height_smp)\n{\n    s.albedo *= mix(0.5, 1.0, height.sample(height_smp, i.uv).x);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2026 = rect.zw - rect.xy;\n    float2 _2030 = _2026 * atlas;\n    float2 _2034 = ddx * _2030;\n    float2 _2038 = ddy * _2030;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2026)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2034, _2034), dot(_2038, _2038)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2071 = _844.fa_counts.y < 0.5;\n    bool _2078;\n    if (!_2071)\n    {\n        _2078 = _844.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2078 = _2071;\n    }\n    if (_2078)\n    {\n        return;\n    }\n    float3 _2084 = dfdx(world_pos);\n    float3 _2087 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2091 = fa_cluster_texel(param, _844, fa_light_tex, fa_shadow_smp);\n    int _2095 = int(_2091.w);\n    if (_2095 < 1)\n    {\n        return;\n    }\n    int _2105 = int(_844.fa_counts.y + 0.5);\n    int param_1 = _2105;\n    float4 _2109 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2112 = _2109.yz;\n    int _2116 = int(_2109.w);\n    int param_2 = _2105 + 1;\n    float4 _2121 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2122 = _2121.x;\n    int _2128 = int(_844.fa_counts.w + 0.5) - 1;\n    int _2132 = int(_2091.z);\n    float3 _2397;\n    for (int k = 0; k < _2095; k++)\n    {\n        int _2145 = _2132 + k;\n        int param_3 = _2116 + (_2145 >> 2);\n        int _2162 = (_2105 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2145 & 3]) * 7);\n        int param_4 = _2162 + 6;\n        float4 _2167 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2167.w + 0.5) >> _2128) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2162;\n        float4 _2182 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2162 + 1;\n        float4 _2187 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2162 + 2;\n        float4 _2192 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2195 = _2182.xyz;\n        float _2200 = dot(_2195, world_pos) + _2182.w;\n        float3 _2202 = _2187.xyz;\n        float _2207 = dot(_2202, world_pos) + _2187.w;\n        float3 _2209 = _2192.xyz;\n        float _2214 = dot(_2209, world_pos) + _2192.w;\n        bool _2219 = abs(_2200) > 0.5;\n        bool _2227;\n        if (!_2219)\n        {\n            _2227 = abs(_2207) > 0.5;\n        }\n        else\n        {\n            _2227 = _2219;\n        }\n        bool _2235;\n        if (!_2227)\n        {\n            _2235 = abs(_2214) > 0.5;\n        }\n        else\n        {\n            _2235 = _2227;\n        }\n        if (_2235)\n        {\n            continue;\n        }\n        float _2250 = fast::clamp(dot(geo_normal, fast::normalize(_2209)) * _2167.z, 0.0, 1.0);\n        if (_2250 <= 0.0)\n        {\n            continue;\n        }\n        float _2270 = (fast::clamp((0.5 - abs(_2214)) * 10.0, 0.0, 1.0) * _2250) * _2167.x;\n        float2 _2278 = float2(_2200 + 0.5, 0.5 - _2207);\n        float2 _2288 = float2(dot(_2195, _2084), dot(_2202, _2084));\n        float2 _2298 = float2(dot(_2195, _2087), dot(_2202, _2087));\n        int param_8 = _2162 + 5;\n        float4 _2303 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2162 + 3;\n        float4 _2308 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2162 + 4;\n        float4 _2313 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2303.xyz;\n        bool _2323 = _2308.z > _2308.x;\n        if (_2323)\n        {\n            float4 param_11 = _2308;\n            float2 param_12 = _2278;\n            float2 param_13 = _2112;\n            float2 param_14 = _2288;\n            float2 param_15 = _2298;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2122 > 0.5) && (_2122 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2349 = fa_dc_to_linear(param_16);\n                float4 _13210 = tx;\n                _13210.x = _2349.x;\n                _13210.y = _2349.y;\n                _13210.z = _2349.z;\n                tx = _13210;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2270 * tex_a) * _2303.w, 0.0, 1.0)));\n        if (_2313.z > _2313.x)\n        {\n            float4 param_17 = _2313;\n            float2 param_18 = _2278;\n            float2 param_19 = _2112;\n            float2 param_20 = _2288;\n            float2 param_21 = _2298;\n            float4 _2393 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2122 > 1.5)\n            {\n                float3 param_22 = _2393.xyz;\n                float3 _2403 = fa_dc_to_srgb(param_22);\n                _2397 = _2403;\n            }\n            else\n            {\n                _2397 = _2393.xyz;\n            }\n            float3 _2412 = (_2397 * 2.0) - float3(1.0);\n            float2 _2417 = _2412.xy * _2167.y;\n            float3 _2439 = (fast::normalize(_2195) * _2417.x) + (fast::normalize(_2202) * _2417.y);\n            float3 _2442 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2442, fast::normalize((_2442 * fast::max(_2412.z, 0.0500000007450580596923828125)) + (_2439 - (_2442 * dot(_2442, _2439)))), float3(fast::clamp(_2270 * (_2323 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _10437 = ix < org.x;\n    bool _10446;\n    if (!_10437)\n    {\n        _10446 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10446 = _10437;\n    }\n    bool _10454;\n    if (!_10446)\n    {\n        _10454 = iz < org.y;\n    }\n    else\n    {\n        _10454 = _10446;\n    }\n    bool _10463;\n    if (!_10454)\n    {\n        _10463 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10463 = _10454;\n    }\n    if (_10463)\n    {\n        return 0.0;\n    }\n    int _10473 = ((ix & 31) * 32) + (iz & 31);\n    int _10478 = base + (_10473 >> 2);\n    float4 _10489 = fa_light_tex.read(uint2(int2(_10478 & 1023, _10478 >> 10)), 0);\n    int _10492 = _10473 & 3;\n    float _10496;\n    if (_10492 == 0)\n    {\n        _10496 = _10489.x;\n    }\n    else\n    {\n        float _10504;\n        if (_10492 == 1)\n        {\n            _10504 = _10489.y;\n        }\n        else\n        {\n            float _10512;\n            if (_10492 == 2)\n            {\n                _10512 = _10489.z;\n            }\n            else\n            {\n                _10512 = _10489.w;\n            }\n            _10504 = _10512;\n        }\n        _10496 = _10504;\n    }\n    return float(y < (_10496 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_844.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _10542 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _10547 = _10542.xz - float2(0.5);\n    float2 _10550 = floor(_10547);\n    float2 _10554 = _10547 - _10550;\n    int _10558 = int(_10550.x);\n    int _10562 = int(_10550.y);\n    int _10566 = int(_844.fa_weather3.x);\n    int2 _10574 = int2(int(_844.fa_weather3.y), int(_844.fa_weather3.z));\n    int param = _10558;\n    int param_1 = _10562;\n    float _10582 = _10542.y;\n    float param_2 = _10582;\n    int param_3 = _10566;\n    int2 param_4 = _10574;\n    int _10590 = _10558 + 1;\n    int param_5 = _10590;\n    int param_6 = _10562;\n    float param_7 = _10582;\n    int param_8 = _10566;\n    int2 param_9 = _10574;\n    int _10604 = _10562 + 1;\n    int param_10 = _10558;\n    int param_11 = _10604;\n    float param_12 = _10582;\n    int param_13 = _10566;\n    int2 param_14 = _10574;\n    int param_15 = _10590;\n    int param_16 = _10604;\n    float param_17 = _10582;\n    int param_18 = _10566;\n    int2 param_19 = _10574;\n    float _10634 = _10554.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _10634), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _10634), _10554.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _844)\n{\n    return _844.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _10224 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _10234 = _10224 + float3(dot(_10224, _10224.yzx + float3(33.3300018310546875)));\n    return fract((_10234.x + _10234.y) * _10234.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _10248 = floor(p);\n    float2 _10251 = fract(p);\n    float2 _10259 = (_10251 * _10251) * (float2(3.0) - (_10251 * 2.0));\n    float2 _10264 = mod(_10248, float2(period));\n    float2 _10271 = mod(_10248 + float2(1.0), float2(period));\n    float2 param = _10264;\n    float2 param_1 = float2(_10271.x, _10264.y);\n    float _10283 = _10259.x;\n    float2 param_2 = float2(_10264.x, _10271.y);\n    float2 param_3 = _10271;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10283), mix(fa_hash21(param_2), fa_hash21(param_3), _10283), _10259.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _844)\n{\n    float _10326 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10326 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _10334 = xz * 3.0;\n    float2 _10340 = mod(floor(_10334), float2(3840.0));\n    float2 param = _10340 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _10358 = fract(_10334) - float2(0.5);\n    float2 param_1 = _10340 + float2(3.0);\n    float2 param_2 = _10340 + float2(29.0);\n    float2 _10376 = _10358 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _10340 + float2(17.0);\n    float _10388 = fract((_844.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _10391 = length(_10376);\n    float _10396 = _10391 - (_10388 * 0.3499999940395355224609375);\n    return (_10376 / float2(fast::max(_10391, 9.9999997473787516355514526367188e-05))) * ((sin(_10396 * 70.0) * (((1.0 - _10388) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10396)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_10358.x), abs(_10358.y))))) * _10326);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _10650 = fast::clamp(_844.fa_weather.x, 0.0, 1.0);\n    float wet = _10650;\n    float _10654 = fast::clamp(_844.fa_weather.y, 0.0, 1.0);\n    float snow = _10654;\n    float _10658 = fast::clamp(_844.fa_weather.w, 0.0, 1.0);\n    float pud = _10658;\n    if (((_10650 <= 0.0) && (_10654 <= 0.0)) && (_10658 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10676 = 1.0 - fa_shelter(param, _844, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _10678 = wet;\n    float _10679 = _10678 * _10676;\n    wet = _10679;\n    float _10681 = snow;\n    float _10682 = _10681 * _10676;\n    snow = _10682;\n    float _10684 = pud;\n    float _10685 = _10684 * _10676;\n    pud = _10685;\n    if (((_10679 <= 0.0) && (_10682 <= 0.0)) && (_10685 <= 0.0))\n    {\n        return;\n    }\n    float3 _10700 = s.normal;\n    float _10704 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_10700).y);\n    float _10707 = s.metallic;\n    float _10709 = 1.0 - fast::clamp(_10707, 0.0, 1.0);\n    float _10713 = 1.0 - _10704;\n    float _10714 = wet * _10713;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10714) * _10709));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _10714);\n    float _10737 = (0.300000011920928955078125 * _10714) * _10709;\n    if (_10737 > s.clearcoat)\n    {\n        s.clearcoat = _10737;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10750;\n    if (pud > 0.0)\n    {\n        _10750 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10750 = 0.0;\n    }\n    if (_10750 > 0.0)\n    {\n        float2 _10768 = fa_world_pos.xz + fa_weather_origin(_844);\n        float2 param_1 = _10768 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_10768 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10801 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10750) * _10713;\n        if (_10801 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_10801));\n            float _10816 = fast::clamp(_844.fa_weather2.x, 0.0, 1.0);\n            if (_10816 > 0.0)\n            {\n                float2 param_5 = _10768;\n                float param_6 = _10816;\n                float param_7 = fa_footprint;\n                float2 _10828 = fa_ripples(param_5, param_6, param_7, _844);\n                n += (float3(_10828.x, 0.0, _10828.y) * _10801);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10801));\n            s.metallic *= (1.0 - _10801);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10801);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10801);\n            s.clearcoat = fast::max(s.clearcoat, _10801);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_844.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_10704 * 0.949999988079071044921875));\n    s.metallic *= _10713;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10704);\n    s.clearcoat *= _10713;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6435 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6443 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6446 = int(_6435);\n    int _6449 = int(_6443);\n    float _6459 = _6443 - float(_6449);\n    int _6514 = (_6446 * 9) + _6449;\n    int _6534 = ((_6446 + 1) * 9) + _6449;\n    return mix(mix(_6510[_6514], _6510[_6514 + 1], _6459), mix(_6510[_6534], _6510[_6534 + 1], _6459), _6435 - float(_6446));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13018 = false;\n    float _13019 = 1.0;\n    float _13020 = 1.0;\n    float _13021 = 1.0;\n    float _13022 = 0.0;\n    float _13023 = 0.0;\n    float _13024 = 0.0;\n    float _13025 = 0.0;\n    float _13027 = 1.0;\n    bool _13028 = false;\n    float3 _13029 = float3(0.0);\n    float _13030 = 1.0;\n    float _13031 = 1.0;\n    float _13032 = 1.0;\n    float _13033 = 0.0;\n    float _13034 = 0.0;\n    float3 _13035 = float3(1.0, 0.0, 0.0);\n    float3 _13036 = float3(0.0, 0.0, 1.0);\n    float _13037 = 1.0;\n    float _13038 = 1.0;\n    bool _13039 = false;\n    float _13040 = 0.0;\n    float3 _13041 = float3(1.0, 0.0, 0.0);\n    float _13042 = 0.0;\n    float _13043 = 0.0;\n    float3 _13044 = float3(1.0);\n    float _13045 = 0.0;\n    float _6593 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6597 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6602 = (_6593 != 1.0) || (_6597 != 1.5);\n    bool _6610;\n    if (!_6602)\n    {\n        _6610 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6610 = _6602;\n    }\n    if (_6610)\n    {\n        float _6618 = (_6597 - 1.0) / (_6597 + 1.0);\n        f0 = mix(fast::min(float3(_6618 * _6618) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6593, s.albedo, float3(metallic));\n        _13019 = mix(_6593, 1.0, metallic);\n        _13018 = true;\n    }\n    float _6645 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6645 > 0.0)\n    {\n        float _6653 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13022 = _6645;\n        _13023 = _6653;\n        float _6660 = _6653 * _6653;\n        _13024 = _6660;\n        _13025 = _6660 * _6660;\n        float _6672 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13027 = _6672;\n        _13020 = 1.0 - (_6645 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6672, 0.0, 1.0), 5.0))));\n        _13018 = true;\n    }\n    float3 _6691 = fast::max(s.sheen_color, float3(0.0));\n    float _6700 = fast::max(_6691.x, fast::max(_6691.y, _6691.z));\n    if (_6700 > 0.0)\n    {\n        float _6708 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13028 = true;\n        _13029 = _6691;\n        _13030 = _6708;\n        _13031 = _6708 * _6708;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6708;\n        float _6725 = fa_sheen_albedo(param, param_1);\n        _13033 = _6725;\n        _13032 = 1.0 - fast::min(_6700 * _6725, 1.0);\n        _13018 = true;\n    }\n    _13021 = _13020 * _13032;\n    float _6744 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6744 != 0.0)\n    {\n        float3 _6759 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6759;\n        if (dot(_6759, _6759) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6775 = t;\n        float3 _6776 = fast::normalize(_6775);\n        t = _6776;\n        float3 _6801 = fast::normalize((_6776 * cos(s.anisotropy_rotation)) + ((cross(n, _6776) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13035 = _6801;\n        _13036 = cross(n, _6801);\n        float _6811 = roughness * roughness;\n        float _6817 = mix(_6811, 1.0, _6744 * _6744);\n        bool _6819 = _6744 > 0.0;\n        _13037 = _6819 ? _6817 : _6811;\n        _13038 = _6819 ? _6811 : _6817;\n        _13034 = _6744;\n        _13018 = true;\n    }\n    float _6836 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6836 > 0.0)\n    {\n        float3 _6851 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6851;\n        if (dot(_6851, _6851) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6866 = t_1;\n        float3 _6867 = fast::normalize(_6866);\n        t_1 = _6867;\n        float3 _6876 = cross(n, _6867) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13041 = fast::normalize((t_1 * s.hair_flow.x) + (_6876 * s.hair_flow.y));\n        }\n        else\n        {\n            _13041 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6876 * sin(s.anisotropy_rotation)));\n        }\n        _13039 = true;\n        _13040 = _6836;\n        _13042 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13043 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13044 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13045 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6836;\n        _13018 = true;\n    }\n    return FaLayers{ short(_13018), _13019, _13020, _13021, _13022, _13023, _13024, _13025, i.world_normal, _13027, short(_13028), _13029, _13030, _13031, _13032, _13033, _13034, _13035, _13036, _13037, _13038, short(_13039), _13040, _13041, _13042, _13043, _13044, _13045 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _844, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_844.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5595 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5595;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _844)\n{\n    return 1.0 + (3.0 * fast::clamp(_844.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _844, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6247 = (1.0 - _844.fa_rpa_tile.w) - _844.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6252 = _844.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6247 > 0.0005000000237487256526947021484375)\n    {\n        if (_6252)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _844.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _844, fa_env_smp, fa_probe_atlas) * _6247;\n            }\n        }\n        else\n        {\n            amb = _844.fa_ambient.xyz * _6247;\n        }\n    }\n    bool _6302 = _844.fa_rpa_tile.w > 0.0;\n    if (_6302)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _844.fa_rpa_tile.xy;\n            float param_4 = _844.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _844, fa_env_smp, fa_probe_atlas) * _844.fa_rpa_tile.w);\n        }\n    }\n    bool _6333 = _844.fa_rpb_tile.w > 0.0;\n    if (_6333)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _844.fa_rpb_tile.xy;\n            float param_7 = _844.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _844, fa_env_smp, fa_probe_atlas) * _844.fa_rpb_tile.w);\n        }\n    }\n    if ((_6252 || _6302) || _6333)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_844);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5615 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5618 = _5615.x;\n    float _5620 = _5615.z;\n    float2 e = float2(_5618, _5620);\n    if (_5615.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5620)) * ((_5618 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5618)) * ((_5620 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _10916 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _10921 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _10926 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _10931 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _10934 = _10931.z < 0.5;\n    bool _10942;\n    if (!_10934)\n    {\n        _10942 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _10942 = _10934;\n    }\n    if (_10942)\n    {\n        return float3(0.0);\n    }\n    float _10949 = fast::max(_10916.w, 9.9999997473787516355514526367188e-05);\n    float3 _10952 = _10921.xyz;\n    float3 _10956 = _10916.xyz;\n    float3 _10960 = (fa_world_pos - _10956) / float3(_10949);\n    float3 _10969 = fast::min(_10960 + float3(0.5), (_10952 - float3(0.5)) - _10960);\n    float _10978 = fast::min(_10969.x, fast::min(_10969.y, _10969.z));\n    if (!(_10978 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _10993 = _10952 - float3(1.0);\n    float3 _10994 = fast::clamp(_10960, float3(0.0), _10993);\n    float3 _11002 = fast::min(floor(_10994), fast::max(_10952 - float3(2.0), float3(0.0)));\n    float3 _11006 = _10994 - _11002;\n    float3 _11017 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10949));\n    int _11022 = int(_10926.y + 0.5);\n    float _11027 = 0.3257350027561187744140625 * n.y;\n    float _11031 = 0.3257350027561187744140625 * n.z;\n    float _11035 = 0.3257350027561187744140625 * n.x;\n    float _11042 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11049 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11058 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11065 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11078 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11085 = 8 + int(_10931.w);\n    float _11112;\n    float _11125;\n    float _11139;\n    for (int k = 0; k < _11085; k++)\n    {\n        float _11098 = float(k & 1);\n        float _11102 = float((k >> 1) & 1);\n        float _11106 = float((k >> 2) & 1);\n        if (_11098 > 0.5)\n        {\n            _11112 = _11006.x;\n        }\n        else\n        {\n            _11112 = 1.0 - _11006.x;\n        }\n        if (_11102 > 0.5)\n        {\n            _11125 = _11006.y;\n        }\n        else\n        {\n            _11125 = 1.0 - _11006.y;\n        }\n        if (_11106 > 0.5)\n        {\n            _11139 = _11006.z;\n        }\n        else\n        {\n            _11139 = 1.0 - _11006.z;\n        }\n        float _11149 = (_11112 * _11125) * _11139;\n        if (!(_11149 > 0.0))\n        {\n            continue;\n        }\n        float3 _11162 = fast::min(_11002 + float3(_11098, _11102, _11106), _10993);\n        int _11182 = int(((_10926.x + _11162.x) + (_10921.x * (_11162.y + (_10921.y * _11162.z)))) + 0.5);\n        float2 _11196 = float2(float(_11182 % _11022) * 10.0, 1024.0 + (float(_11182 / _11022) * 11.0));\n        float2 param_4 = _11196 + float2(9.5, 10.5);\n        float4 _11204 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _11207 = _11204.y < 0.5;\n        bool _11216;\n        if (!_11207)\n        {\n            _11216 = _11204.x > _10931.y;\n        }\n        else\n        {\n            _11216 = _11207;\n        }\n        if (_11216)\n        {\n            continue;\n        }\n        float3 _11228 = _11017 - (_10956 + (_11162 * _10949));\n        float _11231 = length(_11228);\n        float3 _11237 = _11228 / float3(fast::max(_11231, 9.9999997473787516355514526367188e-05));\n        float _11247 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_11237, n) + 1.0) * 0.5);\n        float w = _11149 * (_11247 * _11247);\n        float3 param_5 = _11237;\n        float2 param_6 = (_11196 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _11266 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _11273 = _11231 / fast::max(_10926.z, 9.9999997473787516355514526367188e-05);\n        float _11276 = _11266.x;\n        if (_11273 > _11276)\n        {\n            float _11289 = fast::max(_11266.y - (_11276 * _11276), 0.0);\n            float _11294 = _11273 - _11276;\n            float _11303 = _11289 / fast::max(_11289 + (_11294 * _11294), 9.9999999600419720025001879548654e-13);\n            w *= ((_11303 * _11303) * _11303);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _11196 + float2(0.5, 10.5);\n        float2 param_8 = _11196 + float2(1.5, 10.5);\n        float2 param_9 = _11196 + float2(2.5, 10.5);\n        float2 param_10 = _11196 + float2(3.5, 10.5);\n        float2 param_11 = _11196 + float2(4.5, 10.5);\n        float2 param_12 = _11196 + float2(5.5, 10.5);\n        float2 param_13 = _11196 + float2(6.5, 10.5);\n        float2 param_14 = _11196 + float2(7.5, 10.5);\n        float2 param_15 = _11196 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11027)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11031)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11035)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11042)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11049)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11058)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11065)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11078)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_10978 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11427;\n    if (_844.fa_gi.z > 0.5)\n    {\n        _11427 = _10931.x;\n    }\n    else\n    {\n        _11427 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_10926.w * _11427);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _11448 = _844.fa_stereo_px.x > 0.0;\n    bool _11456;\n    if (_11448)\n    {\n        _11456 = gl_FragCoord.x >= _844.fa_stereo_px.x;\n    }\n    else\n    {\n        _11456 = _11448;\n    }\n    float4 _11457;\n    if (_11456)\n    {\n        _11457 = _844.fa_camera_pos_r;\n    }\n    else\n    {\n        _11457 = _844.fa_camera_pos;\n    }\n    float3 _11469 = fast::normalize(_11457.xyz - fa_world_pos);\n    int _11474 = int(_844.fa_gi.x + 0.5);\n    int _11479 = int(_844.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11479) && (k < 8); k++)\n    {\n        int param = _11474 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11469;\n        float3 _11504 = fa_gi_grid(param, param_1, param_2, param_3, _844, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _11509 = param_3 * left;\n        acc += (_11504 * _11509);\n        left -= _11509;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_844.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11538 = fa_gi_light(param, param_1, _844, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _11538;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _844, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_844.fa_gi_px.x > 0.5)\n    {\n        float4 _11579 = float4(fa_world_pos, 1.0);\n        float2 _11598 = float2(dot(_844.fa_ct_vpx, _11579), dot(_844.fa_ct_vpy, _11579)) / float2(fast::max(dot(_844.fa_ct_vpw, _11579), 9.9999997473787516355514526367188e-05));\n        float _11607;\n        if (_844.fa_ct_a.y > 0.5)\n        {\n            _11607 = (_11598.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11607 = 0.5 - (_11598.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_11598.x * 0.5) + 0.5, _11607) * _844.fa_ct_a.zw), int2(0), int2(_844.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_844.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _844.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _844, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_844.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _844, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_844.fa_cl_info.x) + int(_844.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _844, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _844)\n{\n    return li * ((_844.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _8423;\n    if (fa_lm.z > 0.5)\n    {\n        _8423 = 0.0;\n    }\n    else\n    {\n        _8423 = 1.0 - fast::clamp(_844.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _8436 = _844.fa_gi_px.y > 0.5;\n    if ((_8423 >= 1.0) && (!_8436))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _844) + 3;\n    float4 _8451 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _8466;\n    if (_8436)\n    {\n        _8466 = (int(_8451.y + 0.5) & (int(_844.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8466 = _8436;\n    }\n    if (_8466)\n    {\n        return 0.0;\n    }\n    bool _8471 = _8423 < 1.0;\n    bool _8477;\n    if (_8471)\n    {\n        _8477 = _8451.w > 0.5;\n    }\n    else\n    {\n        _8477 = _8471;\n    }\n    return _8477 ? _8423 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _844) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _844);\n    float3 _8732 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8738;\n    if (fa_light_type(param_2, _844, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8738 = fast::normalize(_8732);\n    }\n    else\n    {\n        _8738 = fast::normalize(_8732 - world_pos);\n    }\n    float3 _8753;\n    if (dot(gn, _8738) < 0.0)\n    {\n        _8753 = -gn;\n    }\n    else\n    {\n        _8753 = gn;\n    }\n    return _8753;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1021 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1034 = (c - (ru * hx)) - p;\n        float3 _1040 = ru * (2.0 * hx);\n        float _1046 = fast::max(dot(_1040, _1040), 9.9999999392252902907785028219223e-09);\n        float _1050 = dot(_1034, _1040);\n        float t = fast::clamp((-_1050) / _1046, 0.0, 1.0);\n        if (_1021)\n        {\n            float _1065 = dot(r, _1040);\n            float _1071 = _1046 - (_1065 * _1065);\n            if (abs(_1071) > (9.9999997473787516355514526367188e-06 * _1046))\n            {\n                t = fast::clamp(((dot(r, _1034) * _1065) - _1050) / _1071, 0.0, 1.0);\n            }\n        }\n        return (p + _1034) + (_1040 * t);\n    }\n    float3 q = p;\n    float _1103 = dot(r, axis);\n    bool _1111;\n    if (_1021)\n    {\n        _1111 = abs(_1103) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1111 = _1021;\n    }\n    if (_1111)\n    {\n        float _1121 = dot(c - p, axis) / _1103;\n        if (_1121 > 0.0)\n        {\n            q = p + (r * _1121);\n        }\n    }\n    float3 _1134 = q - c;\n    float2 xy = float2(dot(_1134, ru), dot(_1134, uu));\n    if (shape > 0.5)\n    {\n        float _1149 = length(xy);\n        if (_1149 > hx)\n        {\n            xy *= (hx / _1149);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _718 = abs(d);\n    float _720 = _718.x;\n    float _722 = _718.y;\n    bool _723 = _720 >= _722;\n    bool _731;\n    if (_723)\n    {\n        _731 = _720 >= _718.z;\n    }\n    else\n    {\n        _731 = _723;\n    }\n    int _732;\n    if (_731)\n    {\n        _732 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _746;\n        if (_722 >= _718.z)\n        {\n            _746 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _746 = (d.z > 0.0) ? 4 : 5;\n        }\n        _732 = _746;\n    }\n    return _732;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _940 = dot(d, right);\n    float _944 = dot(d, up);\n    float _955;\n    if (((_940 * _940) + (_944 * _944)) > 1.0000000133514319600180897396058e-10)\n    {\n        _955 = precise::atan2(_944, _940) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _955 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_955 - floor(_955)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1187 = fa_light_base(param, _844);\n    bool _1191 = _844.fa_ambient.w > 4.5;\n    int param_1 = _1187;\n    float4 _1195 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1187 + 1;\n    float4 _1200 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1203 = _1200.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1215 = _1191 && (_1203 > 2.5);\n    fa_light_is_area = _1215;\n    bool _1217 = _1203 < 0.5;\n    float3 l;\n    if (_1217)\n    {\n        l = fast::normalize(_1195.xyz);\n        if (_1191)\n        {\n            int param_3 = _1187 + 6;\n            float4 _1231 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1231.z > 0.5)\n            {\n                int param_4 = _1187 + 4;\n                float4 _1241 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1187 + 5;\n                float4 _1246 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1231.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1241.xyz) * _1241.w, (-dot(world_pos, _1246.xyz)) * _1246.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1276 = _1195.xyz;\n        float3 _1278 = _1276 - world_pos;\n        float3 to_light = _1278;\n        float _1281 = length(_1278);\n        float reach = _1281;\n        bool front = true;\n        if (_1215)\n        {\n            int param_8 = _1187 + 7;\n            reach = fast::max(_1281 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1187 + 4;\n            float4 _1305 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1187 + 5;\n            float4 _1310 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1187 + 6;\n            float4 _1315 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1316 = _1315.w;\n            int param_12 = _1187 + 2;\n            float3 _1323 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1325 = _1316 > 1.5;\n            bool _1333;\n            if (!_1325)\n            {\n                _1333 = dot(_1323, to_light) < 0.0;\n            }\n            else\n            {\n                _1333 = _1325;\n            }\n            front = _1333;\n            float3 r = float3(0.0);\n            bool _1340 = _844.fa_stereo_px.x > 0.0;\n            bool _1351;\n            if (_1340)\n            {\n                _1351 = gl_FragCoord.x >= _844.fa_stereo_px.x;\n            }\n            else\n            {\n                _1351 = _1340;\n            }\n            float4 _1352;\n            if (_1351)\n            {\n                _1352 = _844.fa_camera_pos_r;\n            }\n            else\n            {\n                _1352 = _844.fa_camera_pos;\n            }\n            float3 _1365 = _1352.xyz - world_pos;\n            bool _1369 = dot(n, n) > 0.5;\n            bool _1377;\n            if (_1369)\n            {\n                _1377 = dot(_1365, _1365) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1377 = _1369;\n            }\n            if (_1377)\n            {\n                r = reflect(-fast::normalize(_1365), fast::normalize(n));\n            }\n            float3 param_13 = _1276;\n            float3 param_14 = _1323;\n            float3 param_15 = _1305.xyz;\n            float3 param_16 = _1310.xyz;\n            float param_17 = _1305.w;\n            float param_18 = _1310.w;\n            float param_19 = _1316;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1413 = length(to_light);\n        dist = _1413;\n        l = to_light / float3(fast::max(_1413, 9.9999997473787516355514526367188e-05));\n        float _1427 = reach / fast::max(_1195.w, 0.001000000047497451305389404296875);\n        float _1433 = fast::clamp(1.0 - (_1427 * _1427), 0.0, 1.0);\n        float _1435;\n        if (front)\n        {\n            _1435 = _1433 * _1433;\n        }\n        else\n        {\n            _1435 = 0.0;\n        }\n        atten = _1435;\n        bool _1446 = _1203 < 2.5;\n        if ((_1203 > 1.5) && _1446)\n        {\n            int param_22 = _1187 + 2;\n            float4 _1454 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1464 = _1454.w;\n            int param_23 = _1187 + 3;\n            float4 _1469 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1470 = _1469.x;\n            float cos_inner = _1470;\n            if (_1470 > 1.5)\n            {\n                cos_inner = mix(_1464, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1464, cos_inner, dot(-l, fast::normalize(_1454.xyz)));\n        }\n        if (_1191 && (_1203 < 1.5))\n        {\n            int param_24 = _1187 + 6;\n            float4 _1494 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1494.z > 0.5)\n            {\n                float3 _1502 = -to_light;\n                int param_25 = _1187 + 4;\n                int param_26 = _1187 + 5;\n                float3 _1516 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1520 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1529 = float3(dot(_1502, _1516), dot(_1502, _1520), dot(_1502, cross(_1516, _1520)));\n                float3 param_27 = _1529;\n                int _1533 = fa_cube_face(param_27);\n                int param_28 = _1533;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1560 = float2(dot(_1529, cross(param_29, param_30)), dot(_1529, param_30)) / float2(fast::max(dot(_1529, param_29), 9.9999997473787516355514526367188e-05));\n                int _1564 = _1533 / 3;\n                float2 param_31 = _1494.xy + (float2(float(_1533 - (_1564 * 3)), float(_1564)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1560.x), 0.5 - (0.5 * _1560.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1187 + 7;\n            float4 _1594 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1594.z > 0.5)\n            {\n                int param_34 = _1187 + 2;\n                int param_35 = _1187 + 4;\n                int param_36 = _1187 + 5;\n                float2 param_37 = _1594.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1191 && _1446)\n            {\n                int param_42 = _1187 + 6;\n                float4 _1641 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1187 + 7;\n                float4 _1646 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1649 = _1641.z > 0.5;\n                bool _1656;\n                if (!_1649)\n                {\n                    _1656 = _1646.z > 0.5;\n                }\n                else\n                {\n                    _1656 = _1649;\n                }\n                if (_1656)\n                {\n                    int param_44 = _1187 + 2;\n                    float4 _1663 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1667 = fast::normalize(_1663.xyz);\n                    int param_45 = _1187 + 4;\n                    float4 _1672 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1187 + 5;\n                    float4 _1677 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1649)\n                    {\n                        float3 _1685 = -to_light;\n                        float _1692 = _1663.w;\n                        float _1708 = 0.5 / fast::max(dot(_1685, _1667) * (sqrt(fast::max(1.0 - (_1692 * _1692), 0.0)) / fast::max(_1692, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1641.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1685, _1672.xyz) * _1708), 0.5 - (dot(_1685, _1677.xyz) * _1708));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1646.z > 0.5)\n                    {\n                        float2 param_49 = _1646.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1667;\n                        float3 param_52 = _1672.xyz;\n                        float3 param_53 = _1677.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13006 = _1200.xyz * atten;\n    if (_1191)\n    {\n        _13006 *= fa_light_tint;\n    }\n    int _1777;\n    if (_1217)\n    {\n        _1777 = 0;\n    }\n    else\n    {\n        _1777 = ((_1203 > 1.5) && (_1203 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13006, atten, 1.0, dist, _1777 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2533)\n{\n    float _2521;\n    if (i == 0)\n    {\n        _2521 = _2533.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2539;\n        if (i == 1)\n        {\n            _2539 = _2533.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2547;\n            if (i == 2)\n            {\n                _2547 = _2533.fa_shadow_split.z;\n            }\n            else\n            {\n                _2547 = _2533.fa_shadow_split.w;\n            }\n            _2539 = _2547;\n        }\n        _2521 = _2539;\n    }\n    return _2521;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2533)\n{\n    int param = (int(_2533.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2533)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _2990 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2533);\n    int _2993 = entry & 3;\n    float _2996;\n    if (_2993 == 0)\n    {\n        _2996 = _2990.x;\n    }\n    else\n    {\n        float _3004;\n        if (_2993 == 1)\n        {\n            _3004 = _2990.y;\n        }\n        else\n        {\n            float _3012;\n            if (_2993 == 2)\n            {\n                _3012 = _2990.z;\n            }\n            else\n            {\n                _3012 = _2990.w;\n            }\n            _3004 = _3012;\n        }\n        _2996 = _3004;\n    }\n    return _2996;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2533)\n{\n    float _3039 = 0.125 * exp2(float(level0));\n    float _3045 = exp2(float(got - level0));\n    float _3068 = _3039 * _3045;\n    return float4(_2533.fa_vsm_win[got].xy + (floor((page + floor(((_2533.fa_vsm_win[level0].xy - _2533.fa_vsm_win[got].xy) / float2(_3039)) + float2(0.5))) / float2(_3045)) * _3068), _3068, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2533)\n{\n    float _3087 = 0.125 * exp2(float(level0));\n    float2 _3096 = floor((at - _2533.fa_vsm_win[level0].xy) / float2(_3087));\n    float _3098 = _3096.x;\n    bool _3099 = _3098 < 0.0;\n    bool _3106;\n    if (!_3099)\n    {\n        _3106 = _3096.y < 0.0;\n    }\n    else\n    {\n        _3106 = _3099;\n    }\n    bool _3113;\n    if (!_3106)\n    {\n        _3113 = _3098 >= 64.0;\n    }\n    else\n    {\n        _3113 = _3106;\n    }\n    bool _3120;\n    if (!_3113)\n    {\n        _3120 = _3096.y >= 64.0;\n    }\n    else\n    {\n        _3120 = _3113;\n    }\n    if (_3120)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3136 = (int2(_2533.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3096)) & int2(63);\n    int param = level0;\n    int param_1 = (_3136.y * 64) + _3136.x;\n    float _3148 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2533);\n    if (_3148 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3160 = (int(_3148 + 0.5) >> 14) & 15;\n    if (_3160 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3160;\n        float2 param_4 = _3096;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2533).xyz, _3148);\n    }\n    return float4(_2533.fa_vsm_win[level0].xy + (_3096 * _3087), _3087, _3148);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2533)\n{\n    int _3197 = int(found.w + 0.5);\n    int _3205 = (_3197 & 16383) - 1;\n    int _3211 = int(_2533.fa_vsm_az.w + 0.5);\n    float _3215 = found.z * 0.0078125;\n    float _3220;\n    if (_2533.fa_shadow_bias.y > 0.0)\n    {\n        _3220 = _2533.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3220 = found.z * 0.01171875;\n    }\n    float _3233 = _3220 * b.z;\n    int _3259 = _3205 / _3211;\n    float2 _3270 = float2(float(_3205 - (_3259 * _3211)), float(_3259)) * 136.0;\n    uv = ((_3270 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3233)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2533.fa_vsm_atlas.xy;\n    rect = float4((_3270 + float2(0.5)) / _2533.fa_vsm_atlas.xy, (_3270 + float2(135.5)) / _2533.fa_vsm_atlas.xy);\n    float _3304 = fast::max(_2533.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3309;\n    if (_2533.fa_shadow_bias.x > 0.0)\n    {\n        _3309 = _2533.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3309 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3233)) - _2533.fa_vsm_ax.w) * _2533.fa_vsm_ay.w, 0.0, 1.0) - ((_3309 * (1.0 + (0.5 * b.w))) / _3304), _3215, _3304, ((_3215 * fast::min(b.w, 3.0)) * 0.5) / _3304);\n    fa_vsm_fresh = float(_3197 >> 18);\n    return (_3197 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2533)\n{\n    float _2837 = fast::max(_2533.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2842 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2848 = sqrt(1.0 - (_2842 * _2842));\n    float _2856 = fast::min(_2848 / fast::max(_2842, 0.20000000298023223876953125), 4.0);\n    float _2861;\n    if (_2533.fa_shadow_bias.y > 0.0)\n    {\n        _2861 = _2533.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2861 = 1.5 * _2533.fa_shadow_info[ci].x;\n    }\n    float4 _2886 = _2533.fa_shadow_mat[ci] * float4(world + (n * (_2861 * _2848)), 1.0);\n    rect = _2533.fa_shadow_rect[ci];\n    uv = _2886.xy;\n    z = float4(0.0);\n    float _2894 = _2886.x;\n    bool _2897 = _2894 < rect.x;\n    bool _2906;\n    if (!_2897)\n    {\n        _2906 = _2894 > rect.z;\n    }\n    else\n    {\n        _2906 = _2897;\n    }\n    bool _2915;\n    if (!_2906)\n    {\n        _2915 = _2886.y < rect.y;\n    }\n    else\n    {\n        _2915 = _2906;\n    }\n    bool _2924;\n    if (!_2915)\n    {\n        _2924 = _2886.y > rect.w;\n    }\n    else\n    {\n        _2924 = _2915;\n    }\n    bool _2931;\n    if (!_2924)\n    {\n        _2931 = _2886.z > 1.0;\n    }\n    else\n    {\n        _2931 = _2924;\n    }\n    if (_2931)\n    {\n        return false;\n    }\n    float _2940;\n    if (_2533.fa_shadow_bias.x > 0.0)\n    {\n        _2940 = _2533.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2940 = 1.5 * _2533.fa_shadow_info[ci].x;\n    }\n    z = float4(_2886.z - ((_2940 * (1.0 + (0.5 * _2856))) / _2837), _2533.fa_shadow_info[ci].x, _2837, ((_2533.fa_shadow_info[ci].x * fast::min(_2856, 3.0)) * 0.5) / _2837);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2580 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2584;\n    if (conv.x < 0.5)\n    {\n        _2584 = _2580;\n    }\n    else\n    {\n        _2584 = (conv.y * conv.z) / (conv.z - (_2580 * (conv.z - conv.y)));\n    }\n    return _2584;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _844, thread float4& gl_FragCoord)\n{\n    float _2482;\n    if (gl_FragCoord.x >= _844.fa_stereo_px.x)\n    {\n        _2482 = _844.fa_stereo_px.x;\n    }\n    else\n    {\n        _2482 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2482, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _844, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2533, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2630 = fa_shadow_noise(_844, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2636 = float2(cos(_2630), sin(_2630));\n    float2 dir = _2636;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2645;\n        if (k < 0.0)\n        {\n            _2645 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2645 = k;\n        }\n        float _2668 = fast::clamp((_2645 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2686 = sqrt((float(i) + 0.5) * 0.0625) * _2668;\n            float2 param_3 = uv + (dir * (_2533.fa_shadow_bias.zw * _2686));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2700 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2700 < (zr - (_2686 * plane)))\n            {\n                sum += _2700;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2728 = sum / cnt;\n        float _2738;\n        if (k < 0.0)\n        {\n            _2738 = (-k) / fast::max(_2728, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2738 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2728, 0.0) * unit) * _2738) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2636;\n    }\n    float lit = 0.0;\n    int _2772 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2772; i_1++)\n    {\n        float _2791 = sqrt((float(i_1) + 0.5) / float(_2772)) * radius;\n        float2 param_7 = uv + (dir * (_2533.fa_shadow_bias.zw * _2791));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2791 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2772);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2533, texture2d<float> fa_shadow_tex)\n{\n    if (_844.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4293 = int(_2533.fa_shadow_cfg.x + 0.5);\n    if (_4293 < 1)\n    {\n        return 1.0;\n    }\n    bool _4302 = _2533.fa_shadow_lcfg.y > 0.5;\n    float _4312 = dot(world - _2533.fa_shadow_eye.xyz, _2533.fa_shadow_fwd.xyz);\n    float _4315;\n    if (_4302)\n    {\n        _4315 = _2533.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4293 - 1;\n        _4315 = fa_shadow_split_at(param, _2533);\n    }\n    if (_4312 > _4315)\n    {\n        return 1.0;\n    }\n    int _4337 = int(_2533.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4302)\n    {\n        int _4354 = int(_2533.fa_vsm_sel.w + 0.5);\n        float _4369 = log2(fast::max(((_2533.fa_vsm_sel.x * _4312) + _2533.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2533.fa_vsm_sel.z;\n        int _4374 = clamp(int(floor(_4369)), 0, _4354);\n        own = _4374;\n        if (((_2533.fa_shadow_cfg.y > 0.0) && (_4369 > 0.0)) && (_4374 < _4354))\n        {\n            t = fast::clamp((fract(_4369) - (1.0 - _2533.fa_shadow_cfg.y)) / _2533.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4399 = (_4337 == 2) && (own < _4354);\n        wide = _4399;\n        int _4401;\n        if (_4399)\n        {\n            _4401 = min((own + 2), _4354);\n        }\n        else\n        {\n            _4401 = own;\n        }\n        m = _4401;\n        end = _4354 + 1;\n        tries = _4354 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4417 = _4293 > 1;\n        bool _4424;\n        if (_4417)\n        {\n            _4424 = _4312 > _2533.fa_shadow_split.x;\n        }\n        else\n        {\n            _4424 = _4417;\n        }\n        if (_4424)\n        {\n            m = 1;\n        }\n        bool _4428 = _4293 > 2;\n        bool _4435;\n        if (_4428)\n        {\n            _4435 = _4312 > _2533.fa_shadow_split.y;\n        }\n        else\n        {\n            _4435 = _4428;\n        }\n        if (_4435)\n        {\n            m = 2;\n        }\n        bool _4439 = _4293 > 3;\n        bool _4446;\n        if (_4439)\n        {\n            _4446 = _4312 > _2533.fa_shadow_split.z;\n        }\n        else\n        {\n            _4446 = _4439;\n        }\n        if (_4446)\n        {\n            m = 3;\n        }\n        int _4450 = min(_4293, 4);\n        end = _4450;\n        tries = _4450;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4302)\n    {\n        pa = float4(dot(world, _2533.fa_vsm_ax.xyz), dot(world, _2533.fa_vsm_ay.xyz), dot(n, _2533.fa_vsm_ax.xyz), dot(n, _2533.fa_vsm_ay.xyz));\n        float _4486 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4492 = sqrt(1.0 - (_4486 * _4486));\n        pb = float4(dot(world, _2533.fa_vsm_az.xyz), dot(n, _2533.fa_vsm_az.xyz), _4492, fast::min(_4492 / fast::max(_4486, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4585;\n    int _4656;\n    float _4684;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4302)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4539 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2533);\n            float _4541 = _4539.w;\n            bool _4542 = _4541 >= 0.0;\n            has = _4542;\n            none = (_4541 > (-1.5)) && (!_4542);\n            if (_4542)\n            {\n                float4 param_3 = _4539;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4562 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2533);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4562;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4578 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2533);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4578;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4585 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4585 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4337;\n            float param_25 = _2533.fa_shadow_cfg.w;\n            float param_26 = _4585;\n            float _4627 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _844, fa_shadow_smp, gl_FragCoord, _2533, fa_shadow_tex);\n            v = _4627;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4656 = end;\n            }\n            else\n            {\n                _4656 = m + 1;\n            }\n            m = _4656;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4302)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2533.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4684 = fa_shadow_split_at(param_27, _2533);\n                }\n                else\n                {\n                    _4684 = _2533.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4703 = _2533.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2533) - _4684, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4312 - (fa_shadow_split_at(param_29, _2533) - _4703)) / _4703, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4302)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4302)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4752 = fast::max(_2533.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2533.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4312 - (_2533.fa_shadow_split.x - _4752)) / _4752, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4773;\n        if ((found + 1) < _4293)\n        {\n            _4773 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4773 = 1.0;\n        }\n        s = mix(s, _4773, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2533, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4945 = _844.fa_ct_b.y > 0.5;\n    bool _4951;\n    if (_4945)\n    {\n        _4951 = _844.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4951 = _4945;\n    }\n    if (_4951)\n    {\n        float _4965 = dot(_844.fa_ct_fwd.xyz, fa_world_pos) + _844.fa_ct_fwd.w;\n        float4 _4973 = float4(fa_world_pos, 1.0);\n        float _4979 = dot(_844.fa_ct_vpw, _4973);\n        if (_4979 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4998 = float2(dot(_844.fa_ct_vpx, _4973), dot(_844.fa_ct_vpy, _4973)) / float2(_4979);\n            float _5003 = (_4998.x * 0.5) + 0.5;\n            float _5007;\n            if (_844.fa_ct_a.y > 0.5)\n            {\n                _5007 = (_4998.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5007 = 0.5 - (_4998.y * 0.5);\n            }\n            bool _5023 = _5003 >= 0.0;\n            bool _5029;\n            if (_5023)\n            {\n                _5029 = _5003 < 1.0;\n            }\n            else\n            {\n                _5029 = _5023;\n            }\n            bool _5035;\n            if (_5029)\n            {\n                _5035 = _5007 >= 0.0;\n            }\n            else\n            {\n                _5035 = _5029;\n            }\n            bool _5041;\n            if (_5035)\n            {\n                _5041 = _5007 < 1.0;\n            }\n            else\n            {\n                _5041 = _5035;\n            }\n            if (_5041)\n            {\n                float4 _5066 = fa_screen_tex.read(uint2(clamp(int2(float2(_5003, _5007) * _844.fa_ct_a.zw), int2(0), int2(_844.fa_ct_a.zw) - int2(1))), 0);\n                bool _5069 = _5066.w > 0.5;\n                bool _5085;\n                if (_5069)\n                {\n                    _5085 = abs(_4965 - _5066.x) <= (((0.00200000009499490261077880859375 * _4965) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5085 = _5069;\n                }\n                if (_5085)\n                {\n                    rt_hit = true;\n                    rt_vis = _5066.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5092 = !rt_hit;\n    bool _5099;\n    if (!_5092)\n    {\n        _5099 = _844.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5099 = _5092;\n    }\n    if (_5099)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5108 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _844, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2533, fa_shadow_tex);\n        sun = _5108;\n    }\n    if (rt_hit)\n    {\n        float _5115;\n        if (_844.fa_ct_b.z > 0.5)\n        {\n            _5115 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5115 = rt_vis;\n        }\n        return _5115;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5138 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5141 = _5138.w > 0.5;\n    bool _5151;\n    if (_5141)\n    {\n        _5151 = abs(d - _5138.x) <= tol;\n    }\n    else\n    {\n        _5151 = _5141;\n    }\n    if (_5151)\n    {\n        best = fast::min(best, mod(floor(_5138.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2533)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3368 = int(face.y + 0.5);\n    int _3379 = 32 >> _3368;\n    int _3382 = 32 >> ((want < _3368) ? _3368 : want);\n    int n = _3382;\n    float2 _3394 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3406 = int2(fast::clamp(floor(_3394 * float(_3382)), float2(0.0), float2(float(_3382 - 1))));\n    int2 page = _3406;\n    int _3424 = (((((_3379 * _3379) - (_3382 * _3382)) * 4) / 3) + (_3406.y * _3382)) + _3406.x;\n    int param = int(face.x + 0.5) + (_3424 >> 2);\n    float4 _3434 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3437 = _3424 & 3;\n    float _3441;\n    if (_3437 == 0)\n    {\n        _3441 = _3434.x;\n    }\n    else\n    {\n        float _3449;\n        if (_3437 == 1)\n        {\n            _3449 = _3434.y;\n        }\n        else\n        {\n            float _3457;\n            if (_3437 == 2)\n            {\n                _3457 = _3434.z;\n            }\n            else\n            {\n                _3457 = _3434.w;\n            }\n            _3449 = _3457;\n        }\n        _3441 = _3449;\n    }\n    if (_3441 < 0.5)\n    {\n        return -1;\n    }\n    int _3476 = int(_3441 + 0.5);\n    int _3480 = (_3476 >> 14) & 15;\n    int _3482 = 32 >> _3480;\n    n = _3482;\n    float _3485 = float(_3482);\n    page = int2(fast::clamp(floor(_3394 * _3485), float2(0.0), float2(float(_3482 - 1))));\n    int _3497 = (_3476 & 16383) - 1;\n    int _3502 = int(_2533.fa_vsm_az.w + 0.5);\n    float _3513 = ((2.0 * face.z) * q.z) / (_3485 * 128.0);\n    float _3518;\n    if (biases.y > 0.0)\n    {\n        _3518 = biases.y;\n    }\n    else\n    {\n        _3518 = 1.5 * _3513;\n    }\n    float3 _3532 = q + (dq * _3518);\n    float _3540 = _3532.z;\n    int _3560 = _3497 / _3502;\n    float2 _3570 = float2(float(_3497 - (_3560 * _3502)), float(_3560)) * 136.0;\n    uv = ((_3570 + float2(4.0)) + fast::clamp(((((_3532.xy / float2((2.0 * face.z) * fast::max(_3540, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2533.fa_vsm_atlas.xy;\n    rect = float4((_3570 + float2(0.5)) / _2533.fa_vsm_atlas.xy, (_3570 + float2(135.5)) / _2533.fa_vsm_atlas.xy);\n    float _3600;\n    if (biases.x > 0.0)\n    {\n        _3600 = biases.x;\n    }\n    else\n    {\n        _3600 = 1.5 * _3513;\n    }\n    z = float4(_3540 - (_3600 * (1.0 + (0.5 * biases.z))), _3513, (_3513 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3476 >> 18);\n    return _3480;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2533, texture2d<float> fa_shadow_tex)\n{\n    bool _3634 = _844.fa_pbr.z < 0.5;\n    bool _3641;\n    if (!_3634)\n    {\n        _3641 = _2533.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3641 = _3634;\n    }\n    if (_3641)\n    {\n        return 1.0;\n    }\n    int param = (int(_2533.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3654 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3655 = _3654.x;\n    if (_3655 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3664 = int(_3655 + 0.5);\n    int param_1 = _3664;\n    float4 _3668 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3664 + 1;\n    float4 _3673 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3676 = _3668.y;\n    if (_3676 > 0.0)\n    {\n        float _3693 = 1.0 - smoothstep(0.75 * _3676, _3676, length(world - _2533.fa_shadow_eye.xyz));\n        fade = _3693;\n        if (_3693 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3701 = _3668.x;\n    bool _3702 = _3701 > 2.5;\n    int face = 0;\n    bool _3706 = _3701 > 3.5;\n    bool _3718;\n    if (!_3706)\n    {\n        bool _3711 = !_3702;\n        bool _3717;\n        if (_3711)\n        {\n            _3717 = _3701 > 1.5;\n        }\n        else\n        {\n            _3717 = _3711;\n        }\n        _3718 = _3717;\n    }\n    else\n    {\n        _3718 = _3706;\n    }\n    if (_3718)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3732 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3738 = sqrt(1.0 - (_3732 * _3732));\n    int _3743 = int(_3668.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3702)\n    {\n        int param_4 = _3664 + 2;\n        float4 _3762 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3664 + 3) + face;\n        float4 _3769 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3769.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3780 = world - lpos;\n        float3 axis;\n        if (_3706)\n        {\n            int param_6 = face;\n            float3 param_7 = _3780;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3738;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3664 + 4;\n            float3 _3810 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3664 + 5;\n            float3 _3816 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3664 + 6;\n            float3 _3822 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3780, _3810), dot(_3780, _3816), dot(_3780, _3822));\n            float3 _3842 = float3(dot(n, _3810), dot(n, _3816), dot(n, _3822));\n            axis = _3842;\n            dq = _3842 * _3738;\n        }\n        planes = _3762.xy;\n        bool _3852 = q.z < _3762.x;\n        bool _3861;\n        if (!_3852)\n        {\n            _3861 = q.z > planes.y;\n        }\n        else\n        {\n            _3861 = _3852;\n        }\n        bool _3874;\n        if (!_3861)\n        {\n            _3874 = abs(q.x) > (_3762.w * q.z);\n        }\n        else\n        {\n            _3874 = _3861;\n        }\n        bool _3887;\n        if (!_3874)\n        {\n            _3887 = abs(q.y) > (_3762.w * q.z);\n        }\n        else\n        {\n            _3887 = _3874;\n        }\n        if (_3887)\n        {\n            return 1.0;\n        }\n        float _3894 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3673.xy, fast::min(sqrt(1.0 - (_3894 * _3894)) / fast::max(abs(dot(n, _3780)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3769.xy, _3762.w, 0.0);\n        int _3967 = clamp(int(floor(log2(fast::max(fast::max((_2533.fa_vsm_sel.x * dot(world - _2533.fa_shadow_eye.xyz, _2533.fa_shadow_fwd.xyz)) + _2533.fa_vsm_sel.y, 0.0) / fast::max(_3762.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3673.z)), int(_3769.z + 0.5), 5);\n        own = _3967;\n        bool _3972 = (_3743 == 2) && (_3967 < 5);\n        wide = _3972;\n        tries = _3972 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3981 = (_3664 + 2) + (face * 6);\n        int param_15 = _3981;\n        int param_16 = _3981 + 1;\n        int param_17 = _3981 + 3;\n        float4 _3995 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3981 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3981 + 5;\n        float4 _4004 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4016 = _4004.x * fast::max(dot(_3995, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4033 = fast::clamp(dot(n, _3995.xyz), -1.0, 1.0);\n        float _4052 = fast::min(sqrt(1.0 - (_4033 * _4033)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3995, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4055 = _3673.y;\n        float _4057;\n        if (_4055 > 0.0)\n        {\n            _4057 = _4055;\n        }\n        else\n        {\n            _4057 = 1.5 * _4016;\n        }\n        float4 _4077 = float4(world + (n * (_4057 * _3738)), 1.0);\n        float _4081 = dot(_3995, _4077);\n        if (_4081 < _4004.y)\n        {\n            return 1.0;\n        }\n        float2 _4098 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4077), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4077)) / float2(_4081);\n        uv = _4098;\n        bool _4103 = _4098.x < rect.x;\n        bool _4112;\n        if (!_4103)\n        {\n            _4112 = uv.x > rect.z;\n        }\n        else\n        {\n            _4112 = _4103;\n        }\n        bool _4121;\n        if (!_4112)\n        {\n            _4121 = uv.y < rect.y;\n        }\n        else\n        {\n            _4121 = _4112;\n        }\n        bool _4130;\n        if (!_4121)\n        {\n            _4130 = uv.y > rect.w;\n        }\n        else\n        {\n            _4130 = _4121;\n        }\n        if (_4130)\n        {\n            return 1.0;\n        }\n        float _4136 = _3673.x;\n        float _4138;\n        if (_4136 > 0.0)\n        {\n            _4138 = _4136;\n        }\n        else\n        {\n            _4138 = 1.5 * _4016;\n        }\n        z = float4(_4081 - (_4138 * (1.0 + (0.5 * _4052))), _4016, (_4016 * fast::min(_4052, 3.0)) * 0.5, 0.0);\n        planes = _4004.yz;\n    }\n    float s = -1.0;\n    int _4178;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4210;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3702)\n        {\n            if (wide)\n            {\n                _4178 = min((own + 2), 5);\n            }\n            else\n            {\n                _4178 = own;\n            }\n            int param_20 = _4178;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4199 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2533);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4199;\n            if (_4199 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4210 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4210 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3743;\n        float param_37 = _3668.w;\n        float param_38 = _4210;\n        float _4253 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _844, fa_shadow_smp, gl_FragCoord, _2533, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4253 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4253;\n        if (_3702)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4273;\n    if (s < 0.0)\n    {\n        _4273 = 1.0;\n    }\n    else\n    {\n        _4273 = mix(1.0, s, fade);\n    }\n    return _4273;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2533, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5171 = _844.fa_ct_b.w > 0.5;\n    bool _5177;\n    if (_5171)\n    {\n        _5177 = _844.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5177 = _5171;\n    }\n    bool _5183;\n    if (_5177)\n    {\n        _5183 = _2533.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5183 = _5177;\n    }\n    if (_5183)\n    {\n        int param = (int(_2533.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5195 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5196 = _5195.z;\n        if (_5196 > 0.5)\n        {\n            traced = true;\n            float _5209 = dot(_844.fa_ct_fwd.xyz, world) + _844.fa_ct_fwd.w;\n            float _5215 = ((0.00200000009499490261077880859375 * _5209) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5221 = float4(world, 1.0);\n            float _5226 = dot(_844.fa_ct_vpw, _5221);\n            if (_5226 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5243 = float2(dot(_844.fa_ct_vpx, _5221), dot(_844.fa_ct_vpy, _5221)) / float2(_5226);\n                float _5248 = (_5243.x * 0.5) + 0.5;\n                float _5252;\n                if (_844.fa_ct_a.y > 0.5)\n                {\n                    _5252 = (_5243.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5252 = 0.5 - (_5243.y * 0.5);\n                }\n                bool _5268 = _5248 >= 0.0;\n                bool _5274;\n                if (_5268)\n                {\n                    _5274 = _5248 < 1.0;\n                }\n                else\n                {\n                    _5274 = _5268;\n                }\n                bool _5280;\n                if (_5274)\n                {\n                    _5280 = _5252 >= 0.0;\n                }\n                else\n                {\n                    _5280 = _5274;\n                }\n                bool _5286;\n                if (_5280)\n                {\n                    _5286 = _5252 < 1.0;\n                }\n                else\n                {\n                    _5286 = _5280;\n                }\n                if (_5286)\n                {\n                    int2 _5293 = int2(_844.fa_ct_a.zw);\n                    int2 _5304 = clamp(int2(float2(_5248, _5252) * _844.fa_ct_a.zw), int2(0), _5293 - int2(1));\n                    float _5308;\n                    if (_5196 < 1.5)\n                    {\n                        _5308 = 1.0;\n                    }\n                    else\n                    {\n                        _5308 = (_5196 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5323 = fa_screen_tex.read(uint2(_5304), 0);\n                    bool _5326 = _5323.w > 0.5;\n                    bool _5336;\n                    if (_5326)\n                    {\n                        _5336 = abs(_5209 - _5323.x) <= _5215;\n                    }\n                    else\n                    {\n                        _5336 = _5326;\n                    }\n                    if (_5336)\n                    {\n                        best = mod(floor(_5323.z / _5308), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5304 + int2(-1);\n                        int2 param_2 = _5293;\n                        float param_3 = _5209;\n                        float param_4 = _5215;\n                        float param_5 = _5308;\n                        float param_6 = best;\n                        float _5361 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5361;\n                        int2 param_7 = _5304 + int2(0, -1);\n                        int2 param_8 = _5293;\n                        float param_9 = _5209;\n                        float param_10 = _5215;\n                        float param_11 = _5308;\n                        float param_12 = _5361;\n                        float _5376 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5376;\n                        int2 param_13 = _5304 + int2(1, -1);\n                        int2 param_14 = _5293;\n                        float param_15 = _5209;\n                        float param_16 = _5215;\n                        float param_17 = _5308;\n                        float param_18 = _5376;\n                        float _5391 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5391;\n                        int2 param_19 = _5304 + int2(-1, 0);\n                        int2 param_20 = _5293;\n                        float param_21 = _5209;\n                        float param_22 = _5215;\n                        float param_23 = _5308;\n                        float param_24 = _5391;\n                        float _5406 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5406;\n                        int2 param_25 = _5304 + int2(1, 0);\n                        int2 param_26 = _5293;\n                        float param_27 = _5209;\n                        float param_28 = _5215;\n                        float param_29 = _5308;\n                        float param_30 = _5406;\n                        float _5421 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5421;\n                        int2 param_31 = _5304 + int2(-1, 1);\n                        int2 param_32 = _5293;\n                        float param_33 = _5209;\n                        float param_34 = _5215;\n                        float param_35 = _5308;\n                        float param_36 = _5421;\n                        float _5436 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5436;\n                        int2 param_37 = _5304 + int2(0, 1);\n                        int2 param_38 = _5293;\n                        float param_39 = _5209;\n                        float param_40 = _5215;\n                        float param_41 = _5308;\n                        float param_42 = _5436;\n                        float _5451 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5451;\n                        int2 param_43 = _5304 + int2(1);\n                        int2 param_44 = _5293;\n                        float param_45 = _5209;\n                        float param_46 = _5215;\n                        float param_47 = _5308;\n                        float param_48 = _5451;\n                        float _5466 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5466;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5469 = !traced;\n    bool _5476;\n    if (!_5469)\n    {\n        _5476 = _844.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5476 = _5469;\n    }\n    if (_5476)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5489 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _844, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2533, fa_shadow_tex);\n        m = _5489;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2533, texture2d<float> fa_screen_tex)\n{\n    bool _7621 = _844.fa_ct_a.x < 0.5;\n    bool _7628;\n    if (!_7621)\n    {\n        _7628 = _2533.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7628 = _7621;\n    }\n    if (_7628)\n    {\n        return 1.0;\n    }\n    int param = (int(_2533.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7641 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7642 = _7641.y;\n    float len = _7642;\n    if (_7642 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7652 = _844.fa_stereo_px.x > 0.0;\n    bool _7660;\n    if (_7652)\n    {\n        _7660 = gl_FragCoord.x >= _844.fa_stereo_px.x;\n    }\n    else\n    {\n        _7660 = _7652;\n    }\n    float4 _7661;\n    if (_7660)\n    {\n        _7661 = _844.fa_camera_pos_r;\n    }\n    else\n    {\n        _7661 = _844.fa_camera_pos;\n    }\n    float _7672 = length(world - _7661.xyz);\n    float _7681 = 1.0 - smoothstep(0.5 * _844.fa_ct_b.x, _844.fa_ct_b.x, _7672);\n    if (_7681 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7687 = len;\n    float _7690 = fast::min(_7687, 0.89999997615814208984375 * dist);\n    len = _7690;\n    float _7695 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7672);\n    float _7700 = _7695 + (0.5 * _7690);\n    float3 _7706 = world + (gn * _7695);\n    float _7708 = fa_shadow_noise(_844, gl_FragCoord);\n    float occ = 0.0;\n    float _7769;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7723 = (float(k) + _7708) * 0.083333335816860198974609375;\n        float3 _7731 = _7706 + (l * (_7723 * len));\n        float4 _7737 = float4(_7731, 1.0);\n        float _7742 = dot(_844.fa_ct_vpw, _7737);\n        if (_7742 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7760 = float2(dot(_844.fa_ct_vpx, _7737), dot(_844.fa_ct_vpy, _7737)) / float2(_7742);\n        float _7764 = _7760.x * 0.5;\n        float _7765 = _7764 + 0.5;\n        if (_844.fa_ct_a.y > 0.5)\n        {\n            _7769 = (_7760.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7769 = 0.5 - (_7760.y * 0.5);\n        }\n        bool _7785 = _7765 < 0.0;\n        bool _7792;\n        if (!_7785)\n        {\n            _7792 = _7765 >= 1.0;\n        }\n        else\n        {\n            _7792 = _7785;\n        }\n        bool _7799;\n        if (!_7792)\n        {\n            _7799 = _7769 < 0.0;\n        }\n        else\n        {\n            _7799 = _7792;\n        }\n        bool _7806;\n        if (!_7799)\n        {\n            _7806 = _7769 >= 1.0;\n        }\n        else\n        {\n            _7806 = _7799;\n        }\n        if (_7806)\n        {\n            break;\n        }\n        float4 _7830 = fa_screen_tex.read(uint2(clamp(int2(float2(_7765, _7769) * _844.fa_ct_a.zw), int2(0), int2(_844.fa_ct_a.zw) - int2(1))), 0);\n        if (_7830.w < 0.5)\n        {\n            continue;\n        }\n        float _7848 = (dot(_844.fa_ct_fwd.xyz, _7731) + _844.fa_ct_fwd.w) - _7830.x;\n        if ((_7848 > _7695) && (_7848 < _7700))\n        {\n            occ = fast::max(occ, (1.0 - (_7723 * _7723)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7765, 0.5 - _7764), fast::min(_7769, 1.0 - _7769))));\n        }\n    }\n    return 1.0 - (occ * _7681);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2533, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8544 = fa_baked_keep(param, _844, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8544 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _844, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8570 = fa_light_sample_n(param_2, param_3, param_4, _844, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _13089 = _8570.color;\n    float _13090 = _8570.attenuation;\n    float _13091 = _8570.shadow;\n    bool _8574 = shadow_always || fa_light_is_area;\n    bool _8581;\n    if (!_8574)\n    {\n        _8581 = _2533.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8581 = _8574;\n    }\n    bool _8590;\n    if (!_8581)\n    {\n        _8590 = dot(seen, _8570.direction) > 0.0;\n    }\n    else\n    {\n        _8590 = _8581;\n    }\n    bool _8599;\n    if (!_8590)\n    {\n        _8599 = dot(coat, _8570.direction) > 0.0;\n    }\n    else\n    {\n        _8599 = _8590;\n    }\n    bool _8606;\n    if (_8599)\n    {\n        _8606 = _8570.type == 0;\n    }\n    else\n    {\n        _8606 = _8599;\n    }\n    if (_8606 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8570.direction;\n        float _8617 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _844, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2533, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _13091 = _8617;\n        _13089 *= _8617;\n    }\n    else\n    {\n        bool _8632;\n        if (_8599)\n        {\n            _8632 = _8570.type != 0;\n        }\n        else\n        {\n            _8632 = _8599;\n        }\n        bool _8638;\n        if (_8632)\n        {\n            _8638 = _13090 > 0.0;\n        }\n        else\n        {\n            _8638 = _8632;\n        }\n        if (_8638)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _844);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8570.direction;\n            float _8657 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _844, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2533, fa_shadow_tex, fa_screen_tex);\n            _13091 = _8657;\n            _13089 *= _8657;\n        }\n    }\n    bool _8671;\n    if (_8599)\n    {\n        _8671 = _844.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8671 = _8599;\n    }\n    bool _8677;\n    if (_8671)\n    {\n        _8677 = _13090 > 0.0;\n    }\n    else\n    {\n        _8677 = _8671;\n    }\n    if (_8677)\n    {\n        float _8684;\n        if (_8570.type == 0)\n        {\n            _8684 = 1000000000.0;\n        }\n        else\n        {\n            _8684 = _8570._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8570.direction;\n        float param_18 = _8684;\n        float _8702 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _844, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2533, fa_screen_tex);\n        _13091 *= _8702;\n        _13089 *= _8702;\n    }\n    float _8715 = _13090;\n    float _8716 = _8715 * _8544;\n    _13090 = _8716;\n    float3 _8720 = _13089;\n    float3 _8721 = _8720 * _8544;\n    _13089 = _8721;\n    return LightSample{ _8570.direction, _8721, _8716, _13091, _8570._distance, _8570.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8792 = v - (n * dot(v, n));\n    float3 t = _8792;\n    float _8796 = dot(_8792, _8792);\n    float l2 = _8796;\n    if (_8796 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8806;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8806 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8806 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8806;\n        l2 = dot(_8806, _8806);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9193;\n    if ((j == 0) || (j == 7))\n    {\n        _9193 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9203;\n        if ((j == 3) || (j == 4))\n        {\n            _9203 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9203 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9193 = _9203;\n    }\n    float _9224;\n    if ((j == 1) || (j == 2))\n    {\n        _9224 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9233;\n        if ((j == 5) || (j == 6))\n        {\n            _9233 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9233 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9224 = _9233;\n    }\n    return (pc + (ex * _9193)) + (ey * _9224);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8841 = dot(a, a);\n    float _8845 = dot(b, b);\n    if ((_8841 < 1.0000000195414813782625560981111e-24) || (_8845 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8859 = a * rsqrt(_8841);\n    float3 _8864 = b * rsqrt(_8845);\n    float _8868 = dot(_8859, _8864);\n    float _8871 = abs(_8868);\n    float g = (((((((((((0.0416471660137176513671875 * _8871) - 0.1924748718738555908203125) * _8871) + 0.4179156124591827392578125) * _8871) - 0.616057217121124267578125) * _8871) + 0.777722418308258056640625) * _8871) - 0.999542415142059326171875) * _8871) + 1.570791721343994140625;\n    if (_8868 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8868 * _8868), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8859, _8864) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8928 = a.z > 0.0;\n    bool _8932 = b.z > 0.0;\n    if (_8928 && _8932)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8928 != _8932)\n        {\n            float3 _8967 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8967.z = 0.0;\n            if (_8928)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8967;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8967;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _8967;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8967;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9016 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9042 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9068 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9094 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9016;\n    float3 param_1 = _9042;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9042;\n    float3 param_7 = _9068;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9068;\n    float3 param_13 = _9094;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9094;\n    float3 param_19 = _9016;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9262 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9280;\n    for (int k = 0; k < (2 * _9262); k++)\n    {\n        bool _9277 = k >= _9262;\n        if (_9277)\n        {\n            _9280 = k - _9262;\n        }\n        else\n        {\n            _9280 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9262 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9326 = 2 * _9280;\n            int param_4 = _9326 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9326 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9326 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9277));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9374 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9277)\n        {\n            float2 _13415 = sum;\n            _13415.y = _13415.y + _9374;\n            sum = _13415;\n        }\n        else\n        {\n            float2 _13418 = sum;\n            _13418.x = _13418.x + _9374;\n            sum = _13418;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9398 = fa_light_base(param, _844);\n    int param_1 = _9398;\n    int param_2 = _9398 + 1;\n    int param_3 = _9398 + 2;\n    int param_4 = _9398 + 4;\n    float4 _9420 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9398 + 5;\n    float4 _9425 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9398 + 6;\n    float4 _9430 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9431 = _9430.w;\n    float3 _9436 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9438 = _9431 < 1.5;\n    bool _9445;\n    if (_9438)\n    {\n        _9445 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9436) >= 0.0;\n    }\n    else\n    {\n        _9445 = _9438;\n    }\n    if (_9445)\n    {\n        return float3(0.0);\n    }\n    bool _9454 = (_9431 > 0.5) && _9438;\n    float _9458 = _9454 ? 1.0539000034332275390625 : 1.0;\n    float3 _9461 = _9420.xyz;\n    float _9463 = _9420.w;\n    float3 _9469 = _9425.xyz;\n    float _9471 = _9425.w;\n    float3 up = _9469 * (_9471 * _9458);\n    float _9477;\n    if (_9454)\n    {\n        _9477 = (3.1415927410125732421875 * _9463) * _9463;\n    }\n    else\n    {\n        _9477 = (4.0 * _9463) * _9471;\n    }\n    if (_9431 > 1.5)\n    {\n        float3 _9503 = cross(_9461, -_9436);\n        float3 perp = _9503;\n        float _9507 = dot(_9503, _9503);\n        float3 _9510;\n        if (_9507 > 1.0000000133514319600180897396058e-10)\n        {\n            _9510 = perp * rsqrt(_9507);\n        }\n        else\n        {\n            _9510 = _9469;\n        }\n        perp = _9510;\n        up = _9510 * _9471;\n    }\n    float _9531 = fast::max(_9477, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9541 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9541;\n    float3 param_10 = n;\n    float3 param_11 = _9436;\n    float3 param_12 = _9541;\n    float3 param_13 = n;\n    float3 param_14 = _9461 * (_9463 * _9458);\n    float3 param_15 = _9541;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9572 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9572;\n    float2 param_21 = _9572 + float2(64.0, 0.0);\n    float4 _9582 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9431;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9594 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9594.x) + (((f0 * _9582.x) + ((float3(f90) - f0) * _9582.y)) * _9594.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9436, _9436)) + _9531) / _9531) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _844) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7232 = 1.0 / alpha;\n    return ((2.0 + _7232) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7232)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7267 = fast::max(dot(L.nc, l), 0.0);\n    float _7273 = fast::max(dot(L.nc, h), 0.0);\n    float _7282 = ((_7273 * _7273) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7282) * _7282)) * (0.5 / fast::max(mix((2.0 * _7267) * L.coat_ndv, _7267 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7267)) * _7267;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _844, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9631;\n    if (bool(L.sheen_on))\n    {\n        _9631 = L.sheen_scale;\n    }\n    else\n    {\n        _9631 = 1.0;\n    }\n    float3 result = base * (L.keep * _9631);\n    float3 _9644 = fast::normalize(l + v);\n    int param = li;\n    float3 _9655 = fa_light_rgb(param, _844, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9664 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9644), 0.0);\n        float param_3 = _9664;\n        float param_4 = ndv;\n        result += ((L.sheen * _9655) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9664)) * _9664) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9644;\n        float param_8 = fast::max(dot(v, _9644), 0.0);\n        result += (_9655 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7135 = tdh / at;\n    float _7139 = bdh / ab;\n    float _7151 = ((_7135 * _7135) + (_7139 * _7139)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7151) * _7151);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7335 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7339 = fast::max(_7335 * 0.25, 1.0);\n    float _7361 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7365 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7361) * powr(sqrt(fast::max(1.0 - (_7361 * _7361), 0.0)), _7335)) * (_7335 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7365) * powr(sqrt(fast::max(1.0 - (_7365 * _7365), 0.0)), _7339)) * (_7339 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7412 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7425 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7491 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7491) * _7491);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7425 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7412);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7425;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7425 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7412, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7412));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6399 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6402 = _6399.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6402 * _6402, exp2((-9.27999973297119140625) * ndv)) * _6402) + _6399.y)) + _6399.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5834 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5841 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5848 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5854 = dot(bx.xyz, d);\n    float _5858 = dot(by.xyz, d);\n    float _5862 = dot(bz.xyz, d);\n    float _5868;\n    if (_5854 > 9.9999999747524270787835121154785e-07)\n    {\n        _5868 = (1.0 - _5834) / _5854;\n    }\n    else\n    {\n        float _5882;\n        if (_5854 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5882 = ((-1.0) - _5834) / _5854;\n        }\n        else\n        {\n            _5882 = 1000000015047466219876688855040.0;\n        }\n        _5868 = _5882;\n    }\n    float tx = _5868;\n    float _5899;\n    if (_5858 > 9.9999999747524270787835121154785e-07)\n    {\n        _5899 = (1.0 - _5841) / _5858;\n    }\n    else\n    {\n        float _5912;\n        if (_5858 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5912 = ((-1.0) - _5841) / _5858;\n        }\n        else\n        {\n            _5912 = 1000000015047466219876688855040.0;\n        }\n        _5899 = _5912;\n    }\n    float ty = _5899;\n    float _5928;\n    if (_5862 > 9.9999999747524270787835121154785e-07)\n    {\n        _5928 = (1.0 - _5848) / _5862;\n    }\n    else\n    {\n        float _5941;\n        if (_5862 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5941 = ((-1.0) - _5848) / _5862;\n        }\n        else\n        {\n            _5941 = 1000000015047466219876688855040.0;\n        }\n        _5928 = _5941;\n    }\n    float _5953 = tx;\n    float _5956 = (_5953 > 0.0) ? _5953 : 1000000015047466219876688855040.0;\n    tx = _5956;\n    float _5957 = ty;\n    float _5960 = (_5957 > 0.0) ? _5957 : 1000000015047466219876688855040.0;\n    ty = _5960;\n    float _5970 = fast::min(_5956, fast::min(_5960, (_5928 > 0.0) ? _5928 : 1000000015047466219876688855040.0));\n    if (_5970 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _5986 = (fa_world_pos + (d * _5970)) - posw.xyz;\n    float3 _5991;\n    if (dot(_5986, _5986) > 1.0000000133514319600180897396058e-10)\n    {\n        _5991 = fast::normalize(_5986);\n    }\n    else\n    {\n        _5991 = d;\n    }\n    return _5991;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5667;\n    if (lv == 0)\n    {\n        _5667 = 0.0;\n    }\n    else\n    {\n        _5667 = res + 2.0;\n    }\n    float _5677;\n    if (lv == 0)\n    {\n        _5677 = 0.0;\n    }\n    else\n    {\n        _5677 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5667, _5677)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5723;\n    if (res > 64.5)\n    {\n        _5723 = 5.0;\n    }\n    else\n    {\n        _5723 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5738 = fast::clamp(rough, 0.0, 1.0) * (_5723 - 1.0);\n    int _5745 = int(fast::min(floor(_5738), _5723 - 2.0));\n    float _5750 = _5738 - float(_5745);\n    float3 param = d;\n    float2 _5754 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5745;\n    float2 param_4 = _5754;\n    float3 _5764 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5750 < 0.00200000009499490261077880859375)\n    {\n        return _5764;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5745 + 1;\n    float2 param_8 = _5754;\n    return mix(_5764, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5750));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _844, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6017 = (1.0 - _844.fa_rpa_tile.w) - _844.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6021 = _6017 > 0.0005000000237487256526947021484375;\n    bool _6027;\n    if (_6021)\n    {\n        _6027 = _844.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6027 = _6021;\n    }\n    if (_6027)\n    {\n        float _6033 = rough * rough;\n        float _6062 = 0.60000002384185791015625 * _6033;\n        outc = mix(mix(_844.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_844.fa_env_horizon.xyz, _844.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6033)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6062, 0.0500000007450580596923828125 + _6062, d.y))), ((_844.fa_env_sky.xyz + _844.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6033 * 0.60000002384185791015625)) * _6017;\n    }\n    float4 _6126;\n    float4 _6147;\n    float4 _6161;\n    float4 _6175;\n    float4 _6189;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _844.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6017;\n        bool _6116;\n        if (_6021)\n        {\n            _6116 = _844.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6116 = _6021;\n        }\n        bool run = _6116;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6126 = _844.fa_rpa_tile;\n            }\n            else\n            {\n                _6126 = _844.fa_rpb_tile;\n            }\n            origin = _6126.xy;\n            res = _6126.z;\n            wgt = _6126.w;\n            run = _6126.w > 0.0;\n            if (t == 1)\n            {\n                _6147 = _844.fa_rpa_pos;\n            }\n            else\n            {\n                _6147 = _844.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6161 = _844.fa_rpa_bx;\n            }\n            else\n            {\n                _6161 = _844.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6175 = _844.fa_rpa_by;\n            }\n            else\n            {\n                _6175 = _844.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6189 = _844.fa_rpa_bz;\n            }\n            else\n            {\n                _6189 = _844.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6147;\n                float4 param_2 = _6161;\n                float4 param_3 = _6175;\n                float4 param_4 = _6189;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_844);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _844, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _6955 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6955, _6955) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_6955), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _6983;\n            if (L.aniso >= 0.0)\n            {\n                _6983 = L.b;\n            }\n            else\n            {\n                _6983 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_6983, v), _6983), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7014 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7014.x) + (float3(L.f90) * _7014.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7084 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7084.x) + _7084.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _844, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _844)\n{\n    return fast::max(floor(_844.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _844)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _844).y;\n    }\n    return float2(_844.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _844, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _7951 = fa_xm_size(param, _844);\n    int param_1 = k;\n    float2 _7955 = fa_xm_origin(param_1, _844);\n    float2 _7961 = (uv * _7951) - float2(0.5);\n    float2 _7964 = fract(_7961);\n    float2 _7967 = floor(_7961);\n    float2 param_2 = _7951;\n    float2 param_3 = _7955;\n    float2 param_4 = _7967;\n    float2 param_5 = _7951;\n    float2 param_6 = _7955;\n    float2 param_7 = _7967 + float2(1.0, 0.0);\n    float2 param_8 = _7951;\n    float2 param_9 = _7955;\n    float2 param_10 = _7967 + float2(0.0, 1.0);\n    float2 param_11 = _7951;\n    float2 param_12 = _7955;\n    float2 param_13 = _7967 + float2(1.0);\n    float3 _8009 = float3(_7964.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8009), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8009), float3(_7964.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _844, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8028 = fast::max(_844.fa_tr_b.w - 1.0, 0.0);\n    float _8032 = fast::clamp(lod, 0.0, _8028);\n    int _8036 = int(floor(_8032));\n    int param = _8036;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _844, fa_shadow_smp, fa_screen_tex);\n    float _8046 = float(_8036);\n    float _8047 = _8032 - _8046;\n    bool _8049 = _8047 > 0.001000000047497451305389404296875;\n    bool _8056;\n    if (_8049)\n    {\n        _8056 = _8046 < _8028;\n    }\n    else\n    {\n        _8056 = _8049;\n    }\n    if (_8056)\n    {\n        int param_2 = _8036 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _844, fa_shadow_smp, fa_screen_tex), float3(_8047));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _844, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8082 = fa_env_brdf(param, param_1);\n    float3 _8106 = ((float3(1.0) - fast::clamp((f0 * _8082.x) + (float3(f90) * _8082.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8106;\n    float _8112 = fast::max(s.thickness, 0.0);\n    bool _8117 = _8112 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8117)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8112);\n    }\n    bool _8142 = _844.fa_tr_a.w > 1.5;\n    bool _8148;\n    if (_8142)\n    {\n        _8148 = _844.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8148 = _8142;\n    }\n    bool _8155;\n    if (!_8148)\n    {\n        _8155 = _844.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8155 = _8148;\n    }\n    if (_8155)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8170 = float4(fa_world_pos, 1.0);\n    float _8175 = dot(_844.fa_ct_vpw, _8170);\n    float2 uv0 = float2(0.5);\n    if (_8175 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8193 = float2(dot(_844.fa_ct_vpx, _8170), dot(_844.fa_ct_vpy, _8170)) / float2(_8175);\n        float _8201;\n        if (_844.fa_ct_a.y > 0.5)\n        {\n            _8201 = (_8193.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8201 = 0.5 - (_8193.y * 0.5);\n        }\n        uv0 = float2((_8193.x * 0.5) + 0.5, _8201);\n    }\n    if (_844.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8222 = fa_xm_size(param_2, _844);\n        float2 _8230 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8222);\n        if (fa_screen_tex.read(uint2(int2(_8230)), 0).w > 0.5)\n        {\n            int _8250 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8273 = abs(dx) > _8250;\n                    bool _8281;\n                    if (!_8273)\n                    {\n                        _8281 = abs(dy) > _8250;\n                    }\n                    else\n                    {\n                        _8281 = _8273;\n                    }\n                    if (_8281)\n                    {\n                        continue;\n                    }\n                    float4 _8302 = fa_screen_tex.read(uint2(int2(fast::clamp(_8230 + float2(float(dx), float(dy)), float2(0.0), _8222 - float2(1.0)))), 0);\n                    if (_8302.w > 0.5)\n                    {\n                        acc += _8302.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8106 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8117)\n    {\n        float4 _8350 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8112), 1.0);\n        float _8355 = dot(_844.fa_ct_vpw, _8350);\n        uv = float2(0.5);\n        if (_8355 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8372 = float2(dot(_844.fa_ct_vpx, _8350), dot(_844.fa_ct_vpy, _8350)) / float2(_8355);\n            float _8380;\n            if (_844.fa_ct_a.y > 0.5)\n            {\n                _8380 = (_8372.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8380 = 0.5 - (_8372.y * 0.5);\n            }\n            uv = float2((_8372.x * 0.5) + 0.5, _8380);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_844.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _844, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2533)\n{\n    if (_2533.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2533.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4817 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4820;\n            if (_4817 == 0)\n            {\n                _4820 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4828;\n                if (_4817 == 1)\n                {\n                    _4828 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4836;\n                    if (_4817 == 2)\n                    {\n                        _4836 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4844;\n                        if (_4817 == 3)\n                        {\n                            _4844 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4844 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4817 == 4));\n                        }\n                        _4836 = _4844;\n                    }\n                    _4828 = _4836;\n                }\n                _4820 = _4828;\n            }\n            paint = mix(_4820, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4876 = int(_2533.fa_shadow_cfg.x + 0.5);\n    float _4886 = dot(world - _2533.fa_shadow_eye.xyz, _2533.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4889 = _4876 > 0;\n    bool _4898;\n    if (_4889)\n    {\n        int param = _4876 - 1;\n        _4898 = _4886 <= fa_shadow_split_at(param, _2533);\n    }\n    else\n    {\n        _4898 = _4889;\n    }\n    if (_4898)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4902 = _4876 > 1;\n        bool _4909;\n        if (_4902)\n        {\n            _4909 = _4886 > _2533.fa_shadow_split.x;\n        }\n        else\n        {\n            _4909 = _4902;\n        }\n        if (_4909)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4913 = _4876 > 2;\n        bool _4920;\n        if (_4913)\n        {\n            _4920 = _4886 > _2533.fa_shadow_split.y;\n        }\n        else\n        {\n            _4920 = _4913;\n        }\n        if (_4920)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4924 = _4876 > 3;\n        bool _4931;\n        if (_4924)\n        {\n            _4931 = _4886 > _2533.fa_shadow_split.z;\n        }\n        else\n        {\n            _4931 = _4924;\n        }\n        if (_4931)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _9801 = int2(frag) & int2(3);\n    int _9804 = _9801.x;\n    int _9807 = _9801.y;\n    int _9808 = _9807 & 1;\n    int _9821 = _9807 >> 1;\n    return (float((4 * ((2 * ((_9804 & 1) ^ _9808)) + _9808)) + ((2 * ((_9804 >> 1) ^ _9821)) + _9821)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _844, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _9844 = _844.fa_retro.z > 0.5;\n    if (_9844)\n    {\n        float3 param = c;\n        float3 _9849 = fa_linear_to_srgb(param);\n        c = _9849;\n    }\n    float _9854 = exp2(_844.fa_retro.x) - 1.0;\n    float _9859;\n    if (_844.fa_retro.y > 0.5)\n    {\n        float _9869;\n        if (gl_FragCoord.x >= _844.fa_stereo_px.x)\n        {\n            _9869 = _844.fa_stereo_px.x;\n        }\n        else\n        {\n            _9869 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9869, 0.0);\n        _9859 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9859 = 0.5;\n    }\n    c = floor((c * _9854) + float3(_9859)) / float3(_9854);\n    if (_9844)\n    {\n        float3 param_2 = c;\n        float3 _9899 = fa_srgb_to_linear(param_2);\n        c = _9899;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _844 [[buffer(1)]], constant fa_shadows& _2533 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> height [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler height_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _12610 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _12610 = -_12610;\n    }\n    float2 param = in.fa_uv;\n    float2 _11713 = fa_retro_uv(param, _844, gl_FragCoord);\n    bool _11720 = _844.fa_stereo_px.x > 0.0;\n    bool _11728;\n    if (_11720)\n    {\n        _11728 = gl_FragCoord.x >= _844.fa_stereo_px.x;\n    }\n    else\n    {\n        _11728 = _11720;\n    }\n    float4 _11729;\n    if (_11728)\n    {\n        _11729 = _844.fa_camera_pos_r;\n    }\n    else\n    {\n        _11729 = _844.fa_camera_pos;\n    }\n    float3 _11741 = fast::normalize(_11729.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _844, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _12610, in.fa_world_tangent, _11713, in.fa_vertex_color, _11741, short(gl_FrontFacing) };\n    Surface _11749 = fa_standard_surface(param_2, _844, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _12641 = _11749.albedo;\n    float _12642 = _11749.alpha;\n    float3 _12643 = _11749.normal;\n    float _12644 = _11749.metallic;\n    float _12645 = _11749.roughness;\n    float _12646 = _11749.occlusion;\n    float3 _12647 = _11749.emission;\n    float _12648 = _11749.clearcoat;\n    float _12649 = _11749.clearcoat_roughness;\n    float3 _12650 = _11749.sheen_color;\n    float _12651 = _11749.sheen_roughness;\n    float _12652 = _11749.anisotropy;\n    float _12653 = _11749.anisotropy_rotation;\n    float _12654 = _11749.specular;\n    float _12655 = _11749.ior;\n    float3 _12656 = _11749.specular_color;\n    float _12657 = _11749.transmission;\n    float _12658 = _11749.thickness;\n    float3 _12659 = _11749.attenuation_color;\n    float _12660 = _11749.attenuation_distance;\n    float _12661 = _11749.hair;\n    float _12662 = _11749.hair_shift;\n    float _12663 = _11749.hair_secondary_shift;\n    float3 _12664 = _11749.hair_secondary_color;\n    float _12665 = _11749.hair_wrap;\n    float2 _12666 = _11749.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _12610, in.fa_world_tangent, _11713, in.fa_vertex_color, _11741, short(gl_FrontFacing) };\n    Surface param_4 = _11749;\n    surface(param_3, param_4, height, height_smp);\n    _12641 = param_4.albedo;\n    _12642 = param_4.alpha;\n    _12643 = param_4.normal;\n    _12644 = param_4.metallic;\n    _12645 = param_4.roughness;\n    _12646 = param_4.occlusion;\n    _12647 = param_4.emission;\n    _12648 = param_4.clearcoat;\n    _12649 = param_4.clearcoat_roughness;\n    _12650 = param_4.sheen_color;\n    _12651 = param_4.sheen_roughness;\n    _12652 = param_4.anisotropy;\n    _12653 = param_4.anisotropy_rotation;\n    _12654 = param_4.specular;\n    _12655 = param_4.ior;\n    _12656 = param_4.specular_color;\n    _12657 = param_4.transmission;\n    _12658 = param_4.thickness;\n    _12659 = param_4.attenuation_color;\n    _12660 = param_4.attenuation_distance;\n    _12661 = param_4.hair;\n    _12662 = param_4.hair_shift;\n    _12663 = param_4.hair_secondary_shift;\n    _12664 = param_4.hair_secondary_color;\n    _12665 = param_4.hair_wrap;\n    _12666 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _12610;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _844, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _12641 = param_7;\n    _12643 = param_8;\n    if (_844.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666 };\n        float3 param_10 = _12610;\n        fa_apply_weather(param_9, param_10, fa_footprint, _844, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _12641 = param_9.albedo;\n        _12642 = param_9.alpha;\n        _12643 = param_9.normal;\n        _12644 = param_9.metallic;\n        _12645 = param_9.roughness;\n        _12646 = param_9.occlusion;\n        _12647 = param_9.emission;\n        _12648 = param_9.clearcoat;\n        _12649 = param_9.clearcoat_roughness;\n        _12650 = param_9.sheen_color;\n        _12651 = param_9.sheen_roughness;\n        _12652 = param_9.anisotropy;\n        _12653 = param_9.anisotropy_rotation;\n        _12654 = param_9.specular;\n        _12655 = param_9.ior;\n        _12656 = param_9.specular_color;\n        _12657 = param_9.transmission;\n        _12658 = param_9.thickness;\n        _12659 = param_9.attenuation_color;\n        _12660 = param_9.attenuation_distance;\n        _12661 = param_9.hair;\n        _12662 = param_9.hair_shift;\n        _12663 = param_9.hair_secondary_shift;\n        _12664 = param_9.hair_secondary_color;\n        _12665 = param_9.hair_wrap;\n        _12666 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_844.fa_emissive.w > 0.5)\n    {\n        result = _12641;\n    }\n    else\n    {\n        float3 _11801 = fast::normalize(_12643);\n        float _11808 = fast::clamp(_12644, 0.0, 1.0);\n        float _11812 = fast::clamp(_12645, 0.0500000007450580596923828125, 1.0);\n        float _11816 = _11812 * _11812;\n        float _11820 = _11816 * _11816;\n        float _11825 = fast::max(dot(_11801, _11741), 9.9999997473787516355514526367188e-05);\n        float _11831 = 1.0 - _11808;\n        float _11832 = fast::clamp(_12657, 0.0, 1.0) * _11831;\n        float3 _11841 = (_12641 * _11831) * (1.0 - _11832);\n        float3 _11848 = mix(float3(0.039999999105930328369140625), _12641, float3(_11808));\n        float3 f0 = _11848;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _12610, in.fa_world_tangent, _11713, in.fa_vertex_color, _11741, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666 };\n        float3 param_13 = _11801;\n        float3 param_14 = _11741;\n        float param_15 = _11808;\n        float param_16 = _11812;\n        float3 param_17 = _11848;\n        FaLayers _11864 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _11801;\n        float3 lit = (fa_indirect_diffuse(param_18, _844, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _11841) * _12646;\n        if (_11864.on)\n        {\n            lit *= _11864.base_scale;\n        }\n        int _11886 = fa_cl_ndir + fa_cl_local;\n        float3 _11939;\n        float _12010;\n        for (int ln = 0; ln < _11886; ln++)\n        {\n            int param_19 = ln;\n            int _11899 = fa_cl_light(param_19, _844, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _11899;\n            if (fa_baked_keep(param_20, _844, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _12610;\n            bool _11912 = _844.fa_leaf_a.x > 0.0;\n            bool _11919;\n            if (_11912)\n            {\n                int param_21 = _11899;\n                _11919 = fa_light_type(param_21, _844, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _11919 = _11912;\n            }\n            if (_11919)\n            {\n                int param_22 = _11899;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _12610;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24, _844, fa_light_tex, fa_shadow_smp);\n            }\n            bool _11938;\n            if (_11864.on)\n            {\n                _11938 = _11864.coat > 0.0;\n            }\n            else\n            {\n                _11938 = _11864.on;\n            }\n            if (_11938)\n            {\n                _11939 = _11864.nc;\n            }\n            else\n            {\n                _11939 = _11801;\n            }\n            bool _11959;\n            if (!_11912)\n            {\n                _11959 = _11864.on && _11864.hair_on;\n            }\n            else\n            {\n                _11959 = _11912;\n            }\n            int param_25 = _11899;\n            float3 param_26 = in.fa_world_pos;\n            float3 param_27 = sgn;\n            float3 param_28 = _11801;\n            float3 param_29 = _11939;\n            bool param_30 = _11959;\n            LightSample _11974 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _844, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2533, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _11981 = dot(_11801, _11974.direction);\n            float _11982 = fast::max(_11981, 0.0);\n            float _11988 = _11974.attenuation * _11974.shadow;\n            float3 _11993 = fast::normalize(_11974.direction + _11741);\n            float _11998 = fast::max(dot(_11801, _11993), 0.0);\n            float _12003 = fast::max(dot(_11741, _11993), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11864.on)\n                {\n                    _12010 = _11864.f90;\n                }\n                else\n                {\n                    _12010 = 1.0;\n                }\n                int param_31 = _11899;\n                float3 param_32 = in.fa_world_pos;\n                float3 param_33 = _11801;\n                float3 param_34 = _11741;\n                float3 param_35 = _11841;\n                float3 param_36 = f0;\n                float param_37 = _12010;\n                float param_38 = _11812;\n                float param_39 = _11825;\n                float param_40 = _11988;\n                float3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, _844, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_11864.on)\n                {\n                    FaLayers param_41 = _11864;\n                    float3 param_42 = area;\n                    int param_43 = _11899;\n                    float3 param_44 = _11801;\n                    float3 param_45 = _11741;\n                    float3 param_46 = _11974.direction;\n                    float param_47 = _11825;\n                    float param_48 = _11988;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, _844, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11864.on)\n                {\n                    FaLayers param_49 = _11864;\n                    float3 param_50 = _11841;\n                    float3 param_51 = f0;\n                    float3 param_52 = _11801;\n                    float3 param_53 = _11741;\n                    float3 param_54 = _11974.direction;\n                    float3 param_55 = _11993;\n                    float param_56 = _11982;\n                    float param_57 = _11825;\n                    float param_58 = _11998;\n                    float param_59 = _12003;\n                    float param_60 = _11816;\n                    float param_61 = _11820;\n                    int param_62 = _11899;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62, _844, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _11988));\n                }\n                else\n                {\n                    float _12112 = ((_11998 * _11998) * (_11820 - 1.0)) + 1.0;\n                    int param_63 = _11899;\n                    lit += (((_11841 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _12003, 5.0))) * (((_11820 / ((3.1415927410125732421875 * _12112) * _12112)) * (0.5 / fast::max(mix((2.0 * _11982) * _11825, _11982 + _11825, _11816), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11982))) * (fa_light_rgb(param_63, _844, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_11982 * _11988));\n                }\n            }\n            if (_11912 && (!fa_light_is_area))\n            {\n                float _12180 = fast::clamp(-_11981, 0.0, 1.0);\n                if (_12180 > 0.0)\n                {\n                    int param_64 = _11899;\n                    lit += (((_11841 * _844.fa_leaf_b.xyz) * (fa_light_rgb(param_64, _844, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_11988 * _12180) * powr(fast::clamp(dot(_11741, -_11974.direction), 9.9999997473787516355514526367188e-05, 1.0), _844.fa_leaf_a.y)) * _844.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_65 = _11864;\n        float3 param_66 = _11801;\n        float3 param_67 = _11741;\n        float3 param_68 = f0;\n        float param_69 = _11812;\n        float param_70 = _12646;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70, _844, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_11832 > 0.0)\n        {\n            float _12241;\n            if (_11864.on)\n            {\n                _12241 = _11864.f90;\n            }\n            else\n            {\n                _12241 = 1.0;\n            }\n            float _12249;\n            if (_11864.on)\n            {\n                _12249 = _11864.base_scale;\n            }\n            else\n            {\n                _12249 = 1.0;\n            }\n            Surface param_71 = Surface{ _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666 };\n            float3 param_72 = _11801;\n            float3 param_73 = _11741;\n            float param_74 = _11812;\n            float3 param_75 = f0;\n            float param_76 = _12241;\n            float param_77 = _12249;\n            float param_78 = _11832;\n            float param_79 = fa_tr_blend;\n            float3 _12273 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, _844, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_79;\n            lit += _12273;\n        }\n        result = lit;\n    }\n    float3 _12280 = result;\n    float3 _12281 = _12280 + _12647;\n    result = _12281;\n    float3 param_80 = _12281;\n    float3 param_81 = in.fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81, fa_vsm_level, fa_vsm_fresh, _2533);\n    bool _12290 = _844.fa_fog.w > 0.0;\n    bool _12297;\n    if (!_12290)\n    {\n        _12297 = _844.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _12297 = _12290;\n    }\n    if (_12297)\n    {\n        bool _12313;\n        if (_11720)\n        {\n            _12313 = gl_FragCoord.x >= _844.fa_stereo_px.x;\n        }\n        else\n        {\n            _12313 = _11720;\n        }\n        float4 _12314;\n        if (_12313)\n        {\n            _12314 = _844.fa_camera_pos_r;\n        }\n        else\n        {\n            _12314 = _844.fa_camera_pos;\n        }\n        float3 _12324 = in.fa_world_pos - _12314.xyz;\n        float _12330 = dot(_12324, _844.fa_fog_c.xyz);\n        bool _12334 = _844.fa_fog_c.w > 0.5;\n        float _12335;\n        if (_12334)\n        {\n            _12335 = _12330;\n        }\n        else\n        {\n            _12335 = length(_12324);\n        }\n        float _12347 = _12335 - _844.fa_fog_b.x;\n        if (_12347 > 0.0)\n        {\n            float _12356 = _844.fa_fog.w * _12347;\n            float tau = _12356 * _12356;\n            if (_844.fa_fog_b.y > 0.0)\n            {\n                float _12372;\n                if (_12334)\n                {\n                    _12372 = in.fa_world_pos.y - (_844.fa_fog_c.y * _12330);\n                }\n                else\n                {\n                    bool _12392;\n                    if (_11720)\n                    {\n                        _12392 = gl_FragCoord.x >= _844.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12392 = _11720;\n                    }\n                    float4 _12393;\n                    if (_12392)\n                    {\n                        _12393 = _844.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12393 = _844.fa_camera_pos;\n                    }\n                    _12372 = _12393.y;\n                }\n                float _12412 = mix(_12372, in.fa_world_pos.y, fast::clamp(_844.fa_fog_b.x / _12335, 0.0, 1.0));\n                float _12416 = in.fa_world_pos.y - _12412;\n                float _12421 = _12412 - _844.fa_fog_b.z;\n                float _12426 = in.fa_world_pos.y - _844.fa_fog_b.z;\n                bool _12429 = _12421 <= 0.0;\n                bool _12430 = !_12429;\n                bool _12436;\n                if (_12430)\n                {\n                    _12436 = _844.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12436 = _12429;\n                }\n                float _12437;\n                if (_12436)\n                {\n                    _12437 = _844.fa_fog_b.y;\n                }\n                else\n                {\n                    _12437 = _844.fa_fog_b.y * exp(-fast::min(_844.fa_fog_b.w * _12421, 80.0));\n                }\n                bool _12464;\n                if (_12430)\n                {\n                    _12464 = _844.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12464 = _12429;\n                }\n                float _12465;\n                if (_12464)\n                {\n                    _12465 = _844.fa_fog_b.y * _12421;\n                }\n                else\n                {\n                    _12465 = (_844.fa_fog_b.y * (1.0 - exp(-fast::min(_844.fa_fog_b.w * _12421, 80.0)))) / _844.fa_fog_b.w;\n                }\n                bool _12490 = _12426 <= 0.0;\n                bool _12497;\n                if (!_12490)\n                {\n                    _12497 = _844.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12497 = _12490;\n                }\n                float _12498;\n                if (_12497)\n                {\n                    _12498 = _844.fa_fog_b.y * _12426;\n                }\n                else\n                {\n                    _12498 = (_844.fa_fog_b.y * (1.0 - exp(-fast::min(_844.fa_fog_b.w * _12426, 80.0)))) / _844.fa_fog_b.w;\n                }\n                float _12525;\n                if (abs(_12416) < 0.001000000047497451305389404296875)\n                {\n                    _12525 = _12437;\n                }\n                else\n                {\n                    _12525 = (_12498 - _12465) / _12416;\n                }\n                tau += (_12347 * fast::max(_12525, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_844.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_12335 - _844.fa_retro_b.x) / fast::max(_844.fa_retro_b.y - _844.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _844.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12578 = 1.0 - fa_tr_blend;\n        result /= float3(_12578);\n        _12642 *= _12578;\n    }\n    if (_844.fa_retro.x > 0.0)\n    {\n        float3 param_82 = result;\n        float3 _12595 = fa_retro_depth(param_82, _844, gl_FragCoord);\n        result = _12595;\n    }\n    out.fa_frag_color = float4(result, _12642);\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_844",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _387)\n{\n    int _390 = int(_387.fa_skin_info.y);\n    return (_390 == (-2)) ? fa_anim_header : _390;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _387, thread uint& gl_VertexIndex)\n{\n    int _400 = fa_morph_header(fa_anim_header, _387);\n    if (_400 < 0)\n    {\n        return;\n    }\n    int param = _400;\n    float4 _409 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _415 = min(int(_409.x), 64);\n    int _419 = int(_409.y);\n    int _424 = max(int(_409.z), 1);\n    int _428 = int(_409.w);\n    int _431 = _428 & 1;\n    int _432 = 1 + _431;\n    int _436 = _432 + ((_428 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _419)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _475;\n    for (int i = 0; i < _415; i++)\n    {\n        int param_1 = (_400 + 1) + (i >> 1);\n        float4 _470 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _475 = _470.xy;\n        }\n        else\n        {\n            _475 = _470.zw;\n        }\n        int _493 = ((int(_475.x) * _419) + int(gl_VertexIndex)) * _436;\n        int param_2 = _493;\n        int param_3 = _424;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _475.y);\n        if (shading)\n        {\n            if (_431 != 0)\n            {\n                int param_4 = _493 + 1;\n                int param_5 = _424;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _475.y);\n            }\n            if ((_428 & 2) != 0)\n            {\n                int param_6 = _493 + _432;\n                int param_7 = _424;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _475.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _552 = tangent;\n    float3 _554 = _552.xyz + dt;\n    tangent.x = _554.x;\n    tangent.y = _554.y;\n    tangent.z = _554.z;\n    bool _568;\n    if (shading)\n    {\n        _568 = int(_387.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _568 = shading;\n    }\n    if (_568)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_428 & 2) != 0)\n        {\n            float4 _584 = tangent;\n            float4 _586 = tangent;\n            float4 _591 = tangent;\n            float3 _593 = _591.xyz * rsqrt(fast::max(dot(_584.xyz, _586.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _593.x;\n            tangent.y = _593.y;\n            tangent.z = _593.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _387, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _387, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98)\n{\n    float3 _278 = cross(model[1].xyz, model[2].xyz);\n    float _282 = (dot(model[0].xyz, _278) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_278 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _282, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _282), texcoord0 * _98.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _243)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _243.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex)\n{\n    bool _106 = _98.fa_stereo.x > 0.5;\n    bool _116;\n    if (_106)\n    {\n        _116 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _116 = _106;\n    }\n    float4x4 _118;\n    if (_116)\n    {\n        _118 = _98.fa_view_proj_r;\n    }\n    else\n    {\n        _118 = _98.fa_view_proj;\n    }\n    return _118;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _98)\n{\n    bool _135 = _98.fa_retro.x > 0.0;\n    bool _142;\n    if (_135)\n    {\n        _142 = p.w > 0.0;\n    }\n    else\n    {\n        _142 = _135;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_98.fa_retro.x * _98.fa_retro.y, _98.fa_retro.x) * 0.5;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / float2(_159)) * _155) + float2(0.5)) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _98)\n{\n    float2 _183;\n    if (_98.fa_retro.z > 0.5)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _243, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _625 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _98);\n    float2 _814 = _625.uv;\n    VertexData param_6 = _625;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _243);\n    _814 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _654 = fa_view_proj_eye(_98, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _654;\n    float4 param_7 = _654;\n    float4 _657 = fa_retro_snap(param_7, _98);\n    clip = _657;\n    float2 param_8 = _814;\n    float4 param_9 = _657;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _98);\n    float inside = 1.0;\n    if (_98.fa_stereo.x > 0.5)\n    {\n        float _676 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _844 = clip;\n        inside = _844.w + (_676 * _844.x);\n        _844.x = (0.5 * _844.x) + ((0.5 * _676) * _844.w);\n        clip = _844;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _98 [[buffer(0)]], constant fa_skin& _387 [[buffer(3)]], constant fa_material_vs& _243 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _387, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _98, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _243, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_94",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_212",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_358",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_844",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _365 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _365) & 65535u);\n    return float((weights[i >> 1] >> _365) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _399)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_399.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _412 = int(_399.fa_skin_layout.x);\n    if (_412 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _429 = as_type<float>(weights[i]);\n            int _442 = base + ((int(joints[i]) + ((_429 < 0.0) ? 256 : 0)) * 3);\n            float _445 = abs(_429);\n            int param = _442;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _445);\n            int param_1 = _442 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _445);\n            int param_2 = _442 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _445);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _412)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _496 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_496 == 0.0)\n            {\n                break;\n            }\n            int _507 = base + (param_6 * 3);\n            total += _496;\n            int param_7 = _507;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _496);\n            int param_8 = _507 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _496);\n            int param_9 = _507 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _496);\n        }\n        if ((_412 < 8) && (total > 0.0))\n        {\n            float4 _545 = float4(total);\n            r0 /= _545;\n            r1 /= _545;\n            r2 /= _545;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _233)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _233.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex)\n{\n    bool _96 = _89.fa_stereo.x > 0.5;\n    bool _106;\n    if (_96)\n    {\n        _106 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _106 = _96;\n    }\n    float4x4 _108;\n    if (_106)\n    {\n        _108 = _89.fa_view_proj_r;\n    }\n    else\n    {\n        _108 = _89.fa_view_proj;\n    }\n    return _108;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _125 = _89.fa_retro.x > 0.0;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / float2(_149)) * _145) + float2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _173;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _233, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _619 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float2 _803 = _619.uv;\n    VertexData param_6 = _619;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _233);\n    _803 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _648 = fa_view_proj_eye(_89, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _648;\n    float4 param_7 = _648;\n    float4 _651 = fa_retro_snap(param_7, _89);\n    clip = _651;\n    float2 param_8 = _803;\n    float4 param_9 = _651;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _89);\n    float inside = 1.0;\n    if (_89.fa_stereo.x > 0.5)\n    {\n        float _670 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _837 = clip;\n        inside = _837.w + (_670 * _837.x);\n        _837.x = (0.5 * _837.x) + ((0.5 * _670) * _837.w);\n        clip = _837;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_skin& _399 [[buffer(3)]], constant fa_material_vs& _233 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _764 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _399);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _764;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _89, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _233, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_84",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_201",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_369",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_844",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _424)\n{\n    int _649 = int(_424.fa_skin_info.y);\n    return (_649 == (-2)) ? fa_anim_header : _649;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _424, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _659 = fa_morph_header(fa_anim_header, _424);\n    if (_659 < 0)\n    {\n        return;\n    }\n    int param = _659;\n    float4 _668 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _674 = min(int(_668.x), 64);\n    int _678 = int(_668.y);\n    int _683 = max(int(_668.z), 1);\n    int _687 = int(_668.w);\n    int _690 = _687 & 1;\n    int _691 = 1 + _690;\n    int _695 = _691 + ((_687 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _678)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _734;\n    for (int i = 0; i < _674; i++)\n    {\n        int param_1 = (_659 + 1) + (i >> 1);\n        float4 _729 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _734 = _729.xy;\n        }\n        else\n        {\n            _734 = _729.zw;\n        }\n        int _752 = ((int(_734.x) * _678) + int(gl_VertexIndex)) * _695;\n        int param_2 = _752;\n        int param_3 = _683;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _734.y);\n        if (shading)\n        {\n            if (_690 != 0)\n            {\n                int param_4 = _752 + 1;\n                int param_5 = _683;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _734.y);\n            }\n            if ((_687 & 2) != 0)\n            {\n                int param_6 = _752 + _691;\n                int param_7 = _683;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _734.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _811 = tangent;\n    float3 _813 = _811.xyz + dt;\n    tangent.x = _813.x;\n    tangent.y = _813.y;\n    tangent.z = _813.z;\n    bool _827;\n    if (shading)\n    {\n        _827 = int(_424.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _827 = shading;\n    }\n    if (_827)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_687 & 2) != 0)\n        {\n            float4 _843 = tangent;\n            float4 _845 = tangent;\n            float4 _850 = tangent;\n            float3 _852 = _850.xyz * rsqrt(fast::max(dot(_843.xyz, _845.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _852.x;\n            tangent.y = _852.y;\n            tangent.z = _852.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _424, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _424, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _390 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _390) & 65535u);\n    return float((weights[i >> 1] >> _390) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _424)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_424.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _437 = int(_424.fa_skin_layout.x);\n    if (_437 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _454 = as_type<float>(weights[i]);\n            int _467 = base + ((int(joints[i]) + ((_454 < 0.0) ? 256 : 0)) * 3);\n            float _470 = abs(_454);\n            int param = _467;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _470);\n            int param_1 = _467 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _470);\n            int param_2 = _467 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _470);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _437)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _521 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_521 == 0.0)\n            {\n                break;\n            }\n            int _532 = base + (param_6 * 3);\n            total += _521;\n            int param_7 = _532;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _521);\n            int param_8 = _532 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _521);\n            int param_9 = _532 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _521);\n        }\n        if ((_437 < 8) && (total > 0.0))\n        {\n            float4 _570 = float4(total);\n            r0 /= _570;\n            r1 /= _570;\n            r2 /= _570;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _114)\n{\n    float3 _293 = cross(model[1].xyz, model[2].xyz);\n    float _297 = (dot(model[0].xyz, _293) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_293 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _297, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _297), texcoord0 * _114.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _258)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _258.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _114, thread uint& gl_InstanceIndex)\n{\n    bool _121 = _114.fa_stereo.x > 0.5;\n    bool _131;\n    if (_121)\n    {\n        _131 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _131 = _121;\n    }\n    float4x4 _133;\n    if (_131)\n    {\n        _133 = _114.fa_view_proj_r;\n    }\n    else\n    {\n        _133 = _114.fa_view_proj;\n    }\n    return _133;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _114)\n{\n    bool _150 = _114.fa_retro.x > 0.0;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_114.fa_retro.x * _114.fa_retro.y, _114.fa_retro.x) * 0.5;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / float2(_174)) * _170) + float2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _114)\n{\n    float2 _198;\n    if (_114.fa_retro.z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _114, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _258, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _884 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _114);\n    float2 _1083 = _884.uv;\n    VertexData param_6 = _884;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _258);\n    _1083 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _913 = fa_view_proj_eye(_114, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _913;\n    float4 param_7 = _913;\n    float4 _916 = fa_retro_snap(param_7, _114);\n    clip = _916;\n    float2 param_8 = _1083;\n    float4 param_9 = _916;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _114);\n    float inside = 1.0;\n    if (_114.fa_stereo.x > 0.5)\n    {\n        float _935 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1125 = clip;\n        inside = _1125.w + (_935 * _1125.x);\n        _1125.x = (0.5 * _1125.x) + ((0.5 * _935) * _1125.w);\n        clip = _1125;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _114 [[buffer(0)]], constant fa_skin& _424 [[buffer(3)]], constant fa_material_vs& _258 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _424, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1049 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _424);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1049;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _114, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _258, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_110",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_227",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_395",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_844",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _83)\n{\n    return _83.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _83)\n{\n    float3 _269 = cross(model[1].xyz, model[2].xyz);\n    float _273 = (dot(model[0].xyz, _269) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_269 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _273, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _273), texcoord0 * _83.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _234)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _234.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex)\n{\n    bool _92 = _83.fa_stereo.x > 0.5;\n    bool _102;\n    if (_92)\n    {\n        _102 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83.fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83.fa_view_proj;\n    }\n    return _104;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _83)\n{\n    bool _120 = _83.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83.fa_retro.x * _83.fa_retro.y, _83.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _83)\n{\n    float2 _168;\n    if (_83.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _234, constant fa_vel_params& _400, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _404;\n    if (has_prev)\n    {\n        _404 = _400.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _404 = has_prev;\n    }\n    fa_vtime = fa_time_now(_83);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _419 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _83);\n    float3 _671 = _419.world_pos;\n    float2 _674 = _419.uv;\n    VertexData param_6 = _419;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _234);\n    _671 = param_6.world_pos;\n    _674 = param_6.uv;\n    float4 _433 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _451 = fa_view_proj_eye(_83, gl_InstanceIndex) * _433;\n    float4 clip = _451;\n    float4 param_7 = _451;\n    float4 _457 = fa_retro_snap(param_7, _83);\n    clip = _457;\n    float2 param_8 = _674;\n    float4 param_9 = _457;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _83);\n    fa_pre_depth = -(_83.fa_light_vp * float4(_671, 1.0)).z;\n    fa_pre_r0 = float3(_83.fa_light_vp[0].x, _83.fa_light_vp[1].x, _83.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83.fa_light_vp[0].y, _83.fa_light_vp[1].y, _83.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83.fa_light_vp[0].z, _83.fa_light_vp[1].z, _83.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_404)\n    {\n        fa_vtime.x = _400.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _83);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _234);\n        fa_vel_cur = float3((_400.fa_vel_vp * _433).xyw);\n        fa_vel_prev = float3((_400.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _83 [[buffer(0)]], constant fa_vel_params& _400 [[buffer(2)]], constant fa_material_vs& _234 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], sampler fa_vs_height_smp [[sampler(6)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _83, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _234, _400, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _221, thread float4& gl_FragCoord)\n{\n    float2 _227;\n    if (_221.fa_retro_b.z > 0.5)\n    {\n        _227 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _205 = fa_linear_to_srgb(param);\n        c = _205;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _213 = fa_srgb_to_linear(param_1);\n            c = _213;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _221, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_221.fa_env_horizon.w));\n    float param = _221.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _273 = fa_tex_fix(param_2, param_3);\n    float4 _987 = base_t;\n    _987.x = _273.x;\n    _987.y = _273.y;\n    _987.z = _273.z;\n    base_t = _987;\n    float4 _289 = (_987 * _221.fa_base_color) * i.vertex_color;\n    float3 _930 = i.world_normal;\n    float2 _953 = float2(0.0);\n    if (_221.fa_maps.z > 0.5)\n    {\n        float param_4 = _221.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_221.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _327 = fa_tex_fix(param_6, param_7);\n        float3 m = (_327 * 2.0) - float3(1.0);\n        bool _335 = _221.fa_layers_f.w > 0.5;\n        bool _342;\n        if (_335)\n        {\n            _342 = _221.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _342 = _335;\n        }\n        if (_342)\n        {\n            _953 = m.xy;\n        }\n        else\n        {\n            float3 _351 = m;\n            float2 _353 = _351.xy * _221.fa_maps.x;\n            float3 _995 = _351;\n            _995.x = _353.x;\n            _995.y = _353.y;\n            m = _995;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _995;\n            _930 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_221.fa_env_horizon.w));\n    float param_10 = _221.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _384 = fa_tex_fix(param_12, param_13);\n    float4 _998 = mrt;\n    _998.x = _384.x;\n    _998.y = _384.y;\n    _998.z = _384.z;\n    mrt = _998;\n    float4 _416 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_221.fa_env_horizon.w));\n    float param_14 = _221.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _416.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _428 = fa_tex_fix(param_16, param_17);\n    float param_18 = _221.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_221.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _460 = fa_tex_fix(param_20, param_21);\n    float _935 = _221.fa_layers_a.x;\n    float _936 = _221.fa_layers_a.y;\n    float _939 = _221.fa_layers_a.z;\n    float _938 = _221.fa_layers_b.w;\n    float _941 = _221.fa_layers_c.x;\n    if (_221.fa_layers_c.z > 0.5)\n    {\n        if (mod(_221.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _935 *= _428.y;\n            _936 *= _428.z;\n            _938 *= _416.w;\n        }\n        if (_221.fa_layers_c.z > 1.5)\n        {\n            _939 *= mrt.x;\n            _941 *= mrt.w;\n        }\n    }\n    return Surface{ _289.xyz, _289.w, _930, fast::clamp(_221.fa_pbr.x * _384.z, 0.0, 1.0), fast::clamp(_221.fa_pbr.y * _384.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_221.fa_maps.y * (_428.x - 1.0)), _221.fa_emissive.xyz + (_221.fa_model_emissive.xyz * _460), _935, _936, _221.fa_layers_b.xyz, _938, _939, _221.fa_layers_a.w, _941, _221.fa_layers_c.y, _221.fa_layers_d.xyz, _221.fa_tr_a.x, _221.fa_tr_a.y, _221.fa_tr_b.xyz, _221.fa_tr_a.z, _221.fa_layers_e.x, _221.fa_layers_e.y, _221.fa_layers_e.z, _221.fa_layers_f.xyz, _221.fa_layers_e.w, _953 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> height, sampler height_smp)\n{\n    s.albedo *= mix(0.5, 1.0, height.sample(height_smp, i.uv).x);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _221 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> height [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler height_smp [[sampler(2)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _801 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _801 = -_801;\n    }\n    float2 param = in.fa_uv;\n    float2 _630 = fa_retro_uv(param, _221, gl_FragCoord);\n    bool _638 = _221.fa_stereo_px.x > 0.0;\n    bool _646;\n    if (_638)\n    {\n        _646 = gl_FragCoord.x >= _221.fa_stereo_px.x;\n    }\n    else\n    {\n        _646 = _638;\n    }\n    float4 _647;\n    if (_646)\n    {\n        _647 = _221.fa_camera_pos_r;\n    }\n    else\n    {\n        _647 = _221.fa_camera_pos;\n    }\n    float3 _660 = fast::normalize(_647.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _801, in.fa_world_tangent, _630, in.fa_vertex_color, _660, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _801, in.fa_world_tangent, _630, in.fa_vertex_color, _660, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _221, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, height, height_smp);\n    float3 _675 = fast::normalize(param_3.normal);\n    float3 _690 = fast::normalize(float3(dot(in.fa_pre_r0, _675), dot(in.fa_pre_r1, _675), dot(in.fa_pre_r2, _675)));\n    float _702 = _690.z;\n    float2 e = _690.xy / float2((abs(_690.x) + abs(_690.y)) + abs(_702));\n    if (_702 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _745 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _752;\n    if (_745)\n    {\n        _752 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _752 = _745;\n    }\n    if (_752)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_221",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _412)\n{\n    int _415 = int(_412.fa_skin_info.y);\n    return (_415 == (-2)) ? fa_anim_header : _415;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex)\n{\n    int _425 = fa_morph_header(fa_anim_header, _412);\n    if (_425 < 0)\n    {\n        return;\n    }\n    int param = _425;\n    float4 _434 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _440 = min(int(_434.x), 64);\n    int _444 = int(_434.y);\n    int _449 = max(int(_434.z), 1);\n    int _453 = int(_434.w);\n    int _456 = _453 & 1;\n    int _457 = 1 + _456;\n    int _461 = _457 + ((_453 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _444)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _500;\n    for (int i = 0; i < _440; i++)\n    {\n        int param_1 = (_425 + 1) + (i >> 1);\n        float4 _495 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _500 = _495.xy;\n        }\n        else\n        {\n            _500 = _495.zw;\n        }\n        int _518 = ((int(_500.x) * _444) + int(gl_VertexIndex)) * _461;\n        int param_2 = _518;\n        int param_3 = _449;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _500.y);\n        if (shading)\n        {\n            if (_456 != 0)\n            {\n                int param_4 = _518 + 1;\n                int param_5 = _449;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _500.y);\n            }\n            if ((_453 & 2) != 0)\n            {\n                int param_6 = _518 + _457;\n                int param_7 = _449;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _500.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _577 = tangent;\n    float3 _579 = _577.xyz + dt;\n    tangent.x = _579.x;\n    tangent.y = _579.y;\n    tangent.z = _579.z;\n    bool _593;\n    if (shading)\n    {\n        _593 = int(_412.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _593 = shading;\n    }\n    if (_593)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_453 & 2) != 0)\n        {\n            float4 _609 = tangent;\n            float4 _611 = tangent;\n            float4 _616 = tangent;\n            float3 _618 = _616.xyz * rsqrt(fast::max(dot(_609.xyz, _611.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _618.x;\n            tangent.y = _618.y;\n            tangent.z = _618.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _120)\n{\n    return _120.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120)\n{\n    float3 _304 = cross(model[1].xyz, model[2].xyz);\n    float _308 = (dot(model[0].xyz, _304) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_304 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _308, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _308), texcoord0 * _120.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _269)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _269.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex)\n{\n    bool _128 = _120.fa_stereo.x > 0.5;\n    bool _138;\n    if (_128)\n    {\n        _138 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _138 = _128;\n    }\n    float4x4 _140;\n    if (_138)\n    {\n        _140 = _120.fa_view_proj_r;\n    }\n    else\n    {\n        _140 = _120.fa_view_proj;\n    }\n    return _140;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _120)\n{\n    bool _156 = _120.fa_retro.x > 0.0;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120.fa_retro.x * _120.fa_retro.y, _120.fa_retro.x) * 0.5;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / float2(_180)) * _176) + float2(0.5)) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _120)\n{\n    float2 _204;\n    if (_120.fa_retro.z > 0.5)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _645 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _650 = min(int(_645.x), 64);\n    int _654 = int(_645.y);\n    int _659 = max(int(_645.z), 1);\n    int _663 = int(_645.w);\n    int _671 = (1 + (_663 & 1)) + ((_663 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _654)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _702;\n    for (int i = 0; i < _650; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _697 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _702 = _697.xy;\n        }\n        else\n        {\n            _702 = _697.zw;\n        }\n        int param_2 = ((int(_702.x) * _654) + int(gl_VertexIndex)) * _671;\n        int param_3 = _659;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _702.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex)\n{\n    int _738 = int(_412.fa_skin_info.z);\n    int hp = _738;\n    if (_738 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _412);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _269, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex, constant fa_vel_params& _847, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _851;\n    if (has_prev)\n    {\n        _851 = _847.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _851 = has_prev;\n    }\n    fa_vtime = fa_time_now(_120);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _866 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _120);\n    float3 _1140 = _866.world_pos;\n    float2 _1143 = _866.uv;\n    VertexData param_6 = _866;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _269);\n    _1140 = param_6.world_pos;\n    _1143 = param_6.uv;\n    float4 _880 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _898 = fa_view_proj_eye(_120, gl_InstanceIndex) * _880;\n    float4 clip = _898;\n    float4 param_7 = _898;\n    float4 _904 = fa_retro_snap(param_7, _120);\n    clip = _904;\n    float2 param_8 = _1143;\n    float4 param_9 = _904;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _120);\n    fa_pre_depth = -(_120.fa_light_vp * float4(_1140, 1.0)).z;\n    fa_pre_r0 = float3(_120.fa_light_vp[0].x, _120.fa_light_vp[1].x, _120.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_120.fa_light_vp[0].y, _120.fa_light_vp[1].y, _120.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_120.fa_light_vp[0].z, _120.fa_light_vp[1].z, _120.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_851)\n    {\n        fa_vtime.x = _847.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _120);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _269);\n        fa_vel_cur = float3((_847.fa_vel_vp * _880).xyw);\n        fa_vel_prev = float3((_847.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _120 [[buffer(0)]], constant fa_vel_params& _847 [[buffer(2)]], constant fa_skin& _412 [[buffer(3)]], constant fa_material_vs& _269 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _120, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _269, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex, _847, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_117",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_239",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_384",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_820",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_221",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _392 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _392) & 65535u);\n    return float((weights[i >> 1] >> _392) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _426)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_426.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _438 = int(_426.fa_skin_layout.x);\n    if (_438 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _455 = as_type<float>(weights[i]);\n            int _468 = base + ((int(joints[i]) + ((_455 < 0.0) ? 256 : 0)) * 3);\n            float _471 = abs(_455);\n            int param = _468;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _471);\n            int param_1 = _468 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _471);\n            int param_2 = _468 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _471);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _438)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _522 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_522 == 0.0)\n            {\n                break;\n            }\n            int _533 = base + (param_6 * 3);\n            total += _522;\n            int param_7 = _533;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _522);\n            int param_8 = _533 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _522);\n            int param_9 = _533 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _522);\n        }\n        if ((_438 < 8) && (total > 0.0))\n        {\n            float4 _571 = float4(total);\n            r0 /= _571;\n            r1 /= _571;\n            r2 /= _571;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _113)\n{\n    return _113.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _296 = cross(model[1].xyz, model[2].xyz);\n    float _300 = (dot(model[0].xyz, _296) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_296 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _300, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _300), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _261)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _261.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _148 = _113.fa_retro.x > 0.0;\n    bool _155;\n    if (_148)\n    {\n        _155 = p.w > 0.0;\n    }\n    else\n    {\n        _155 = _148;\n    }\n    if (_155)\n    {\n        float2 _168 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        float2 _184 = (floor(((_169.xy / float2(_172)) * _168) + float2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _196;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _426, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_426.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _656 = int(_426.fa_skin_layout.x);\n    if (_656 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _673 = as_type<float>(weights[i]);\n            int _685 = base + ((int(joints[i]) + ((_673 < 0.0) ? 256 : 0)) * 3);\n            float _688 = abs(_673);\n            int param = _685;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _688);\n            int param_1 = _685 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _688);\n            int param_2 = _685 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _688);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _656)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _739 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_739 == 0.0)\n            {\n                break;\n            }\n            int _750 = base + (param_6 * 3);\n            total += _739;\n            int param_7 = _750;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _739);\n            int param_8 = _750 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _739);\n            int param_9 = _750 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _739);\n        }\n        if ((_656 < 8) && (total > 0.0))\n        {\n            float4 _788 = float4(total);\n            r0 /= _788;\n            r1 /= _788;\n            r2 /= _788;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _426, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1104 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _426, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1104;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _261, sampler fa_pal_smp, constant fa_skin& _426, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _906, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _910;\n    if (has_prev)\n    {\n        _910 = _906.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _910 = has_prev;\n    }\n    fa_vtime = fa_time_now(_113);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _925 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float3 _1203 = _925.world_pos;\n    float2 _1206 = _925.uv;\n    VertexData param_6 = _925;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _261);\n    _1203 = param_6.world_pos;\n    _1206 = param_6.uv;\n    float4 _939 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _957 = fa_view_proj_eye(_113, gl_InstanceIndex) * _939;\n    float4 clip = _957;\n    float4 param_7 = _957;\n    float4 _963 = fa_retro_snap(param_7, _113);\n    clip = _963;\n    float2 param_8 = _1206;\n    float4 param_9 = _963;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _113);\n    fa_pre_depth = -(_113.fa_light_vp * float4(_1203, 1.0)).z;\n    fa_pre_r0 = float3(_113.fa_light_vp[0].x, _113.fa_light_vp[1].x, _113.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_113.fa_light_vp[0].y, _113.fa_light_vp[1].y, _113.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_113.fa_light_vp[0].z, _113.fa_light_vp[1].z, _113.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_910)\n    {\n        fa_vtime.x = _906.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _426, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _113);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _261);\n        fa_vel_cur = float3((_906.fa_vel_vp * _939).xyw);\n        fa_vel_prev = float3((_906.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_vel_params& _906 [[buffer(2)]], constant fa_skin& _426 [[buffer(3)]], constant fa_material_vs& _261 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1164 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _426);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1164;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _113, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _261, fa_pal_smp, _426, fa_prev_pal_tex, _906, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_110",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_231",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_398",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_878",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_221",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _249 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_249 >> 16) & 255), float((_249 >> 8) & 255), float(_249 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _457)\n{\n    int _898 = int(_457.fa_skin_info.y);\n    return (_898 == (-2)) ? fa_anim_header : _898;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _908 = fa_morph_header(fa_anim_header, _457);\n    if (_908 < 0)\n    {\n        return;\n    }\n    int param = _908;\n    float4 _917 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _923 = min(int(_917.x), 64);\n    int _927 = int(_917.y);\n    int _932 = max(int(_917.z), 1);\n    int _936 = int(_917.w);\n    int _939 = _936 & 1;\n    int _940 = 1 + _939;\n    int _944 = _940 + ((_936 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _927)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _983;\n    for (int i = 0; i < _923; i++)\n    {\n        int param_1 = (_908 + 1) + (i >> 1);\n        float4 _978 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _983 = _978.xy;\n        }\n        else\n        {\n            _983 = _978.zw;\n        }\n        int _1001 = ((int(_983.x) * _927) + int(gl_VertexIndex)) * _944;\n        int param_2 = _1001;\n        int param_3 = _932;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _983.y);\n        if (shading)\n        {\n            if (_939 != 0)\n            {\n                int param_4 = _1001 + 1;\n                int param_5 = _932;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _983.y);\n            }\n            if ((_936 & 2) != 0)\n            {\n                int param_6 = _1001 + _940;\n                int param_7 = _932;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _983.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1060 = tangent;\n    float3 _1062 = _1060.xyz + dt;\n    tangent.x = _1062.x;\n    tangent.y = _1062.y;\n    tangent.z = _1062.z;\n    bool _1076;\n    if (shading)\n    {\n        _1076 = int(_457.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1076 = shading;\n    }\n    if (_1076)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_936 & 2) != 0)\n        {\n            float4 _1092 = tangent;\n            float4 _1094 = tangent;\n            float4 _1099 = tangent;\n            float3 _1101 = _1099.xyz * rsqrt(fast::max(dot(_1092.xyz, _1094.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1101.x;\n            tangent.y = _1101.y;\n            tangent.z = _1101.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _457, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _423 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _423) & 65535u);\n    return float((weights[i >> 1] >> _423) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_457.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _469 = int(_457.fa_skin_layout.x);\n    if (_469 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _486 = as_type<float>(weights[i]);\n            int _499 = base + ((int(joints[i]) + ((_486 < 0.0) ? 256 : 0)) * 3);\n            float _502 = abs(_486);\n            int param = _499;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _502);\n            int param_1 = _499 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _502);\n            int param_2 = _499 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _502);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _469)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _553 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_553 == 0.0)\n            {\n                break;\n            }\n            int _564 = base + (param_6 * 3);\n            total += _553;\n            int param_7 = _564;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _553);\n            int param_8 = _564 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _553);\n            int param_9 = _564 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _553);\n        }\n        if ((_469 < 8) && (total > 0.0))\n        {\n            float4 _602 = float4(total);\n            r0 /= _602;\n            r1 /= _602;\n            r2 /= _602;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _144)\n{\n    return _144.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _144)\n{\n    float3 _327 = cross(model[1].xyz, model[2].xyz);\n    float _331 = (dot(model[0].xyz, _327) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_327 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _331, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _331), texcoord0 * _144.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _292)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _292.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _144, thread uint& gl_InstanceIndex)\n{\n    bool _151 = _144.fa_stereo.x > 0.5;\n    bool _161;\n    if (_151)\n    {\n        _161 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _161 = _151;\n    }\n    float4x4 _163;\n    if (_161)\n    {\n        _163 = _144.fa_view_proj_r;\n    }\n    else\n    {\n        _163 = _144.fa_view_proj;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _144)\n{\n    bool _179 = _144.fa_retro.x > 0.0;\n    bool _186;\n    if (_179)\n    {\n        _186 = p.w > 0.0;\n    }\n    else\n    {\n        _186 = _179;\n    }\n    if (_186)\n    {\n        float2 _199 = float2(_144.fa_retro.x * _144.fa_retro.y, _144.fa_retro.x) * 0.5;\n        float4 _200 = p;\n        float _203 = p.w;\n        float _214 = p.w;\n        float2 _215 = (floor(((_200.xy / float2(_203)) * _199) + float2(0.5)) / _199) * _214;\n        p.x = _215.x;\n        p.y = _215.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _144)\n{\n    float2 _227;\n    if (_144.fa_retro.z > 0.5)\n    {\n        _227 = uv * p.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_457.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _687 = int(_457.fa_skin_layout.x);\n    if (_687 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _704 = as_type<float>(weights[i]);\n            int _716 = base + ((int(joints[i]) + ((_704 < 0.0) ? 256 : 0)) * 3);\n            float _719 = abs(_704);\n            int param = _716;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _719);\n            int param_1 = _716 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _719);\n            int param_2 = _716 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _719);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _687)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _770 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_770 == 0.0)\n            {\n                break;\n            }\n            int _781 = base + (param_6 * 3);\n            total += _770;\n            int param_7 = _781;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _770);\n            int param_8 = _781 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _770);\n            int param_9 = _781 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _770);\n        }\n        if ((_687 < 8) && (total > 0.0))\n        {\n            float4 _819 = float4(total);\n            r0 /= _819;\n            r1 /= _819;\n            r2 /= _819;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1128 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1133 = min(int(_1128.x), 64);\n    int _1137 = int(_1128.y);\n    int _1142 = max(int(_1128.z), 1);\n    int _1146 = int(_1128.w);\n    int _1154 = (1 + (_1146 & 1)) + ((_1146 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1137)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1185;\n    for (int i = 0; i < _1133; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1180 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1185 = _1180.xy;\n        }\n        else\n        {\n            _1185 = _1180.zw;\n        }\n        int param_2 = ((int(_1185.x) * _1137) + int(gl_VertexIndex)) * _1154;\n        int param_3 = _1142;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1185.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1221 = int(_457.fa_skin_info.z);\n    int hp = _1221;\n    if (_1221 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _457);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1522 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _457, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1522) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _457, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _144, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _292, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1325, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1329;\n    if (has_prev)\n    {\n        _1329 = _1325.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1329 = has_prev;\n    }\n    fa_vtime = fa_time_now(_144);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1344 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _144);\n    float3 _1639 = _1344.world_pos;\n    float2 _1642 = _1344.uv;\n    VertexData param_6 = _1344;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _292);\n    _1639 = param_6.world_pos;\n    _1642 = param_6.uv;\n    float4 _1358 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1376 = fa_view_proj_eye(_144, gl_InstanceIndex) * _1358;\n    float4 clip = _1376;\n    float4 param_7 = _1376;\n    float4 _1382 = fa_retro_snap(param_7, _144);\n    clip = _1382;\n    float2 param_8 = _1642;\n    float4 param_9 = _1382;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _144);\n    fa_pre_depth = -(_144.fa_light_vp * float4(_1639, 1.0)).z;\n    fa_pre_r0 = float3(_144.fa_light_vp[0].x, _144.fa_light_vp[1].x, _144.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_144.fa_light_vp[0].y, _144.fa_light_vp[1].y, _144.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_144.fa_light_vp[0].z, _144.fa_light_vp[1].z, _144.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1329)\n    {\n        fa_vtime.x = _1325.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _457, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _144);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _292);\n        fa_vel_cur = float3((_1325.fa_vel_vp * _1358).xyw);\n        fa_vel_prev = float3((_1325.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _144 [[buffer(0)]], constant fa_vel_params& _1325 [[buffer(2)]], constant fa_skin& _457 [[buffer(3)]], constant fa_material_vs& _292 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], texture2d<float> fa_morph_tex [[texture(3)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _457, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1604 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _457);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1604;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _144, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _292, fa_pal_tex, fa_pal_smp, _457, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1325, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_141",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_262",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_429",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1298",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_221",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _191)\n{\n    float3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * _191.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _97)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _97.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _191 [[buffer(0)]], constant fa_material_vs& _97 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], sampler fa_vs_height_smp [[sampler(6)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _191);\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _97);\n    out.gl_Position = _191.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 336,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _281)\n{\n    int _284 = int(_281.fa_skin_info.y);\n    return (_284 == (-2)) ? fa_anim_header : _284;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _281, thread uint& gl_VertexIndex)\n{\n    int _294 = fa_morph_header(fa_anim_header, _281);\n    if (_294 < 0)\n    {\n        return;\n    }\n    int param = _294;\n    float4 _303 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _309 = min(int(_303.x), 64);\n    int _313 = int(_303.y);\n    int _318 = max(int(_303.z), 1);\n    int _322 = int(_303.w);\n    int _325 = _322 & 1;\n    int _326 = 1 + _325;\n    int _330 = _326 + ((_322 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _313)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _370;\n    for (int i = 0; i < _309; i++)\n    {\n        int param_1 = (_294 + 1) + (i >> 1);\n        float4 _365 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _370 = _365.xy;\n        }\n        else\n        {\n            _370 = _365.zw;\n        }\n        int _388 = ((int(_370.x) * _313) + int(gl_VertexIndex)) * _330;\n        int param_2 = _388;\n        int param_3 = _318;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _370.y);\n        if (shading)\n        {\n            if (_325 != 0)\n            {\n                int param_4 = _388 + 1;\n                int param_5 = _318;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _370.y);\n            }\n            if ((_322 & 2) != 0)\n            {\n                int param_6 = _388 + _326;\n                int param_7 = _318;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _370.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _447 = tangent;\n    float3 _449 = _447.xyz + dt;\n    tangent.x = _449.x;\n    tangent.y = _449.y;\n    tangent.z = _449.z;\n    bool _463;\n    if (shading)\n    {\n        _463 = int(_281.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _463 = shading;\n    }\n    if (_463)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_322 & 2) != 0)\n        {\n            float4 _479 = tangent;\n            float4 _481 = tangent;\n            float4 _486 = tangent;\n            float3 _488 = _486.xyz * rsqrt(fast::max(dot(_479.xyz, _481.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _488.x;\n            tangent.y = _488.y;\n            tangent.z = _488.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _281, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _281, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _221)\n{\n    float3 _165 = cross(model[1].xyz, model[2].xyz);\n    float _169 = (dot(model[0].xyz, _165) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_165 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _169, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _169), texcoord0 * _221.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _127)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _127.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _221 [[buffer(0)]], constant fa_skin& _281 [[buffer(3)]], constant fa_material_vs& _127 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _281, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _221);\n    vertex0(param_9, fa_vs_height, fa_vs_height_smp, _127);\n    out.gl_Position = _221.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_127",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_221",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_281",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _258 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _258) & 65535u);\n    return float((weights[i >> 1] >> _258) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _292)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_292.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _305 = int(_292.fa_skin_layout.x);\n    if (_305 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _322 = as_type<float>(weights[i]);\n            int _335 = base + ((int(joints[i]) + ((_322 < 0.0) ? 256 : 0)) * 3);\n            float _338 = abs(_322);\n            int param = _335;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _338);\n            int param_1 = _335 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _338);\n            int param_2 = _335 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _338);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _305)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _389 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_389 == 0.0)\n            {\n                break;\n            }\n            int _400 = base + (param_6 * 3);\n            total += _389;\n            int param_7 = _400;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _389);\n            int param_8 = _400 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _389);\n            int param_9 = _400 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _389);\n        }\n        if ((_305 < 8) && (total > 0.0))\n        {\n            float4 _438 = float4(total);\n            r0 /= _438;\n            r1 /= _438;\n            r2 /= _438;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _210)\n{\n    float3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * _210.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _116)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _116.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _210 [[buffer(0)]], constant fa_skin& _292 [[buffer(3)]], constant fa_material_vs& _116 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _566 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _292);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _566;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _210);\n    vertex0(param_9, fa_vs_height, fa_vs_height_smp, _116);\n    out.gl_Position = _210.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt"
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
            "inst_name": "_116",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_210",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_292",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _284 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _284) & 65535u);\n    return float((weights[i >> 1] >> _284) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _318)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_318.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _331 = int(_318.fa_skin_layout.x);\n    if (_331 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _348 = as_type<float>(weights[i]);\n            int _361 = base + ((int(joints[i]) + ((_348 < 0.0) ? 256 : 0)) * 3);\n            float _364 = abs(_348);\n            int param = _361;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _364);\n            int param_1 = _361 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _364);\n            int param_2 = _361 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _364);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _331)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _415 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_415 == 0.0)\n            {\n                break;\n            }\n            int _426 = base + (param_6 * 3);\n            total += _415;\n            int param_7 = _426;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _415);\n            int param_8 = _426 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _415);\n            int param_9 = _426 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _415);\n        }\n        if ((_331 < 8) && (total > 0.0))\n        {\n            float4 _464 = float4(total);\n            r0 /= _464;\n            r1 /= _464;\n            r2 /= _464;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _318)\n{\n    int _543 = int(_318.fa_skin_info.y);\n    return (_543 == (-2)) ? fa_anim_header : _543;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _318, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _553 = fa_morph_header(fa_anim_header, _318);\n    if (_553 < 0)\n    {\n        return;\n    }\n    int param = _553;\n    float4 _562 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _568 = min(int(_562.x), 64);\n    int _572 = int(_562.y);\n    int _577 = max(int(_562.z), 1);\n    int _581 = int(_562.w);\n    int _584 = _581 & 1;\n    int _585 = 1 + _584;\n    int _589 = _585 + ((_581 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _572)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _629;\n    for (int i = 0; i < _568; i++)\n    {\n        int param_1 = (_553 + 1) + (i >> 1);\n        float4 _624 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _629 = _624.xy;\n        }\n        else\n        {\n            _629 = _624.zw;\n        }\n        int _647 = ((int(_629.x) * _572) + int(gl_VertexIndex)) * _589;\n        int param_2 = _647;\n        int param_3 = _577;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _629.y);\n        if (shading)\n        {\n            if (_584 != 0)\n            {\n                int param_4 = _647 + 1;\n                int param_5 = _577;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _629.y);\n            }\n            if ((_581 & 2) != 0)\n            {\n                int param_6 = _647 + _585;\n                int param_7 = _577;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _629.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _706 = tangent;\n    float3 _708 = _706.xyz + dt;\n    tangent.x = _708.x;\n    tangent.y = _708.y;\n    tangent.z = _708.z;\n    bool _722;\n    if (shading)\n    {\n        _722 = int(_318.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _722 = shading;\n    }\n    if (_722)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_581 & 2) != 0)\n        {\n            float4 _738 = tangent;\n            float4 _740 = tangent;\n            float4 _745 = tangent;\n            float3 _747 = _745.xyz * rsqrt(fast::max(dot(_738.xyz, _740.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _747.x;\n            tangent.y = _747.y;\n            tangent.z = _747.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _318, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _318, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _236)\n{\n    float3 _180 = cross(model[1].xyz, model[2].xyz);\n    float _184 = (dot(model[0].xyz, _180) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_180 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _184, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _184), texcoord0 * _236.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _142)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _142.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _236 [[buffer(0)]], constant fa_skin& _318 [[buffer(3)]], constant fa_material_vs& _142 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _833 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _318);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _318, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _833;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _236);\n    vertex0(param_12, fa_vs_height, fa_vs_height_smp, _142);\n    out.gl_Position = _236.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt"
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
            "inst_name": "_142",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_236",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_318",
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
