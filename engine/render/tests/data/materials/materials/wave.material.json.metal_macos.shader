{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "c8b24de3a79150466c3197c8d3743cccb2485e72b2bb45cbf0af4b7ee35a86bb",
  "slang": "metal_macos",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67)\n{\n    float3 _237 = cross(model[1].xyz, model[2].xyz);\n    float _241 = (dot(model[0].xyz, _237) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_237 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _241, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _241), texcoord0 * _67.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _67, constant fa_material_vs& _202)\n{\n    v.world_pos.x += (_67.fa_time.x * _202.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex)\n{\n    bool _76 = _67.fa_stereo.x > 0.5;\n    bool _86;\n    if (_76)\n    {\n        _86 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67.fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67.fa_view_proj;\n    }\n    return _88;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _67)\n{\n    bool _105 = _67.fa_retro.x > 0.0;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67.fa_retro.x * _67.fa_retro.y, _67.fa_retro.x) * 0.5;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / float2(_129)) * _125) + float2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _67)\n{\n    float2 _153;\n    if (_67.fa_retro.z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex, constant fa_material_vs& _202, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _325 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _67);\n    float2 _496 = _325.uv;\n    VertexData param_6 = _325;\n    vertex0(param_6, _67, _202);\n    _496 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _354 = fa_view_proj_eye(_67, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _354;\n    float4 param_7 = _354;\n    float4 _357 = fa_retro_snap(param_7, _67);\n    clip = _357;\n    float2 param_8 = _496;\n    float4 param_9 = _357;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _67);\n    float inside = 1.0;\n    if (_67.fa_stereo.x > 0.5)\n    {\n        float _376 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _518 = clip;\n        inside = _518.w + (_376 * _518.x);\n        _518.x = (0.5 * _518.x) + ((0.5 * _376) * _518.w);\n        clip = _518;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _67 [[buffer(0)]], constant fa_material_vs& _202 [[buffer(4)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _67, gl_InstanceIndex, _202, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n};\n\nconstant spvUnsafeArray<float, 63> _5467 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _741, thread float4& gl_FragCoord)\n{\n    float2 _8659;\n    if (_741.fa_retro_b.z > 0.5)\n    {\n        _8659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8659 = uv;\n    }\n    return _8659;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1699 = _741.fa_cl_info.x < 0.0;\n    bool _1706;\n    if (!_1699)\n    {\n        _1706 = _741.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1706 = _1699;\n    }\n    bool _1714;\n    if (!_1706)\n    {\n        _1714 = _741.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1714 = _1706;\n    }\n    bool _1721;\n    if (!_1714)\n    {\n        _1721 = _741.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1721 = _1714;\n    }\n    bool _1728;\n    if (!_1721)\n    {\n        _1728 = _741.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1728 = _1721;\n    }\n    if (_1728)\n    {\n        return float4(0.0);\n    }\n    float4 _1738 = float4(world_pos, 1.0);\n    float _1744 = dot(_741.fa_cl_vpw, _1738);\n    if (!(_1744 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1766 = float2(dot(_741.fa_cl_vpx, _1738), dot(_741.fa_cl_vpy, _1738)) / float2(_1744);\n    int _1770 = int(_741.fa_cl_grid.x);\n    int _1774 = int(_741.fa_cl_grid.y);\n    int param = (int(_741.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_741.fa_cl_fwd.xyz, world_pos) + _741.fa_cl_fwd.w, _741.fa_cl_grid.w) / _741.fa_cl_grid.w) * _741.fa_cl_grid.z)), 0, int(_741.fa_cl_info.y) - 1) * _1774) + clamp(int(floor(((_1766.y * 0.5) + 0.5) * _741.fa_cl_grid.y)), 0, _1774 - 1)) * _1770)) + clamp(int(floor(((_1766.x * 0.5) + 0.5) * _741.fa_cl_grid.x)), 0, _1770 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1850 = fa_cluster_texel(param, _741, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1850.x), int(_1850.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _7412 = dot(_741.fa_ct_fwd.xyz, world_pos) + _741.fa_ct_fwd.w;\n    float _7415 = fwidth(_7412);\n    bool _7418 = _741.fa_ct_b.y > 0.5;\n    bool _7425;\n    if (!_7418)\n    {\n        _7425 = _741.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7425 = _7418;\n    }\n    if (_7425)\n    {\n        fa_rt_slope = fast::min(1.5 * _7415, 0.100000001490116119384765625 * _7412);\n    }\n    fa_cl_ndir = int(_741.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7440 = fa_cluster_lookup(param, _741, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _7440.x;\n    fa_cl_local = _7440.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _8643 = fa_linear_to_srgb(param);\n        c = _8643;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _8651 = fa_srgb_to_linear(param_1);\n            c = _8651;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _625;\n    if (bool(i.front_facing))\n    {\n        _625 = i.world_normal;\n    }\n    else\n    {\n        _625 = -i.world_normal;\n    }\n    float3 _649 = fast::normalize(i.world_tangent.xyz - (_625 * dot(_625, i.world_tangent.xyz)));\n    float3 _676 = fast::normalize(((_649 * m.x) + ((cross(_625, _649) * i.world_tangent.w) * m.y)) + (_625 * m.z));\n    float3 _679;\n    if (bool(i.front_facing))\n    {\n        _679 = _676;\n    }\n    else\n    {\n        _679 = -_676;\n    }\n    return _679;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _741, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_741.fa_env_horizon.w));\n    float param = _741.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8805 = fa_tex_fix(param_2, param_3);\n    float4 _12276 = base_t;\n    _12276.x = _8805.x;\n    _12276.y = _8805.y;\n    _12276.z = _8805.z;\n    base_t = _12276;\n    float4 _8819 = (_12276 * _741.fa_base_color) * i.vertex_color;\n    float3 _11991 = i.world_normal;\n    float2 _12014 = float2(0.0);\n    if (_741.fa_maps.z > 0.5)\n    {\n        float param_4 = _741.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_741.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8854 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8854 * 2.0) - float3(1.0);\n        bool _8861 = _741.fa_layers_f.w > 0.5;\n        bool _8868;\n        if (_8861)\n        {\n            _8868 = _741.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _8868 = _8861;\n        }\n        if (_8868)\n        {\n            _12014 = m.xy;\n        }\n        else\n        {\n            float3 _8877 = m;\n            float2 _8879 = _8877.xy * _741.fa_maps.x;\n            float3 _12284 = _8877;\n            _12284.x = _8879.x;\n            _12284.y = _8879.y;\n            m = _12284;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12284;\n            _11991 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_741.fa_env_horizon.w));\n    float param_10 = _741.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8909 = fa_tex_fix(param_12, param_13);\n    float4 _12287 = mrt;\n    _12287.x = _8909.x;\n    _12287.y = _8909.y;\n    _12287.z = _8909.z;\n    mrt = _12287;\n    float4 _8939 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_741.fa_env_horizon.w));\n    float param_14 = _741.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _8939.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8950 = fa_tex_fix(param_16, param_17);\n    float param_18 = _741.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_741.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8982 = fa_tex_fix(param_20, param_21);\n    float _11996 = _741.fa_layers_a.x;\n    float _11997 = _741.fa_layers_a.y;\n    float _12000 = _741.fa_layers_a.z;\n    float _11999 = _741.fa_layers_b.w;\n    float _12002 = _741.fa_layers_c.x;\n    if (_741.fa_layers_c.z > 0.5)\n    {\n        if (mod(_741.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11996 *= _8950.y;\n            _11997 *= _8950.z;\n            _11999 *= _8939.w;\n        }\n        if (_741.fa_layers_c.z > 1.5)\n        {\n            _12000 *= mrt.x;\n            _12002 *= mrt.w;\n        }\n    }\n    return Surface{ _8819.xyz, _8819.w, _11991, fast::clamp(_741.fa_pbr.x * _8909.z, 0.0, 1.0), fast::clamp(_741.fa_pbr.y * _8909.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_741.fa_maps.y * (_8950.x - 1.0)), _741.fa_emissive.xyz + (_741.fa_model_emissive.xyz * _8982), _11996, _11997, _741.fa_layers_b.xyz, _11999, _12000, _741.fa_layers_a.w, _12002, _741.fa_layers_c.y, _741.fa_layers_d.xyz, _741.fa_tr_a.x, _741.fa_tr_a.y, _741.fa_tr_b.xyz, _741.fa_tr_a.z, _741.fa_layers_e.x, _741.fa_layers_e.y, _741.fa_layers_e.z, _741.fa_layers_f.xyz, _741.fa_layers_e.w, _12014 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1930 = rect.zw - rect.xy;\n    float2 _1934 = _1930 * atlas;\n    float2 _1938 = ddx * _1934;\n    float2 _1942 = ddy * _1934;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1930)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1938, _1938), dot(_1942, _1942)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1975 = _741.fa_counts.y < 0.5;\n    bool _1982;\n    if (!_1975)\n    {\n        _1982 = _741.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1982 = _1975;\n    }\n    if (_1982)\n    {\n        return;\n    }\n    float3 _1988 = dfdx(world_pos);\n    float3 _1991 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1995 = fa_cluster_texel(param, _741, fa_light_tex, fa_shadow_smp);\n    int _1999 = int(_1995.w);\n    if (_1999 < 1)\n    {\n        return;\n    }\n    int _2009 = int(_741.fa_counts.y + 0.5);\n    int param_1 = _2009;\n    float4 _2013 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2016 = _2013.yz;\n    int _2020 = int(_2013.w);\n    int param_2 = _2009 + 1;\n    float4 _2025 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2026 = _2025.x;\n    int _2032 = int(_741.fa_counts.w + 0.5) - 1;\n    int _2036 = int(_1995.z);\n    float3 _2301;\n    for (int k = 0; k < _1999; k++)\n    {\n        int _2049 = _2036 + k;\n        int param_3 = _2020 + (_2049 >> 2);\n        int _2066 = (_2009 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2049 & 3]) * 7);\n        int param_4 = _2066 + 6;\n        float4 _2071 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2071.w + 0.5) >> _2032) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2066;\n        float4 _2086 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2066 + 1;\n        float4 _2091 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2066 + 2;\n        float4 _2096 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2099 = _2086.xyz;\n        float _2104 = dot(_2099, world_pos) + _2086.w;\n        float3 _2106 = _2091.xyz;\n        float _2111 = dot(_2106, world_pos) + _2091.w;\n        float3 _2113 = _2096.xyz;\n        float _2118 = dot(_2113, world_pos) + _2096.w;\n        bool _2123 = abs(_2104) > 0.5;\n        bool _2131;\n        if (!_2123)\n        {\n            _2131 = abs(_2111) > 0.5;\n        }\n        else\n        {\n            _2131 = _2123;\n        }\n        bool _2139;\n        if (!_2131)\n        {\n            _2139 = abs(_2118) > 0.5;\n        }\n        else\n        {\n            _2139 = _2131;\n        }\n        if (_2139)\n        {\n            continue;\n        }\n        float _2154 = fast::clamp(dot(geo_normal, fast::normalize(_2113)) * _2071.z, 0.0, 1.0);\n        if (_2154 <= 0.0)\n        {\n            continue;\n        }\n        float _2174 = (fast::clamp((0.5 - abs(_2118)) * 10.0, 0.0, 1.0) * _2154) * _2071.x;\n        float2 _2182 = float2(_2104 + 0.5, 0.5 - _2111);\n        float2 _2192 = float2(dot(_2099, _1988), dot(_2106, _1988));\n        float2 _2202 = float2(dot(_2099, _1991), dot(_2106, _1991));\n        int param_8 = _2066 + 5;\n        float4 _2207 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2066 + 3;\n        float4 _2212 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2066 + 4;\n        float4 _2217 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2207.xyz;\n        bool _2227 = _2212.z > _2212.x;\n        if (_2227)\n        {\n            float4 param_11 = _2212;\n            float2 param_12 = _2182;\n            float2 param_13 = _2016;\n            float2 param_14 = _2192;\n            float2 param_15 = _2202;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2026 > 0.5) && (_2026 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2253 = fa_dc_to_linear(param_16);\n                float4 _12092 = tx;\n                _12092.x = _2253.x;\n                _12092.y = _2253.y;\n                _12092.z = _2253.z;\n                tx = _12092;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2174 * tex_a) * _2207.w, 0.0, 1.0)));\n        if (_2217.z > _2217.x)\n        {\n            float4 param_17 = _2217;\n            float2 param_18 = _2182;\n            float2 param_19 = _2016;\n            float2 param_20 = _2192;\n            float2 param_21 = _2202;\n            float4 _2297 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2026 > 1.5)\n            {\n                float3 param_22 = _2297.xyz;\n                float3 _2307 = fa_dc_to_srgb(param_22);\n                _2301 = _2307;\n            }\n            else\n            {\n                _2301 = _2297.xyz;\n            }\n            float3 _2316 = (_2301 * 2.0) - float3(1.0);\n            float2 _2321 = _2316.xy * _2071.y;\n            float3 _2343 = (fast::normalize(_2099) * _2321.x) + (fast::normalize(_2106) * _2321.y);\n            float3 _2346 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2346, fast::normalize((_2346 * fast::max(_2316.z, 0.0500000007450580596923828125)) + (_2343 - (_2346 * dot(_2346, _2343)))), float3(fast::clamp(_2174 * (_2227 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _9311 = ix < org.x;\n    bool _9320;\n    if (!_9311)\n    {\n        _9320 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9320 = _9311;\n    }\n    bool _9328;\n    if (!_9320)\n    {\n        _9328 = iz < org.y;\n    }\n    else\n    {\n        _9328 = _9320;\n    }\n    bool _9337;\n    if (!_9328)\n    {\n        _9337 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9337 = _9328;\n    }\n    if (_9337)\n    {\n        return 0.0;\n    }\n    int _9347 = ((ix & 31) * 32) + (iz & 31);\n    int _9352 = base + (_9347 >> 2);\n    float4 _9363 = fa_light_tex.read(uint2(int2(_9352 & 1023, _9352 >> 10)), 0);\n    int _9366 = _9347 & 3;\n    float _9370;\n    if (_9366 == 0)\n    {\n        _9370 = _9363.x;\n    }\n    else\n    {\n        float _9378;\n        if (_9366 == 1)\n        {\n            _9378 = _9363.y;\n        }\n        else\n        {\n            float _9386;\n            if (_9366 == 2)\n            {\n                _9386 = _9363.z;\n            }\n            else\n            {\n                _9386 = _9363.w;\n            }\n            _9378 = _9386;\n        }\n        _9370 = _9378;\n    }\n    return float(y < (_9370 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_741.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _9416 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _9421 = _9416.xz - float2(0.5);\n    float2 _9424 = floor(_9421);\n    float2 _9428 = _9421 - _9424;\n    int _9432 = int(_9424.x);\n    int _9436 = int(_9424.y);\n    int _9440 = int(_741.fa_weather3.x);\n    int2 _9448 = int2(int(_741.fa_weather3.y), int(_741.fa_weather3.z));\n    int param = _9432;\n    int param_1 = _9436;\n    float _9456 = _9416.y;\n    float param_2 = _9456;\n    int param_3 = _9440;\n    int2 param_4 = _9448;\n    int _9464 = _9432 + 1;\n    int param_5 = _9464;\n    int param_6 = _9436;\n    float param_7 = _9456;\n    int param_8 = _9440;\n    int2 param_9 = _9448;\n    int _9478 = _9436 + 1;\n    int param_10 = _9432;\n    int param_11 = _9478;\n    float param_12 = _9456;\n    int param_13 = _9440;\n    int2 param_14 = _9448;\n    int param_15 = _9464;\n    int param_16 = _9478;\n    float param_17 = _9456;\n    int param_18 = _9440;\n    int2 param_19 = _9448;\n    float _9508 = _9428.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _9508), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _9508), _9428.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _741)\n{\n    return _741.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _9098 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _9108 = _9098 + float3(dot(_9098, _9098.yzx + float3(33.3300018310546875)));\n    return fract((_9108.x + _9108.y) * _9108.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _9122 = floor(p);\n    float2 _9125 = fract(p);\n    float2 _9133 = (_9125 * _9125) * (float2(3.0) - (_9125 * 2.0));\n    float2 _9138 = mod(_9122, float2(period));\n    float2 _9145 = mod(_9122 + float2(1.0), float2(period));\n    float2 param = _9138;\n    float2 param_1 = float2(_9145.x, _9138.y);\n    float _9157 = _9133.x;\n    float2 param_2 = float2(_9138.x, _9145.y);\n    float2 param_3 = _9145;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9157), mix(fa_hash21(param_2), fa_hash21(param_3), _9157), _9133.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _741)\n{\n    float _9200 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9200 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _9208 = xz * 3.0;\n    float2 _9214 = mod(floor(_9208), float2(3840.0));\n    float2 param = _9214 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _9232 = fract(_9208) - float2(0.5);\n    float2 param_1 = _9214 + float2(3.0);\n    float2 param_2 = _9214 + float2(29.0);\n    float2 _9250 = _9232 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _9214 + float2(17.0);\n    float _9262 = fract((_741.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _9265 = length(_9250);\n    float _9270 = _9265 - (_9262 * 0.3499999940395355224609375);\n    return (_9250 / float2(fast::max(_9265, 9.9999997473787516355514526367188e-05))) * ((sin(_9270 * 70.0) * (((1.0 - _9262) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9270)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_9232.x), abs(_9232.y))))) * _9200);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _9524 = fast::clamp(_741.fa_weather.x, 0.0, 1.0);\n    float wet = _9524;\n    float _9528 = fast::clamp(_741.fa_weather.y, 0.0, 1.0);\n    float snow = _9528;\n    float _9532 = fast::clamp(_741.fa_weather.w, 0.0, 1.0);\n    float pud = _9532;\n    if (((_9524 <= 0.0) && (_9528 <= 0.0)) && (_9532 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9550 = 1.0 - fa_shelter(param, _741, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _9552 = wet;\n    float _9553 = _9552 * _9550;\n    wet = _9553;\n    float _9555 = snow;\n    float _9556 = _9555 * _9550;\n    snow = _9556;\n    float _9558 = pud;\n    float _9559 = _9558 * _9550;\n    pud = _9559;\n    if (((_9553 <= 0.0) && (_9556 <= 0.0)) && (_9559 <= 0.0))\n    {\n        return;\n    }\n    float3 _9574 = s.normal;\n    float _9578 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_9574).y);\n    float _9581 = s.metallic;\n    float _9583 = 1.0 - fast::clamp(_9581, 0.0, 1.0);\n    float _9587 = 1.0 - _9578;\n    float _9588 = wet * _9587;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9588) * _9583));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _9588);\n    float _9611 = (0.300000011920928955078125 * _9588) * _9583;\n    if (_9611 > s.clearcoat)\n    {\n        s.clearcoat = _9611;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9624;\n    if (pud > 0.0)\n    {\n        _9624 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9624 = 0.0;\n    }\n    if (_9624 > 0.0)\n    {\n        float2 _9642 = fa_world_pos.xz + fa_weather_origin(_741);\n        float2 param_1 = _9642 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_9642 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9675 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9624) * _9587;\n        if (_9675 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_9675));\n            float _9690 = fast::clamp(_741.fa_weather2.x, 0.0, 1.0);\n            if (_9690 > 0.0)\n            {\n                float2 param_5 = _9642;\n                float param_6 = _9690;\n                float param_7 = fa_footprint;\n                float2 _9702 = fa_ripples(param_5, param_6, param_7, _741);\n                n += (float3(_9702.x, 0.0, _9702.y) * _9675);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9675));\n            s.metallic *= (1.0 - _9675);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9675);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9675);\n            s.clearcoat = fast::max(s.clearcoat, _9675);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_741.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_9578 * 0.949999988079071044921875));\n    s.metallic *= _9587;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9578);\n    s.clearcoat *= _9587;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _5393 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5401 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5404 = int(_5393);\n    int _5407 = int(_5401);\n    float _5417 = _5401 - float(_5407);\n    int _5471 = (_5404 * 9) + _5407;\n    int _5491 = ((_5404 + 1) * 9) + _5407;\n    return mix(mix(_5467[_5471], _5467[_5471 + 1], _5417), mix(_5467[_5491], _5467[_5491 + 1], _5417), _5393 - float(_5404));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11900 = false;\n    float _11901 = 1.0;\n    float _11902 = 1.0;\n    float _11903 = 1.0;\n    float _11904 = 0.0;\n    float _11905 = 0.0;\n    float _11906 = 0.0;\n    float _11907 = 0.0;\n    float _11909 = 1.0;\n    bool _11910 = false;\n    float3 _11911 = float3(0.0);\n    float _11912 = 1.0;\n    float _11913 = 1.0;\n    float _11914 = 1.0;\n    float _11915 = 0.0;\n    float _11916 = 0.0;\n    float3 _11917 = float3(1.0, 0.0, 0.0);\n    float3 _11918 = float3(0.0, 0.0, 1.0);\n    float _11919 = 1.0;\n    float _11920 = 1.0;\n    bool _11921 = false;\n    float _11922 = 0.0;\n    float3 _11923 = float3(1.0, 0.0, 0.0);\n    float _11924 = 0.0;\n    float _11925 = 0.0;\n    float3 _11926 = float3(1.0);\n    float _11927 = 0.0;\n    float _5551 = fast::clamp(s.specular, 0.0, 1.0);\n    float _5555 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _5560 = (_5551 != 1.0) || (_5555 != 1.5);\n    bool _5569;\n    if (!_5560)\n    {\n        _5569 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _5569 = _5560;\n    }\n    if (_5569)\n    {\n        float _5577 = (_5555 - 1.0) / (_5555 + 1.0);\n        f0 = mix(fast::min(float3(_5577 * _5577) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _5551, s.albedo, float3(metallic));\n        _11901 = mix(_5551, 1.0, metallic);\n        _11900 = true;\n    }\n    float _5604 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_5604 > 0.0)\n    {\n        float _5612 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11904 = _5604;\n        _11905 = _5612;\n        float _5619 = _5612 * _5612;\n        _11906 = _5619;\n        _11907 = _5619 * _5619;\n        float _5631 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11909 = _5631;\n        _11902 = 1.0 - (_5604 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _5631, 0.0, 1.0), 5.0))));\n        _11900 = true;\n    }\n    float3 _5650 = fast::max(s.sheen_color, float3(0.0));\n    float _5659 = fast::max(_5650.x, fast::max(_5650.y, _5650.z));\n    if (_5659 > 0.0)\n    {\n        float _5667 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11910 = true;\n        _11911 = _5650;\n        _11912 = _5667;\n        _11913 = _5667 * _5667;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5667;\n        float _5684 = fa_sheen_albedo(param, param_1);\n        _11915 = _5684;\n        _11914 = 1.0 - fast::min(_5659 * _5684, 1.0);\n        _11900 = true;\n    }\n    _11903 = _11902 * _11914;\n    float _5703 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_5703 != 0.0)\n    {\n        float3 _5718 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5718;\n        if (dot(_5718, _5718) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5734 = t;\n        float3 _5735 = fast::normalize(_5734);\n        t = _5735;\n        float3 _5760 = fast::normalize((_5735 * cos(s.anisotropy_rotation)) + ((cross(n, _5735) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11917 = _5760;\n        _11918 = cross(n, _5760);\n        float _5770 = roughness * roughness;\n        float _5776 = mix(_5770, 1.0, _5703 * _5703);\n        bool _5778 = _5703 > 0.0;\n        _11919 = _5778 ? _5776 : _5770;\n        _11920 = _5778 ? _5770 : _5776;\n        _11916 = _5703;\n        _11900 = true;\n    }\n    float _5795 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_5795 > 0.0)\n    {\n        float3 _5810 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5810;\n        if (dot(_5810, _5810) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _5825 = t_1;\n        float3 _5826 = fast::normalize(_5825);\n        t_1 = _5826;\n        float3 _5835 = cross(n, _5826) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11923 = fast::normalize((t_1 * s.hair_flow.x) + (_5835 * s.hair_flow.y));\n        }\n        else\n        {\n            _11923 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_5835 * sin(s.anisotropy_rotation)));\n        }\n        _11921 = true;\n        _11922 = _5795;\n        _11924 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11925 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11926 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11927 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _5795;\n        _11900 = true;\n    }\n    return FaLayers{ short(_11900), _11901, _11902, _11903, _11904, _11905, _11906, _11907, i.world_normal, _11909, short(_11910), _11911, _11912, _11913, _11914, _11915, _11916, _11917, _11918, _11919, _11920, short(_11921), _11922, _11923, _11924, _11925, _11926, _11927 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _741, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_741.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _4548 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _4548;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _741)\n{\n    return 1.0 + (3.0 * fast::clamp(_741.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _741, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5204 = (1.0 - _741.fa_rpa_tile.w) - _741.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _5209 = _741.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_5204 > 0.0005000000237487256526947021484375)\n    {\n        if (_5209)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _741.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _741, fa_env_smp, fa_probe_atlas) * _5204;\n            }\n        }\n        else\n        {\n            amb = _741.fa_ambient.xyz * _5204;\n        }\n    }\n    bool _5260 = _741.fa_rpa_tile.w > 0.0;\n    if (_5260)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _741.fa_rpa_tile.xy;\n            float param_4 = _741.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _741, fa_env_smp, fa_probe_atlas) * _741.fa_rpa_tile.w);\n        }\n    }\n    bool _5291 = _741.fa_rpb_tile.w > 0.0;\n    if (_5291)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _741.fa_rpb_tile.xy;\n            float param_7 = _741.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _741, fa_env_smp, fa_probe_atlas) * _741.fa_rpb_tile.w);\n        }\n    }\n    if ((_5209 || _5260) || _5291)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_741);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _4568 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4571 = _4568.x;\n    float _4573 = _4568.z;\n    float2 e = float2(_4571, _4573);\n    if (_4568.y < 0.0)\n    {\n        e = float2((1.0 - abs(_4573)) * ((_4571 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4571)) * ((_4573 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _9791 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _9796 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _9801 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _9806 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _9809 = _9806.z < 0.5;\n    bool _9817;\n    if (!_9809)\n    {\n        _9817 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _9817 = _9809;\n    }\n    if (_9817)\n    {\n        return float3(0.0);\n    }\n    float _9824 = fast::max(_9791.w, 9.9999997473787516355514526367188e-05);\n    float3 _9827 = _9796.xyz;\n    float3 _9831 = _9791.xyz;\n    float3 _9835 = (fa_world_pos - _9831) / float3(_9824);\n    float3 _9844 = fast::min(_9835 + float3(0.5), (_9827 - float3(0.5)) - _9835);\n    float _9853 = fast::min(_9844.x, fast::min(_9844.y, _9844.z));\n    if (!(_9853 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _9868 = _9827 - float3(1.0);\n    float3 _9869 = fast::clamp(_9835, float3(0.0), _9868);\n    float3 _9877 = fast::min(floor(_9869), fast::max(_9827 - float3(2.0), float3(0.0)));\n    float3 _9881 = _9869 - _9877;\n    float3 _9892 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9824));\n    int _9897 = int(_9801.y + 0.5);\n    float _9902 = 0.3257350027561187744140625 * n.y;\n    float _9906 = 0.3257350027561187744140625 * n.z;\n    float _9910 = 0.3257350027561187744140625 * n.x;\n    float _9917 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9924 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9933 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9940 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9953 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9960 = 8 + int(_9806.w);\n    float _9987;\n    float _10000;\n    float _10014;\n    for (int k = 0; k < _9960; k++)\n    {\n        float _9973 = float(k & 1);\n        float _9977 = float((k >> 1) & 1);\n        float _9981 = float((k >> 2) & 1);\n        if (_9973 > 0.5)\n        {\n            _9987 = _9881.x;\n        }\n        else\n        {\n            _9987 = 1.0 - _9881.x;\n        }\n        if (_9977 > 0.5)\n        {\n            _10000 = _9881.y;\n        }\n        else\n        {\n            _10000 = 1.0 - _9881.y;\n        }\n        if (_9981 > 0.5)\n        {\n            _10014 = _9881.z;\n        }\n        else\n        {\n            _10014 = 1.0 - _9881.z;\n        }\n        float _10024 = (_9987 * _10000) * _10014;\n        if (!(_10024 > 0.0))\n        {\n            continue;\n        }\n        float3 _10037 = fast::min(_9877 + float3(_9973, _9977, _9981), _9868);\n        int _10057 = int(((_9801.x + _10037.x) + (_9796.x * (_10037.y + (_9796.y * _10037.z)))) + 0.5);\n        float2 _10072 = float2(float(_10057 % _9897) * 10.0, 1024.0 + (float(_10057 / _9897) * 11.0));\n        float2 param_4 = _10072 + float2(9.5, 10.5);\n        float4 _10080 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _10083 = _10080.y < 0.5;\n        bool _10092;\n        if (!_10083)\n        {\n            _10092 = _10080.x > _9806.y;\n        }\n        else\n        {\n            _10092 = _10083;\n        }\n        if (_10092)\n        {\n            continue;\n        }\n        float3 _10104 = _9892 - (_9831 + (_10037 * _9824));\n        float _10107 = length(_10104);\n        float3 _10113 = _10104 / float3(fast::max(_10107, 9.9999997473787516355514526367188e-05));\n        float _10123 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_10113, n) + 1.0) * 0.5);\n        float w = _10024 * (_10123 * _10123);\n        float3 param_5 = _10113;\n        float2 param_6 = (_10072 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _10142 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _10149 = _10107 / fast::max(_9801.z, 9.9999997473787516355514526367188e-05);\n        float _10152 = _10142.x;\n        if (_10149 > _10152)\n        {\n            float _10165 = fast::max(_10142.y - (_10152 * _10152), 0.0);\n            float _10170 = _10149 - _10152;\n            float _10179 = _10165 / fast::max(_10165 + (_10170 * _10170), 9.9999999600419720025001879548654e-13);\n            w *= ((_10179 * _10179) * _10179);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _10072 + float2(0.5, 10.5);\n        float2 param_8 = _10072 + float2(1.5, 10.5);\n        float2 param_9 = _10072 + float2(2.5, 10.5);\n        float2 param_10 = _10072 + float2(3.5, 10.5);\n        float2 param_11 = _10072 + float2(4.5, 10.5);\n        float2 param_12 = _10072 + float2(5.5, 10.5);\n        float2 param_13 = _10072 + float2(6.5, 10.5);\n        float2 param_14 = _10072 + float2(7.5, 10.5);\n        float2 param_15 = _10072 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9902)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9906)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9910)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9917)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9924)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9933)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9940)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9953)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_9853 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10303;\n    if (_741.fa_gi.z > 0.5)\n    {\n        _10303 = _9806.x;\n    }\n    else\n    {\n        _10303 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_9801.w * _10303);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _10324 = _741.fa_stereo_px.x > 0.0;\n    bool _10332;\n    if (_10324)\n    {\n        _10332 = gl_FragCoord.x >= _741.fa_stereo_px.x;\n    }\n    else\n    {\n        _10332 = _10324;\n    }\n    float4 _10333;\n    if (_10332)\n    {\n        _10333 = _741.fa_camera_pos_r;\n    }\n    else\n    {\n        _10333 = _741.fa_camera_pos;\n    }\n    float3 _10345 = fast::normalize(_10333.xyz - fa_world_pos);\n    int _10350 = int(_741.fa_gi.x + 0.5);\n    int _10355 = int(_741.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10355) && (k < 8); k++)\n    {\n        int param = _10350 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10345;\n        float3 _10380 = fa_gi_grid(param, param_1, param_2, param_3, _741, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _10385 = param_3 * left;\n        acc += (_10380 * _10385);\n        left -= _10385;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_741.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10414 = fa_gi_light(param, param_1, _741, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _10414;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _741, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_741.fa_gi_px.x > 0.5)\n    {\n        float4 _10456 = float4(fa_world_pos, 1.0);\n        float2 _10475 = float2(dot(_741.fa_ct_vpx, _10456), dot(_741.fa_ct_vpy, _10456)) / float2(fast::max(dot(_741.fa_ct_vpw, _10456), 9.9999997473787516355514526367188e-05));\n        float _10484;\n        if (_741.fa_ct_a.y > 0.5)\n        {\n            _10484 = (_10475.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10484 = 0.5 - (_10475.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_10475.x * 0.5) + 0.5, _10484) * _741.fa_ct_a.zw), int2(0), int2(_741.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_741.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _741.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _741, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_741.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _741, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_741.fa_cl_info.x) + int(_741.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _741, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _741)\n{\n    return li * ((_741.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _741) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _7382;\n    if (fa_lm.z > 0.5)\n    {\n        _7382 = 0.0;\n    }\n    else\n    {\n        _7382 = 1.0 - fast::clamp(_741.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _7393 = _7382 < 1.0;\n    bool _7399;\n    if (_7393)\n    {\n        int param = li;\n        _7399 = fa_light_baked(param, _741, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _7399 = _7393;\n    }\n    return _7399 ? _7382 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _741) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _741);\n    float3 _7620 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _7626;\n    if (fa_light_type(param_2, _741, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _7626 = fast::normalize(_7620);\n    }\n    else\n    {\n        _7626 = fast::normalize(_7620 - world_pos);\n    }\n    float3 _7641;\n    if (dot(gn, _7626) < 0.0)\n    {\n        _7641 = -gn;\n    }\n    else\n    {\n        _7641 = gn;\n    }\n    return _7641;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _927 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _940 = (c - (ru * hx)) - p;\n        float3 _946 = ru * (2.0 * hx);\n        float _952 = fast::max(dot(_946, _946), 9.9999999392252902907785028219223e-09);\n        float _956 = dot(_940, _946);\n        float t = fast::clamp((-_956) / _952, 0.0, 1.0);\n        if (_927)\n        {\n            float _971 = dot(r, _946);\n            float _977 = _952 - (_971 * _971);\n            if (abs(_977) > (9.9999997473787516355514526367188e-06 * _952))\n            {\n                t = fast::clamp(((dot(r, _940) * _971) - _956) / _977, 0.0, 1.0);\n            }\n        }\n        return (p + _940) + (_946 * t);\n    }\n    float3 q = p;\n    float _1009 = dot(r, axis);\n    bool _1017;\n    if (_927)\n    {\n        _1017 = abs(_1009) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1017 = _927;\n    }\n    if (_1017)\n    {\n        float _1027 = dot(c - p, axis) / _1009;\n        if (_1027 > 0.0)\n        {\n            q = p + (r * _1027);\n        }\n    }\n    float3 _1040 = q - c;\n    float2 xy = float2(dot(_1040, ru), dot(_1040, uu));\n    if (shape > 0.5)\n    {\n        float _1055 = length(xy);\n        if (_1055 > hx)\n        {\n            xy *= (hx / _1055);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _691 = abs(d);\n    float _693 = _691.x;\n    float _695 = _691.y;\n    bool _696 = _693 >= _695;\n    bool _704;\n    if (_696)\n    {\n        _704 = _693 >= _691.z;\n    }\n    else\n    {\n        _704 = _696;\n    }\n    int _705;\n    if (_704)\n    {\n        _705 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _718;\n        if (_695 >= _691.z)\n        {\n            _718 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _718 = (d.z > 0.0) ? 4 : 5;\n        }\n        _705 = _718;\n    }\n    return _705;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _847 = dot(d, right);\n    float _851 = dot(d, up);\n    float _862;\n    if (((_847 * _847) + (_851 * _851)) > 1.0000000133514319600180897396058e-10)\n    {\n        _862 = precise::atan2(_851, _847) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _862 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_862 - floor(_862)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1093 = fa_light_base(param, _741);\n    bool _1097 = _741.fa_ambient.w > 4.5;\n    int param_1 = _1093;\n    float4 _1101 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1093 + 1;\n    float4 _1106 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1109 = _1106.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1119 = _1097 && (_1109 > 2.5);\n    fa_light_is_area = _1119;\n    bool _1121 = _1109 < 0.5;\n    float3 l;\n    if (_1121)\n    {\n        l = fast::normalize(_1101.xyz);\n        if (_1097)\n        {\n            int param_3 = _1093 + 6;\n            float4 _1135 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1135.z > 0.5)\n            {\n                int param_4 = _1093 + 4;\n                float4 _1145 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1093 + 5;\n                float4 _1150 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1135.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1145.xyz) * _1145.w, (-dot(world_pos, _1150.xyz)) * _1150.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1180 = _1101.xyz;\n        float3 _1182 = _1180 - world_pos;\n        float3 to_light = _1182;\n        float _1185 = length(_1182);\n        float reach = _1185;\n        bool front = true;\n        if (_1119)\n        {\n            int param_8 = _1093 + 7;\n            reach = fast::max(_1185 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1093 + 4;\n            float4 _1209 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1093 + 5;\n            float4 _1214 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1093 + 6;\n            float4 _1219 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1220 = _1219.w;\n            int param_12 = _1093 + 2;\n            float3 _1227 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1229 = _1220 > 1.5;\n            bool _1237;\n            if (!_1229)\n            {\n                _1237 = dot(_1227, to_light) < 0.0;\n            }\n            else\n            {\n                _1237 = _1229;\n            }\n            front = _1237;\n            float3 r = float3(0.0);\n            bool _1244 = _741.fa_stereo_px.x > 0.0;\n            bool _1255;\n            if (_1244)\n            {\n                _1255 = gl_FragCoord.x >= _741.fa_stereo_px.x;\n            }\n            else\n            {\n                _1255 = _1244;\n            }\n            float4 _1256;\n            if (_1255)\n            {\n                _1256 = _741.fa_camera_pos_r;\n            }\n            else\n            {\n                _1256 = _741.fa_camera_pos;\n            }\n            float3 _1269 = _1256.xyz - world_pos;\n            bool _1273 = dot(n, n) > 0.5;\n            bool _1281;\n            if (_1273)\n            {\n                _1281 = dot(_1269, _1269) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1281 = _1273;\n            }\n            if (_1281)\n            {\n                r = reflect(-fast::normalize(_1269), fast::normalize(n));\n            }\n            float3 param_13 = _1180;\n            float3 param_14 = _1227;\n            float3 param_15 = _1209.xyz;\n            float3 param_16 = _1214.xyz;\n            float param_17 = _1209.w;\n            float param_18 = _1214.w;\n            float param_19 = _1220;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1317 = length(to_light);\n        dist = _1317;\n        l = to_light / float3(fast::max(_1317, 9.9999997473787516355514526367188e-05));\n        float _1331 = reach / fast::max(_1101.w, 0.001000000047497451305389404296875);\n        float _1337 = fast::clamp(1.0 - (_1331 * _1331), 0.0, 1.0);\n        float _1339;\n        if (front)\n        {\n            _1339 = _1337 * _1337;\n        }\n        else\n        {\n            _1339 = 0.0;\n        }\n        atten = _1339;\n        bool _1350 = _1109 < 2.5;\n        if ((_1109 > 1.5) && _1350)\n        {\n            int param_22 = _1093 + 2;\n            float4 _1358 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1368 = _1358.w;\n            int param_23 = _1093 + 3;\n            float4 _1373 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1374 = _1373.x;\n            float cos_inner = _1374;\n            if (_1374 > 1.5)\n            {\n                cos_inner = mix(_1368, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1368, cos_inner, dot(-l, fast::normalize(_1358.xyz)));\n        }\n        if (_1097 && (_1109 < 1.5))\n        {\n            int param_24 = _1093 + 6;\n            float4 _1398 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1398.z > 0.5)\n            {\n                float3 _1406 = -to_light;\n                int param_25 = _1093 + 4;\n                int param_26 = _1093 + 5;\n                float3 _1420 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1424 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1433 = float3(dot(_1406, _1420), dot(_1406, _1424), dot(_1406, cross(_1420, _1424)));\n                float3 param_27 = _1433;\n                int _1437 = fa_cube_face(param_27);\n                int param_28 = _1437;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1464 = float2(dot(_1433, cross(param_29, param_30)), dot(_1433, param_30)) / float2(fast::max(dot(_1433, param_29), 9.9999997473787516355514526367188e-05));\n                int _1468 = _1437 / 3;\n                float2 param_31 = _1398.xy + (float2(float(_1437 - (_1468 * 3)), float(_1468)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1464.x), 0.5 - (0.5 * _1464.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1093 + 7;\n            float4 _1498 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1498.z > 0.5)\n            {\n                int param_34 = _1093 + 2;\n                int param_35 = _1093 + 4;\n                int param_36 = _1093 + 5;\n                float2 param_37 = _1498.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1097 && _1350)\n            {\n                int param_42 = _1093 + 6;\n                float4 _1545 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1093 + 7;\n                float4 _1550 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1553 = _1545.z > 0.5;\n                bool _1560;\n                if (!_1553)\n                {\n                    _1560 = _1550.z > 0.5;\n                }\n                else\n                {\n                    _1560 = _1553;\n                }\n                if (_1560)\n                {\n                    int param_44 = _1093 + 2;\n                    float4 _1567 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1571 = fast::normalize(_1567.xyz);\n                    int param_45 = _1093 + 4;\n                    float4 _1576 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1093 + 5;\n                    float4 _1581 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1553)\n                    {\n                        float3 _1589 = -to_light;\n                        float _1596 = _1567.w;\n                        float _1612 = 0.5 / fast::max(dot(_1589, _1571) * (sqrt(fast::max(1.0 - (_1596 * _1596), 0.0)) / fast::max(_1596, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1545.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1589, _1576.xyz) * _1612), 0.5 - (dot(_1589, _1581.xyz) * _1612));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1550.z > 0.5)\n                    {\n                        float2 param_49 = _1550.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1571;\n                        float3 param_52 = _1576.xyz;\n                        float3 param_53 = _1581.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11888 = _1106.xyz * atten;\n    if (_1097)\n    {\n        _11888 *= fa_light_tint;\n    }\n    int _1681;\n    if (_1121)\n    {\n        _1681 = 0;\n    }\n    else\n    {\n        _1681 = ((_1109 > 1.5) && (_1109 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11888, atten, 1.0, dist, _1681 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2435)\n{\n    float _2425;\n    if (i == 0)\n    {\n        _2425 = _2435.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2441;\n        if (i == 1)\n        {\n            _2441 = _2435.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2449;\n            if (i == 2)\n            {\n                _2449 = _2435.fa_shadow_split.z;\n            }\n            else\n            {\n                _2449 = _2435.fa_shadow_split.w;\n            }\n            _2441 = _2449;\n        }\n        _2425 = _2441;\n    }\n    return _2425;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2482 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2486;\n    if (conv.x < 0.5)\n    {\n        _2486 = _2482;\n    }\n    else\n    {\n        _2486 = (conv.y * conv.z) / (conv.z - (_2482 * (conv.z - conv.y)));\n    }\n    return _2486;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _741, thread float4& gl_FragCoord)\n{\n    float _2386;\n    if (gl_FragCoord.x >= _741.fa_stereo_px.x)\n    {\n        _2386 = _741.fa_stereo_px.x;\n    }\n    else\n    {\n        _2386 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2386, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, constant fa_mesh_fs_params& _741, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2435, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2532 = fa_shadow_noise(_741, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2538 = float2(cos(_2532), sin(_2532));\n    float2 dir = _2538;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2547;\n        if (k < 0.0)\n        {\n            _2547 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2547 = k;\n        }\n        float _2566 = fast::clamp((_2547 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2585 = sqrt((float(i) + 0.5) * 0.0625) * _2566;\n            float2 param_3 = uv + (dir * (_2435.fa_shadow_bias.zw * _2585));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2599 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2599 < (zr - (_2585 * plane)))\n            {\n                sum += _2599;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2627 = sum / cnt;\n        float _2637;\n        if (k < 0.0)\n        {\n            _2637 = (-k) / fast::max(_2627, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2637 = k;\n        }\n        radius = fast::clamp(((fast::max(zr - _2627, 0.0) * unit) * _2637) / texel_m, 1.5, 16.0);\n        dir = _2538;\n    }\n    float lit = 0.0;\n    int _2663 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2663; i_1++)\n    {\n        float _2682 = sqrt((float(i_1) + 0.5) / float(_2663)) * radius;\n        float2 param_7 = uv + (dir * (_2435.fa_shadow_bias.zw * _2682));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2682 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2663);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_cascade(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _741, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2435, texture2d<float> fa_shadow_tex)\n{\n    float _2728 = fast::max(_2435.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2733 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2739 = sqrt(1.0 - (_2733 * _2733));\n    float _2747 = fast::min(_2739 / fast::max(_2733, 0.20000000298023223876953125), 4.0);\n    float _2752;\n    if (_2435.fa_shadow_bias.y > 0.0)\n    {\n        _2752 = _2435.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2752 = 1.5 * _2435.fa_shadow_info[ci].x;\n    }\n    float4 _2777 = _2435.fa_shadow_mat[ci] * float4(world + (n * (_2752 * _2739)), 1.0);\n    float _2784 = _2777.x;\n    bool _2787 = _2784 < _2435.fa_shadow_rect[ci].x;\n    bool _2796;\n    if (!_2787)\n    {\n        _2796 = _2784 > _2435.fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2796 = _2787;\n    }\n    bool _2805;\n    if (!_2796)\n    {\n        _2805 = _2777.y < _2435.fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2805 = _2796;\n    }\n    bool _2814;\n    if (!_2805)\n    {\n        _2814 = _2777.y > _2435.fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2814 = _2805;\n    }\n    bool _2821;\n    if (!_2814)\n    {\n        _2821 = _2777.z > 1.0;\n    }\n    else\n    {\n        _2821 = _2814;\n    }\n    if (_2821)\n    {\n        return -1.0;\n    }\n    float _2829;\n    if (_2435.fa_shadow_bias.x > 0.0)\n    {\n        _2829 = _2435.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2829 = 1.5 * _2435.fa_shadow_info[ci].x;\n    }\n    float2 param = _2777.xy;\n    float4 param_1 = _2435.fa_shadow_rect[ci];\n    float param_2 = _2777.z - ((_2829 * (1.0 + (0.5 * _2747))) / _2728);\n    float param_3 = _2435.fa_shadow_info[ci].x;\n    float param_4 = _2728;\n    float param_5 = _2728 * 0.25;\n    float param_6 = ((_2435.fa_shadow_info[ci].x * fast::min(_2747, 3.0)) * 0.5) / _2728;\n    float3 param_7 = float3(0.0);\n    int param_8 = int(_2435.fa_shadow_cfg.z + 0.5);\n    float param_9 = _2435.fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9, _741, fa_shadow_smp, gl_FragCoord, _2435, fa_shadow_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _741, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2435, texture2d<float> fa_shadow_tex)\n{\n    if (_741.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3207 = int(_2435.fa_shadow_cfg.x + 0.5);\n    if (_3207 < 1)\n    {\n        return 1.0;\n    }\n    float _3222 = dot(world - _2435.fa_shadow_eye.xyz, _2435.fa_shadow_fwd.xyz);\n    int param = _3207 - 1;\n    if (_3222 > fa_shadow_split_at(param, _2435))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3234 = _3207 > 1;\n    bool _3241;\n    if (_3234)\n    {\n        _3241 = _3222 > _2435.fa_shadow_split.x;\n    }\n    else\n    {\n        _3241 = _3234;\n    }\n    if (_3241)\n    {\n        ci = 1;\n    }\n    bool _3245 = _3207 > 2;\n    bool _3252;\n    if (_3245)\n    {\n        _3252 = _3222 > _2435.fa_shadow_split.y;\n    }\n    else\n    {\n        _3252 = _3245;\n    }\n    if (_3252)\n    {\n        ci = 2;\n    }\n    bool _3256 = _3207 > 3;\n    bool _3263;\n    if (_3256)\n    {\n        _3263 = _3222 > _2435.fa_shadow_split.z;\n    }\n    else\n    {\n        _3263 = _3256;\n    }\n    if (_3263)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3274 = min(_3207, 4);\n    float _3315;\n    for (int c = ci; c < _3274; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3294 = fa_shadow_cascade(param_1, param_2, param_3, param_4, _741, fa_shadow_smp, gl_FragCoord, _2435, fa_shadow_tex);\n        if (s >= 0.0)\n        {\n            s2 = _3294;\n            break;\n        }\n        if (_3294 < 0.0)\n        {\n            continue;\n        }\n        s = _3294;\n        ci = c;\n        if (_2435.fa_shadow_cfg.y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3315 = fa_shadow_split_at(param_5, _2435);\n            }\n            else\n            {\n                _3315 = _2435.fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3334 = _2435.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_6, _2435) - _3315, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = fast::clamp((_3222 - (fa_shadow_split_at(param_7, _2435) - _3334)) / _3334, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3366;\n        if ((ci + 1) < _3207)\n        {\n            _3366 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3366 = 1.0;\n        }\n        s = mix(s, _3366, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _741, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2435, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _3492 = _741.fa_ct_b.y > 0.5;\n    bool _3498;\n    if (_3492)\n    {\n        _3498 = _741.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _3498 = _3492;\n    }\n    if (_3498)\n    {\n        float _3512 = dot(_741.fa_ct_fwd.xyz, fa_world_pos) + _741.fa_ct_fwd.w;\n        float4 _3520 = float4(fa_world_pos, 1.0);\n        float _3526 = dot(_741.fa_ct_vpw, _3520);\n        if (_3526 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _3545 = float2(dot(_741.fa_ct_vpx, _3520), dot(_741.fa_ct_vpy, _3520)) / float2(_3526);\n            float _3550 = (_3545.x * 0.5) + 0.5;\n            float _3554;\n            if (_741.fa_ct_a.y > 0.5)\n            {\n                _3554 = (_3545.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3554 = 0.5 - (_3545.y * 0.5);\n            }\n            bool _3570 = _3550 >= 0.0;\n            bool _3576;\n            if (_3570)\n            {\n                _3576 = _3550 < 1.0;\n            }\n            else\n            {\n                _3576 = _3570;\n            }\n            bool _3582;\n            if (_3576)\n            {\n                _3582 = _3554 >= 0.0;\n            }\n            else\n            {\n                _3582 = _3576;\n            }\n            bool _3588;\n            if (_3582)\n            {\n                _3588 = _3554 < 1.0;\n            }\n            else\n            {\n                _3588 = _3582;\n            }\n            if (_3588)\n            {\n                int2 _3604 = clamp(int2(float2(_3550, _3554) * _741.fa_ct_a.zw), int2(0), int2(_741.fa_ct_a.zw) - int2(1));\n                float4 _3612 = fa_screen_tex.read(uint2(_3604), 0);\n                bool _3615 = _3612.w > 0.5;\n                bool _3631;\n                if (_3615)\n                {\n                    _3631 = abs(_3512 - _3612.x) <= (((0.00200000009499490261077880859375 * _3512) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3631 = _3615;\n                }\n                if (_3631)\n                {\n                    rt_hit = true;\n                    rt_vis = _3612.y;\n                    if (_741.fa_ct_b.y > 1.5)\n                    {\n                        float4 _3651 = fa_screen_tex.read(uint2((_3604 + int2(int(_741.fa_ct_a.z), 0))), 0);\n                        float _3652 = _3651.x;\n                        if (_3652 < 16777214.0)\n                        {\n                            float param = _3652;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3665 = _741.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _3665)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3, _741, fa_shadow_smp, gl_FragCoord, _2435, fa_shadow_tex);\n    }\n    if (rt_hit)\n    {\n        float _3683;\n        if (_3665)\n        {\n            _3683 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _3683 = rt_vis;\n        }\n        return _3683;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _3701 = clamp(p, int2(0), size - int2(1));\n    float4 _3708 = fa_screen_tex.read(uint2(_3701), 0);\n    bool _3711 = _3708.w > 0.5;\n    bool _3721;\n    if (_3711)\n    {\n        _3721 = abs(d - _3708.x) <= tol;\n    }\n    else\n    {\n        _3721 = _3711;\n    }\n    if (_3721)\n    {\n        best = fast::min(best, mod(floor(_3708.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3701;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2435, texture2d<float> fa_shadow_tex)\n{\n    bool _2887 = _741.fa_pbr.z < 0.5;\n    bool _2894;\n    if (!_2887)\n    {\n        _2894 = _2435.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _2894 = _2887;\n    }\n    if (_2894)\n    {\n        return 1.0;\n    }\n    int param = (int(_2435.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _2907 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _2908 = _2907.x;\n    if (_2908 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2917 = int(_2908 + 0.5);\n    int param_1 = _2917;\n    float4 _2921 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _2917 + 1;\n    float4 _2926 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _2929 = _2921.y;\n    if (_2929 > 0.0)\n    {\n        float _2946 = 1.0 - smoothstep(0.75 * _2929, _2929, length(world - _2435.fa_shadow_eye.xyz));\n        fade = _2946;\n        if (_2946 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2921.x > 1.5)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2970 = (_2917 + 2) + (face * 6);\n    int param_4 = _2970;\n    int param_5 = _2970 + 1;\n    int param_6 = _2970 + 3;\n    float4 _2984 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    int param_7 = _2970 + 4;\n    float4 _2989 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    int param_8 = _2970 + 5;\n    float4 _2994 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n    float _3006 = _2994.x * fast::max(dot(_2984, float4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3011 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3034 = fast::clamp(dot(n, _2984.xyz), -1.0, 1.0);\n    float _3053 = fast::min(sqrt(1.0 - (_3034 * _3034)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_2984, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3056 = _2926.y;\n    float _3058;\n    if (_3056 > 0.0)\n    {\n        _3058 = _3056;\n    }\n    else\n    {\n        _3058 = 1.5 * _3006;\n    }\n    float4 _3078 = float4(world + (n * (_3058 * sqrt(1.0 - (_3011 * _3011)))), 1.0);\n    float _3082 = dot(_2984, _3078);\n    float _3085 = _2994.y;\n    if (_3082 < _3085)\n    {\n        return 1.0;\n    }\n    float2 _3100 = float2(dot(fa_light_texel(param_4, fa_light_tex, fa_shadow_smp), _3078), dot(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp), _3078)) / float2(_3082);\n    float _3102 = _3100.x;\n    bool _3105 = _3102 < _2989.x;\n    bool _3114;\n    if (!_3105)\n    {\n        _3114 = _3102 > _2989.z;\n    }\n    else\n    {\n        _3114 = _3105;\n    }\n    bool _3123;\n    if (!_3114)\n    {\n        _3123 = _3100.y < _2989.y;\n    }\n    else\n    {\n        _3123 = _3114;\n    }\n    bool _3132;\n    if (!_3123)\n    {\n        _3132 = _3100.y > _2989.w;\n    }\n    else\n    {\n        _3132 = _3123;\n    }\n    if (_3132)\n    {\n        return 1.0;\n    }\n    float _3138 = _2926.x;\n    float _3140;\n    if (_3138 > 0.0)\n    {\n        _3140 = _3138;\n    }\n    else\n    {\n        _3140 = 1.5 * _3006;\n    }\n    float2 param_9 = _3100;\n    float4 param_10 = _2989;\n    float param_11 = _3082 - (_3140 * (1.0 + (0.5 * _3053)));\n    float param_12 = _3006;\n    float param_13 = 1.0;\n    float param_14 = _2994.z * 0.25;\n    float param_15 = (_3006 * fast::min(_3053, 3.0)) * 0.5;\n    float3 param_16 = float3(1.0, _3085, _2994.z);\n    int param_17 = int(_2921.z + 0.5);\n    float param_18 = _2921.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18, _741, fa_shadow_smp, gl_FragCoord, _2435, fa_shadow_tex), fade);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2435, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _4085 = _741.fa_ct_b.w > 0.5;\n    bool _4091;\n    if (_4085)\n    {\n        _4091 = _741.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4091 = _4085;\n    }\n    bool _4097;\n    if (_4091)\n    {\n        _4097 = _2435.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _4097 = _4091;\n    }\n    if (_4097)\n    {\n        int param = (int(_2435.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _4109 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _4110 = _4109.z;\n        if (_4110 > 0.5)\n        {\n            traced = true;\n            float _4123 = dot(_741.fa_ct_fwd.xyz, world) + _741.fa_ct_fwd.w;\n            float _4129 = ((0.00200000009499490261077880859375 * _4123) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _4135 = float4(world, 1.0);\n            float _4140 = dot(_741.fa_ct_vpw, _4135);\n            if (_4140 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _4157 = float2(dot(_741.fa_ct_vpx, _4135), dot(_741.fa_ct_vpy, _4135)) / float2(_4140);\n                float _4162 = (_4157.x * 0.5) + 0.5;\n                float _4166;\n                if (_741.fa_ct_a.y > 0.5)\n                {\n                    _4166 = (_4157.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4166 = 0.5 - (_4157.y * 0.5);\n                }\n                bool _4182 = _4162 >= 0.0;\n                bool _4188;\n                if (_4182)\n                {\n                    _4188 = _4162 < 1.0;\n                }\n                else\n                {\n                    _4188 = _4182;\n                }\n                bool _4194;\n                if (_4188)\n                {\n                    _4194 = _4166 >= 0.0;\n                }\n                else\n                {\n                    _4194 = _4188;\n                }\n                bool _4200;\n                if (_4194)\n                {\n                    _4200 = _4166 < 1.0;\n                }\n                else\n                {\n                    _4200 = _4194;\n                }\n                if (_4200)\n                {\n                    int2 _4207 = int2(_741.fa_ct_a.zw);\n                    int2 _4218 = clamp(int2(float2(_4162, _4166) * _741.fa_ct_a.zw), int2(0), _4207 - int2(1));\n                    bool _4221 = _4110 < 1.5;\n                    float _4222;\n                    if (_4221)\n                    {\n                        _4222 = 1.0;\n                    }\n                    else\n                    {\n                        _4222 = (_4110 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _4236 = fa_screen_tex.read(uint2(_4218), 0);\n                    bool _4239 = _4236.w > 0.5;\n                    bool _4249;\n                    if (_4239)\n                    {\n                        _4249 = abs(_4123 - _4236.x) <= _4129;\n                    }\n                    else\n                    {\n                        _4249 = _4239;\n                    }\n                    if (_4249)\n                    {\n                        best = mod(floor(_4236.z / _4222), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _4218;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4218 + int2(-1);\n                        int2 param_2 = _4207;\n                        float param_3 = _4123;\n                        float param_4 = _4129;\n                        float param_5 = _4222;\n                        float param_6 = best;\n                        float _4274 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4274;\n                        int2 param_7 = _4218 + int2(0, -1);\n                        int2 param_8 = _4207;\n                        float param_9 = _4123;\n                        float param_10 = _4129;\n                        float param_11 = _4222;\n                        float param_12 = _4274;\n                        float _4288 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4288;\n                        int2 param_13 = _4218 + int2(1, -1);\n                        int2 param_14 = _4207;\n                        float param_15 = _4123;\n                        float param_16 = _4129;\n                        float param_17 = _4222;\n                        float param_18 = _4288;\n                        float _4302 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4302;\n                        int2 param_19 = _4218 + int2(-1, 0);\n                        int2 param_20 = _4207;\n                        float param_21 = _4123;\n                        float param_22 = _4129;\n                        float param_23 = _4222;\n                        float param_24 = _4302;\n                        float _4316 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4316;\n                        int2 param_25 = _4218 + int2(1, 0);\n                        int2 param_26 = _4207;\n                        float param_27 = _4123;\n                        float param_28 = _4129;\n                        float param_29 = _4222;\n                        float param_30 = _4316;\n                        float _4330 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4330;\n                        int2 param_31 = _4218 + int2(-1, 1);\n                        int2 param_32 = _4207;\n                        float param_33 = _4123;\n                        float param_34 = _4129;\n                        float param_35 = _4222;\n                        float param_36 = _4330;\n                        float _4344 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4344;\n                        int2 param_37 = _4218 + int2(0, 1);\n                        int2 param_38 = _4207;\n                        float param_39 = _4123;\n                        float param_40 = _4129;\n                        float param_41 = _4222;\n                        float param_42 = _4344;\n                        float _4358 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4358;\n                        int2 param_43 = _4218 + int2(1);\n                        int2 param_44 = _4207;\n                        float param_45 = _4123;\n                        float param_46 = _4129;\n                        float param_47 = _4222;\n                        float param_48 = _4358;\n                        float _4372 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _4372;\n                    }\n                    if ((_741.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _4391 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_4207.x, 0))), 0);\n                        float _4395;\n                        if (_4221)\n                        {\n                            _4395 = _4391.y;\n                        }\n                        else\n                        {\n                            float _4403;\n                            if (_4110 < 2.5)\n                            {\n                                _4403 = _4391.z;\n                            }\n                            else\n                            {\n                                _4403 = _4391.w;\n                            }\n                            _4395 = _4403;\n                        }\n                        if (_4395 < 16777214.0)\n                        {\n                            float param_49 = _4395;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4422 = !traced;\n    bool _4429;\n    if (!_4422)\n    {\n        _4429 = _741.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4429 = _4422;\n    }\n    if (_4429)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, _741, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2435, fa_shadow_tex);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2435, texture2d<float> fa_screen_tex)\n{\n    bool _6580 = _741.fa_ct_a.x < 0.5;\n    bool _6587;\n    if (!_6580)\n    {\n        _6587 = _2435.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6587 = _6580;\n    }\n    if (_6587)\n    {\n        return 1.0;\n    }\n    int param = (int(_2435.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6600 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _6601 = _6600.y;\n    float len = _6601;\n    if (_6601 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6611 = _741.fa_stereo_px.x > 0.0;\n    bool _6619;\n    if (_6611)\n    {\n        _6619 = gl_FragCoord.x >= _741.fa_stereo_px.x;\n    }\n    else\n    {\n        _6619 = _6611;\n    }\n    float4 _6620;\n    if (_6619)\n    {\n        _6620 = _741.fa_camera_pos_r;\n    }\n    else\n    {\n        _6620 = _741.fa_camera_pos;\n    }\n    float _6631 = length(world - _6620.xyz);\n    float _6640 = 1.0 - smoothstep(0.5 * _741.fa_ct_b.x, _741.fa_ct_b.x, _6631);\n    if (_6640 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6646 = len;\n    float _6649 = fast::min(_6646, 0.89999997615814208984375 * dist);\n    len = _6649;\n    float _6654 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6631);\n    float _6659 = _6654 + (0.5 * _6649);\n    float3 _6665 = world + (gn * _6654);\n    float _6667 = fa_shadow_noise(_741, gl_FragCoord);\n    float occ = 0.0;\n    float _6728;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6682 = (float(k) + _6667) * 0.083333335816860198974609375;\n        float3 _6690 = _6665 + (l * (_6682 * len));\n        float4 _6696 = float4(_6690, 1.0);\n        float _6701 = dot(_741.fa_ct_vpw, _6696);\n        if (_6701 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6719 = float2(dot(_741.fa_ct_vpx, _6696), dot(_741.fa_ct_vpy, _6696)) / float2(_6701);\n        float _6723 = _6719.x * 0.5;\n        float _6724 = _6723 + 0.5;\n        if (_741.fa_ct_a.y > 0.5)\n        {\n            _6728 = (_6719.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6728 = 0.5 - (_6719.y * 0.5);\n        }\n        bool _6744 = _6724 < 0.0;\n        bool _6751;\n        if (!_6744)\n        {\n            _6751 = _6724 >= 1.0;\n        }\n        else\n        {\n            _6751 = _6744;\n        }\n        bool _6758;\n        if (!_6751)\n        {\n            _6758 = _6728 < 0.0;\n        }\n        else\n        {\n            _6758 = _6751;\n        }\n        bool _6765;\n        if (!_6758)\n        {\n            _6765 = _6728 >= 1.0;\n        }\n        else\n        {\n            _6765 = _6758;\n        }\n        if (_6765)\n        {\n            break;\n        }\n        float4 _6789 = fa_screen_tex.read(uint2(clamp(int2(float2(_6724, _6728) * _741.fa_ct_a.zw), int2(0), int2(_741.fa_ct_a.zw) - int2(1))), 0);\n        if (_6789.w < 0.5)\n        {\n            continue;\n        }\n        float _6807 = (dot(_741.fa_ct_fwd.xyz, _6690) + _741.fa_ct_fwd.w) - _6789.x;\n        if ((_6807 > _6654) && (_6807 < _6659))\n        {\n            occ = fast::max(occ, (1.0 - (_6682 * _6682)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6724, 0.5 - _6723), fast::min(_6728, 1.0 - _6728))));\n        }\n    }\n    return 1.0 - (occ * _6640);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2435, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7466 = fa_baked_keep(param, _741, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7466 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _741, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7492 = fa_light_sample_n(param_2, param_3, param_4, _741, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _11971 = _7492.color;\n    float _11972 = _7492.attenuation;\n    float _11973 = _7492.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _7495 = _7492.type == 0;\n    if (_7495 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7492.direction;\n        float _7506 = fa_shadow_factor(param_5, param_6, fa_rt_slope, fa_rt_tint, _741, fa_shadow_smp, gl_FragCoord, _2435, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11973 = _7506;\n        _11971 = (_11971 * _7506) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7519 = _7492.type != 0;\n        bool _7525;\n        if (_7519)\n        {\n            _7525 = _11972 > 0.0;\n        }\n        else\n        {\n            _7525 = _7519;\n        }\n        if (_7525)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _741);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7492.direction;\n            float _7544 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _741, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2435, fa_shadow_tex, fa_screen_tex);\n            _11973 = _7544;\n            _11971 = (_11971 * _7544) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7559 = _741.fa_ct_a.x > 0.5;\n    bool _7565;\n    if (_7559)\n    {\n        _7565 = _11972 > 0.0;\n    }\n    else\n    {\n        _7565 = _7559;\n    }\n    if (_7565)\n    {\n        float _7572;\n        if (_7495)\n        {\n            _7572 = 1000000000.0;\n        }\n        else\n        {\n            _7572 = _7492._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7492.direction;\n        float param_18 = _7572;\n        float _7590 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _741, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2435, fa_screen_tex);\n        _11973 *= _7590;\n        _11971 *= _7590;\n    }\n    float _7603 = _11972;\n    float _7604 = _7603 * _7466;\n    _11972 = _7604;\n    float3 _7608 = _11971;\n    float3 _7609 = _7608 * _7466;\n    _11971 = _7609;\n    return LightSample{ _7492.direction, _7609, _7604, _11973, _7492._distance, _7492.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _7680 = v - (n * dot(v, n));\n    float3 t = _7680;\n    float _7684 = dot(_7680, _7680);\n    float l2 = _7684;\n    if (_7684 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _7694;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7694 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7694 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _7694;\n        l2 = dot(_7694, _7694);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _8081;\n    if ((j == 0) || (j == 7))\n    {\n        _8081 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8091;\n        if ((j == 3) || (j == 4))\n        {\n            _8091 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8091 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8081 = _8091;\n    }\n    float _8112;\n    if ((j == 1) || (j == 2))\n    {\n        _8112 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8121;\n        if ((j == 5) || (j == 6))\n        {\n            _8121 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8121 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8112 = _8121;\n    }\n    return (pc + (ex * _8081)) + (ey * _8112);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _7729 = dot(a, a);\n    float _7733 = dot(b, b);\n    if ((_7729 < 1.0000000195414813782625560981111e-24) || (_7733 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _7747 = a * rsqrt(_7729);\n    float3 _7752 = b * rsqrt(_7733);\n    float _7756 = dot(_7747, _7752);\n    float _7759 = abs(_7756);\n    float g = (((((((((((0.0416471660137176513671875 * _7759) - 0.1924748718738555908203125) * _7759) + 0.4179156124591827392578125) * _7759) - 0.616057217121124267578125) * _7759) + 0.777722418308258056640625) * _7759) - 0.999542415142059326171875) * _7759) + 1.570791721343994140625;\n    if (_7756 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_7756 * _7756), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7747, _7752) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _7816 = a.z > 0.0;\n    bool _7820 = b.z > 0.0;\n    if (_7816 && _7820)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7816 != _7820)\n        {\n            float3 _7855 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7855.z = 0.0;\n            if (_7816)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7855;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7855;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _7855;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7855;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _7904 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7930 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7956 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7982 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _7904;\n    float3 param_1 = _7930;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7930;\n    float3 param_7 = _7956;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7956;\n    float3 param_13 = _7982;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7982;\n    float3 param_19 = _7904;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _8150 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _8168;\n    for (int k = 0; k < (2 * _8150); k++)\n    {\n        bool _8165 = k >= _8150;\n        if (_8165)\n        {\n            _8168 = k - _8150;\n        }\n        else\n        {\n            _8168 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8150 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8214 = 2 * _8168;\n            int param_4 = _8214 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8214 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8214 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_8165));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8262 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8165)\n        {\n            float2 _12253 = sum;\n            _12253.y = _12253.y + _8262;\n            sum = _12253;\n        }\n        else\n        {\n            float2 _12256 = sum;\n            _12256.x = _12256.x + _8262;\n            sum = _12256;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _8286 = fa_light_base(param, _741);\n    int param_1 = _8286;\n    int param_2 = _8286 + 1;\n    int param_3 = _8286 + 2;\n    int param_4 = _8286 + 4;\n    float4 _8308 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _8286 + 5;\n    float4 _8313 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _8286 + 6;\n    float4 _8318 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _8319 = _8318.w;\n    float3 _8324 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _8326 = _8319 < 1.5;\n    bool _8333;\n    if (_8326)\n    {\n        _8333 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _8324) >= 0.0;\n    }\n    else\n    {\n        _8333 = _8326;\n    }\n    if (_8333)\n    {\n        return float3(0.0);\n    }\n    bool _8342 = (_8319 > 0.5) && _8326;\n    float _8346 = _8342 ? 1.0539000034332275390625 : 1.0;\n    float3 _8349 = _8308.xyz;\n    float _8351 = _8308.w;\n    float3 _8357 = _8313.xyz;\n    float _8359 = _8313.w;\n    float3 up = _8357 * (_8359 * _8346);\n    float _8365;\n    if (_8342)\n    {\n        _8365 = (3.1415927410125732421875 * _8351) * _8351;\n    }\n    else\n    {\n        _8365 = (4.0 * _8351) * _8359;\n    }\n    if (_8319 > 1.5)\n    {\n        float3 _8391 = cross(_8349, -_8324);\n        float3 perp = _8391;\n        float _8395 = dot(_8391, _8391);\n        float3 _8398;\n        if (_8395 > 1.0000000133514319600180897396058e-10)\n        {\n            _8398 = perp * rsqrt(_8395);\n        }\n        else\n        {\n            _8398 = _8357;\n        }\n        perp = _8398;\n        up = _8398 * _8359;\n    }\n    float _8419 = fast::max(_8365, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8429 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8429;\n    float3 param_10 = n;\n    float3 param_11 = _8324;\n    float3 param_12 = _8429;\n    float3 param_13 = n;\n    float3 param_14 = _8349 * (_8351 * _8346);\n    float3 param_15 = _8429;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8460 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _8460;\n    float2 param_21 = _8460 + float2(64.0, 0.0);\n    float4 _8470 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _8319;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8482 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8482.x) + (((f0 * _8470.x) + ((float3(f90) - f0) * _8470.y)) * _8482.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_8324, _8324)) + _8419) / _8419) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _741) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _6191 = 1.0 / alpha;\n    return ((2.0 + _6191) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6191)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _6226 = fast::max(dot(L.nc, l), 0.0);\n    float _6232 = fast::max(dot(L.nc, h), 0.0);\n    float _6241 = ((_6232 * _6232) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6241) * _6241)) * (0.5 / fast::max(mix((2.0 * _6226) * L.coat_ndv, _6226 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6226)) * _6226;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _741, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _8519;\n    if (bool(L.sheen_on))\n    {\n        _8519 = L.sheen_scale;\n    }\n    else\n    {\n        _8519 = 1.0;\n    }\n    float3 result = base * (L.keep * _8519);\n    float3 _8532 = fast::normalize(l + v);\n    int param = li;\n    float3 _8543 = fa_light_rgb(param, _741, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _8552 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _8532), 0.0);\n        float param_3 = _8552;\n        float param_4 = ndv;\n        result += ((L.sheen * _8543) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8552)) * _8552) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8532;\n        float param_8 = fast::max(dot(v, _8532), 0.0);\n        result += (_8543 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _6094 = tdh / at;\n    float _6098 = bdh / ab;\n    float _6110 = ((_6094 * _6094) + (_6098 * _6098)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6110) * _6110);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _6294 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6298 = fast::max(_6294 * 0.25, 1.0);\n    float _6320 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _6324 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6320) * powr(sqrt(fast::max(1.0 - (_6320 * _6320), 0.0)), _6294)) * (_6294 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6324) * powr(sqrt(fast::max(1.0 - (_6324 * _6324), 0.0)), _6298)) * (_6298 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _6371 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _6384 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6450 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6450) * _6450);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_6384 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6371);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6384;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6384 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6371, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6371));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _3742 = clamp(p, int2(0), size - int2(1));\n    float4 _3749 = fa_screen_tex.read(uint2(_3742), 0);\n    float _3755 = abs(d - _3749.x);\n    if ((_3749.w > 0.5) && (_3755 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3755;\n        fa_rt_many_px = _3742;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, constant fa_mesh_fs_params& _741, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _3772 = float4(world, 1.0);\n    float2 _3791 = float2(dot(_741.fa_ct_vpx, _3772), dot(_741.fa_ct_vpy, _3772)) / float2(fast::max(dot(_741.fa_ct_vpw, _3772), 9.9999997473787516355514526367188e-05));\n    float _3800;\n    if (_741.fa_ct_a.y > 0.5)\n    {\n        _3800 = (_3791.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _3800 = 0.5 - (_3791.y * 0.5);\n    }\n    int2 _3818 = int2(_741.fa_ct_a.zw);\n    int2 _3829 = clamp(int2(float2((_3791.x * 0.5) + 0.5, _3800) * _741.fa_ct_a.zw), int2(0), _3818 - int2(1));\n    float _3838 = dot(_741.fa_ct_fwd.xyz, world) + _741.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _3829;\n    int2 param_1 = _3818;\n    float param_2 = _3838;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _3838)))\n    {\n        int2 param_3 = _3829 + int2(-1, 0);\n        int2 param_4 = _3818;\n        float param_5 = _3838;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_6 = _3829 + int2(1, 0);\n        int2 param_7 = _3818;\n        float param_8 = _3838;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_9 = _3829 + int2(0, -1);\n        int2 param_10 = _3818;\n        float param_11 = _3838;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_12 = _3829 + int2(0, 1);\n        int2 param_13 = _3818;\n        float param_14 = _3838;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_15 = _3829 + int2(-1);\n        int2 param_16 = _3818;\n        float param_17 = _3838;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_18 = _3829 + int2(1, -1);\n        int2 param_19 = _3818;\n        float param_20 = _3838;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_21 = _3829 + int2(-1, 1);\n        int2 param_22 = _3818;\n        float param_23 = _3838;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_24 = _3829 + int2(1);\n        int2 param_25 = _3818;\n        float param_26 = _3838;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _3829 + int2(-2, 0);\n        int2 param_28 = _3818;\n        float param_29 = _3838;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_30 = _3829 + int2(2, 0);\n        int2 param_31 = _3818;\n        float param_32 = _3838;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_33 = _3829 + int2(0, -2);\n        int2 param_34 = _3818;\n        float param_35 = _3838;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_36 = _3829 + int2(0, 2);\n        int2 param_37 = _3818;\n        float param_38 = _3838;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_39 = _3829 + int2(-2);\n        int2 param_40 = _3818;\n        float param_41 = _3838;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_42 = _3829 + int2(2, -2);\n        int2 param_43 = _3818;\n        float param_44 = _3838;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_45 = _3829 + int2(-2, 2);\n        int2 param_46 = _3818;\n        float param_47 = _3838;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_48 = _3829 + int2(2);\n        int2 param_49 = _3818;\n        float param_50 = _3838;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_51 = _3829 + int2(-3, 0);\n        int2 param_52 = _3818;\n        float param_53 = _3838;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_54 = _3829 + int2(3, 0);\n        int2 param_55 = _3818;\n        float param_56 = _3838;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_57 = _3829 + int2(0, -3);\n        int2 param_58 = _3818;\n        float param_59 = _3838;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n        int2 param_60 = _3829 + int2(0, 3);\n        int2 param_61 = _3818;\n        float param_62 = _3838;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_shadow_smp, fa_screen_tex);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _4053 = _3818.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _4053, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_4053, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _5357 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5360 = _5357.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_5360 * _5360, exp2((-9.27999973297119140625) * ndv)) * _5360) + _5357.y)) + _5357.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4788 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4795 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4802 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4808 = dot(bx.xyz, d);\n    float _4812 = dot(by.xyz, d);\n    float _4816 = dot(bz.xyz, d);\n    float _4822;\n    if (_4808 > 9.9999999747524270787835121154785e-07)\n    {\n        _4822 = (1.0 - _4788) / _4808;\n    }\n    else\n    {\n        float _4836;\n        if (_4808 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4836 = ((-1.0) - _4788) / _4808;\n        }\n        else\n        {\n            _4836 = 1000000015047466219876688855040.0;\n        }\n        _4822 = _4836;\n    }\n    float tx = _4822;\n    float _4853;\n    if (_4812 > 9.9999999747524270787835121154785e-07)\n    {\n        _4853 = (1.0 - _4795) / _4812;\n    }\n    else\n    {\n        float _4866;\n        if (_4812 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4866 = ((-1.0) - _4795) / _4812;\n        }\n        else\n        {\n            _4866 = 1000000015047466219876688855040.0;\n        }\n        _4853 = _4866;\n    }\n    float ty = _4853;\n    float _4882;\n    if (_4816 > 9.9999999747524270787835121154785e-07)\n    {\n        _4882 = (1.0 - _4802) / _4816;\n    }\n    else\n    {\n        float _4895;\n        if (_4816 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4895 = ((-1.0) - _4802) / _4816;\n        }\n        else\n        {\n            _4895 = 1000000015047466219876688855040.0;\n        }\n        _4882 = _4895;\n    }\n    float _4907 = tx;\n    float _4910 = (_4907 > 0.0) ? _4907 : 1000000015047466219876688855040.0;\n    tx = _4910;\n    float _4911 = ty;\n    float _4914 = (_4911 > 0.0) ? _4911 : 1000000015047466219876688855040.0;\n    ty = _4914;\n    float _4924 = fast::min(_4910, fast::min(_4914, (_4882 > 0.0) ? _4882 : 1000000015047466219876688855040.0));\n    if (_4924 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _4940 = (fa_world_pos + (d * _4924)) - posw.xyz;\n    float3 _4945;\n    if (dot(_4940, _4940) > 1.0000000133514319600180897396058e-10)\n    {\n        _4945 = fast::normalize(_4940);\n    }\n    else\n    {\n        _4945 = d;\n    }\n    return _4945;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4620;\n    if (lv == 0)\n    {\n        _4620 = 0.0;\n    }\n    else\n    {\n        _4620 = res + 2.0;\n    }\n    float _4630;\n    if (lv == 0)\n    {\n        _4630 = 0.0;\n    }\n    else\n    {\n        _4630 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_4620, _4630)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _4676;\n    if (res > 64.5)\n    {\n        _4676 = 5.0;\n    }\n    else\n    {\n        _4676 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4691 = fast::clamp(rough, 0.0, 1.0) * (_4676 - 1.0);\n    int _4698 = int(fast::min(floor(_4691), _4676 - 2.0));\n    float _4703 = _4691 - float(_4698);\n    float3 param = d;\n    float2 _4707 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4698;\n    float2 param_4 = _4707;\n    float3 _4717 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_4703 < 0.00200000009499490261077880859375)\n    {\n        return _4717;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4698 + 1;\n    float2 param_8 = _4707;\n    return mix(_4717, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_4703));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _741, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _4971 = (1.0 - _741.fa_rpa_tile.w) - _741.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _4975 = _4971 > 0.0005000000237487256526947021484375;\n    bool _4982;\n    if (_4975)\n    {\n        _4982 = _741.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _4982 = _4975;\n    }\n    if (_4982)\n    {\n        float _4988 = rough * rough;\n        float _5019 = 0.60000002384185791015625 * _4988;\n        outc = mix(mix(_741.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_741.fa_env_horizon.xyz, _741.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _4988)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _5019, 0.0500000007450580596923828125 + _5019, d.y))), ((_741.fa_env_sky.xyz + _741.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_4988 * 0.60000002384185791015625)) * _4971;\n    }\n    float4 _5083;\n    float4 _5104;\n    float4 _5118;\n    float4 _5132;\n    float4 _5146;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _741.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _4971;\n        bool _5073;\n        if (_4975)\n        {\n            _5073 = _741.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _5073 = _4975;\n        }\n        bool run = _5073;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5083 = _741.fa_rpa_tile;\n            }\n            else\n            {\n                _5083 = _741.fa_rpb_tile;\n            }\n            origin = _5083.xy;\n            res = _5083.z;\n            wgt = _5083.w;\n            run = _5083.w > 0.0;\n            if (t == 1)\n            {\n                _5104 = _741.fa_rpa_pos;\n            }\n            else\n            {\n                _5104 = _741.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5118 = _741.fa_rpa_bx;\n            }\n            else\n            {\n                _5118 = _741.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5132 = _741.fa_rpa_by;\n            }\n            else\n            {\n                _5132 = _741.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5146 = _741.fa_rpa_bz;\n            }\n            else\n            {\n                _5146 = _741.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5104;\n                float4 param_2 = _5118;\n                float4 param_3 = _5132;\n                float4 param_4 = _5146;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_741);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _741, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _5914 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5914, _5914) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_5914), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _5942;\n            if (L.aniso >= 0.0)\n            {\n                _5942 = L.b;\n            }\n            else\n            {\n                _5942 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_5942, v), _5942), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _5973 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5973.x) + (float3(L.f90) * _5973.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6043 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _6043.x) + _6043.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _741, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _741)\n{\n    return fast::max(floor(_741.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _741)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _741).y;\n    }\n    return float2(_741.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _741, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _6911 = fa_xm_size(param, _741);\n    int param_1 = k;\n    float2 _6915 = fa_xm_origin(param_1, _741);\n    float2 _6921 = (uv * _6911) - float2(0.5);\n    float2 _6924 = fract(_6921);\n    float2 _6927 = floor(_6921);\n    float2 param_2 = _6911;\n    float2 param_3 = _6915;\n    float2 param_4 = _6927;\n    float2 param_5 = _6911;\n    float2 param_6 = _6915;\n    float2 param_7 = _6927 + float2(1.0, 0.0);\n    float2 param_8 = _6911;\n    float2 param_9 = _6915;\n    float2 param_10 = _6927 + float2(0.0, 1.0);\n    float2 param_11 = _6911;\n    float2 param_12 = _6915;\n    float2 param_13 = _6927 + float2(1.0);\n    float3 _6969 = float3(_6924.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _6969), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _6969), float3(_6924.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _741, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _6988 = fast::max(_741.fa_tr_b.w - 1.0, 0.0);\n    float _6992 = fast::clamp(lod, 0.0, _6988);\n    int _6996 = int(floor(_6992));\n    int param = _6996;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _741, fa_shadow_smp, fa_screen_tex);\n    float _7006 = float(_6996);\n    float _7007 = _6992 - _7006;\n    bool _7009 = _7007 > 0.001000000047497451305389404296875;\n    bool _7016;\n    if (_7009)\n    {\n        _7016 = _7006 < _6988;\n    }\n    else\n    {\n        _7016 = _7009;\n    }\n    if (_7016)\n    {\n        int param_2 = _6996 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _741, fa_shadow_smp, fa_screen_tex), float3(_7007));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _741, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7042 = fa_env_brdf(param, param_1);\n    float3 _7066 = ((float3(1.0) - fast::clamp((f0 * _7042.x) + (float3(f90) * _7042.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _7066;\n    float _7072 = fast::max(s.thickness, 0.0);\n    bool _7077 = _7072 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7077)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _7072);\n    }\n    bool _7102 = _741.fa_tr_a.w > 1.5;\n    bool _7108;\n    if (_7102)\n    {\n        _7108 = _741.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _7108 = _7102;\n    }\n    bool _7115;\n    if (!_7108)\n    {\n        _7115 = _741.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _7115 = _7108;\n    }\n    if (_7115)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _7130 = float4(fa_world_pos, 1.0);\n    float _7135 = dot(_741.fa_ct_vpw, _7130);\n    float2 uv0 = float2(0.5);\n    if (_7135 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _7153 = float2(dot(_741.fa_ct_vpx, _7130), dot(_741.fa_ct_vpy, _7130)) / float2(_7135);\n        float _7161;\n        if (_741.fa_ct_a.y > 0.5)\n        {\n            _7161 = (_7153.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7161 = 0.5 - (_7153.y * 0.5);\n        }\n        uv0 = float2((_7153.x * 0.5) + 0.5, _7161);\n    }\n    if (_741.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _7182 = fa_xm_size(param_2, _741);\n        float2 _7190 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _7182);\n        if (fa_screen_tex.read(uint2(int2(_7190)), 0).w > 0.5)\n        {\n            int _7210 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7232 = abs(dx) > _7210;\n                    bool _7240;\n                    if (!_7232)\n                    {\n                        _7240 = abs(dy) > _7210;\n                    }\n                    else\n                    {\n                        _7240 = _7232;\n                    }\n                    if (_7240)\n                    {\n                        continue;\n                    }\n                    float4 _7261 = fa_screen_tex.read(uint2(int2(fast::clamp(_7190 + float2(float(dx), float(dy)), float2(0.0), _7182 - float2(1.0)))), 0);\n                    if (_7261.w > 0.5)\n                    {\n                        acc += _7261.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7066 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_7077)\n    {\n        float4 _7309 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _7072), 1.0);\n        float _7314 = dot(_741.fa_ct_vpw, _7309);\n        uv = float2(0.5);\n        if (_7314 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _7331 = float2(dot(_741.fa_ct_vpx, _7309), dot(_741.fa_ct_vpy, _7309)) / float2(_7314);\n            float _7339;\n            if (_741.fa_ct_a.y > 0.5)\n            {\n                _7339 = (_7331.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7339 = 0.5 - (_7331.y * 0.5);\n            }\n            uv = float2((_7331.x * 0.5) + 0.5, _7339);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_741.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _741, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, constant fa_shadows& _2435)\n{\n    if (_2435.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    int _3394 = int(_2435.fa_shadow_cfg.x + 0.5);\n    float _3404 = dot(world - _2435.fa_shadow_eye.xyz, _2435.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _3409 = _3394 > 0;\n    bool _3418;\n    if (_3409)\n    {\n        int param = _3394 - 1;\n        _3418 = _3404 <= fa_shadow_split_at(param, _2435);\n    }\n    else\n    {\n        _3418 = _3409;\n    }\n    if (_3418)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3424 = _3394 > 1;\n        bool _3431;\n        if (_3424)\n        {\n            _3431 = _3404 > _2435.fa_shadow_split.x;\n        }\n        else\n        {\n            _3431 = _3424;\n        }\n        if (_3431)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3437 = _3394 > 2;\n        bool _3444;\n        if (_3437)\n        {\n            _3444 = _3404 > _2435.fa_shadow_split.y;\n        }\n        else\n        {\n            _3444 = _3437;\n        }\n        if (_3444)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3450 = _3394 > 3;\n        bool _3457;\n        if (_3450)\n        {\n            _3457 = _3404 > _2435.fa_shadow_split.z;\n        }\n        else\n        {\n            _3457 = _3450;\n        }\n        if (_3457)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _8675 = int2(frag) & int2(3);\n    int _8678 = _8675.x;\n    int _8681 = _8675.y;\n    int _8682 = _8681 & 1;\n    int _8695 = _8681 >> 1;\n    return (float((4 * ((2 * ((_8678 & 1) ^ _8682)) + _8682)) + ((2 * ((_8678 >> 1) ^ _8695)) + _8695)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _741, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _8718 = _741.fa_retro.z > 0.5;\n    if (_8718)\n    {\n        float3 param = c;\n        float3 _8723 = fa_linear_to_srgb(param);\n        c = _8723;\n    }\n    float _8728 = exp2(_741.fa_retro.x) - 1.0;\n    float _8733;\n    if (_741.fa_retro.y > 0.5)\n    {\n        float _8743;\n        if (gl_FragCoord.x >= _741.fa_stereo_px.x)\n        {\n            _8743 = _741.fa_stereo_px.x;\n        }\n        else\n        {\n            _8743 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8743, 0.0);\n        _8733 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8733 = 0.5;\n    }\n    c = floor((c * _8728) + float3(_8733)) / float3(_8728);\n    if (_8718)\n    {\n        float3 param_2 = c;\n        float3 _8773 = fa_srgb_to_linear(param_2);\n        c = _8773;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _741 [[buffer(1)]], constant fa_shadows& _2435 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11492 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11492 = -_11492;\n    }\n    float2 param = in.fa_uv;\n    float2 _10590 = fa_retro_uv(param, _741, gl_FragCoord);\n    bool _10597 = _741.fa_stereo_px.x > 0.0;\n    bool _10605;\n    if (_10597)\n    {\n        _10605 = gl_FragCoord.x >= _741.fa_stereo_px.x;\n    }\n    else\n    {\n        _10605 = _10597;\n    }\n    float4 _10606;\n    if (_10605)\n    {\n        _10606 = _741.fa_camera_pos_r;\n    }\n    else\n    {\n        _10606 = _741.fa_camera_pos;\n    }\n    float3 _10618 = fast::normalize(_10606.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _741, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11492, in.fa_world_tangent, _10590, in.fa_vertex_color, _10618, short(gl_FrontFacing) };\n    Surface _10626 = fa_standard_surface(param_2, _741, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11523 = _10626.albedo;\n    float _11524 = _10626.alpha;\n    float3 _11525 = _10626.normal;\n    float _11526 = _10626.metallic;\n    float _11527 = _10626.roughness;\n    float _11528 = _10626.occlusion;\n    float3 _11529 = _10626.emission;\n    float _11530 = _10626.clearcoat;\n    float _11531 = _10626.clearcoat_roughness;\n    float3 _11532 = _10626.sheen_color;\n    float _11533 = _10626.sheen_roughness;\n    float _11534 = _10626.anisotropy;\n    float _11535 = _10626.anisotropy_rotation;\n    float _11536 = _10626.specular;\n    float _11537 = _10626.ior;\n    float3 _11538 = _10626.specular_color;\n    float _11539 = _10626.transmission;\n    float _11540 = _10626.thickness;\n    float3 _11541 = _10626.attenuation_color;\n    float _11542 = _10626.attenuation_distance;\n    float _11543 = _10626.hair;\n    float _11544 = _10626.hair_shift;\n    float _11545 = _10626.hair_secondary_shift;\n    float3 _11546 = _10626.hair_secondary_color;\n    float _11547 = _10626.hair_wrap;\n    float2 _11548 = _10626.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11492, in.fa_world_tangent, _10590, in.fa_vertex_color, _10618, short(gl_FrontFacing) };\n    Surface param_4 = _10626;\n    surface(param_3, param_4);\n    _11523 = param_4.albedo;\n    _11524 = param_4.alpha;\n    _11525 = param_4.normal;\n    _11526 = param_4.metallic;\n    _11527 = param_4.roughness;\n    _11528 = param_4.occlusion;\n    _11529 = param_4.emission;\n    _11530 = param_4.clearcoat;\n    _11531 = param_4.clearcoat_roughness;\n    _11532 = param_4.sheen_color;\n    _11533 = param_4.sheen_roughness;\n    _11534 = param_4.anisotropy;\n    _11535 = param_4.anisotropy_rotation;\n    _11536 = param_4.specular;\n    _11537 = param_4.ior;\n    _11538 = param_4.specular_color;\n    _11539 = param_4.transmission;\n    _11540 = param_4.thickness;\n    _11541 = param_4.attenuation_color;\n    _11542 = param_4.attenuation_distance;\n    _11543 = param_4.hair;\n    _11544 = param_4.hair_shift;\n    _11545 = param_4.hair_secondary_shift;\n    _11546 = param_4.hair_secondary_color;\n    _11547 = param_4.hair_wrap;\n    _11548 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _11492;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _741, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11523 = param_7;\n    _11525 = param_8;\n    if (_741.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _11523, _11524, _11525, _11526, _11527, _11528, _11529, _11530, _11531, _11532, _11533, _11534, _11535, _11536, _11537, _11538, _11539, _11540, _11541, _11542, _11543, _11544, _11545, _11546, _11547, _11548 };\n        float3 param_10 = _11492;\n        fa_apply_weather(param_9, param_10, fa_footprint, _741, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11523 = param_9.albedo;\n        _11524 = param_9.alpha;\n        _11525 = param_9.normal;\n        _11526 = param_9.metallic;\n        _11527 = param_9.roughness;\n        _11528 = param_9.occlusion;\n        _11529 = param_9.emission;\n        _11530 = param_9.clearcoat;\n        _11531 = param_9.clearcoat_roughness;\n        _11532 = param_9.sheen_color;\n        _11533 = param_9.sheen_roughness;\n        _11534 = param_9.anisotropy;\n        _11535 = param_9.anisotropy_rotation;\n        _11536 = param_9.specular;\n        _11537 = param_9.ior;\n        _11538 = param_9.specular_color;\n        _11539 = param_9.transmission;\n        _11540 = param_9.thickness;\n        _11541 = param_9.attenuation_color;\n        _11542 = param_9.attenuation_distance;\n        _11543 = param_9.hair;\n        _11544 = param_9.hair_shift;\n        _11545 = param_9.hair_secondary_shift;\n        _11546 = param_9.hair_secondary_color;\n        _11547 = param_9.hair_wrap;\n        _11548 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_741.fa_emissive.w > 0.5)\n    {\n        result = _11523;\n    }\n    else\n    {\n        float3 _10678 = fast::normalize(_11525);\n        float _10685 = fast::clamp(_11526, 0.0, 1.0);\n        float _10689 = fast::clamp(_11527, 0.0500000007450580596923828125, 1.0);\n        float _10693 = _10689 * _10689;\n        float _10697 = _10693 * _10693;\n        float _10702 = fast::max(dot(_10678, _10618), 9.9999997473787516355514526367188e-05);\n        float _10708 = 1.0 - _10685;\n        float _10709 = fast::clamp(_11539, 0.0, 1.0) * _10708;\n        float3 _10718 = (_11523 * _10708) * (1.0 - _10709);\n        float3 _10725 = mix(float3(0.039999999105930328369140625), _11523, float3(_10685));\n        float3 f0 = _10725;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _11492, in.fa_world_tangent, _10590, in.fa_vertex_color, _10618, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _11523, _11524, _11525, _11526, _11527, _11528, _11529, _11530, _11531, _11532, _11533, _11534, _11535, _11536, _11537, _11538, _11539, _11540, _11541, _11542, _11543, _11544, _11545, _11546, _11547, _11548 };\n        float3 param_13 = _10678;\n        float3 param_14 = _10618;\n        float param_15 = _10685;\n        float param_16 = _10689;\n        float3 param_17 = _10725;\n        FaLayers _10741 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10678;\n        float3 lit = (fa_indirect_diffuse(param_18, _741, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _10718) * _11528;\n        if (_10741.on)\n        {\n            lit *= _10741.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_741.fa_gi_px.y > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float _10874;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_19 = ln;\n            int _10782 = fa_cl_light(param_19, _741, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _10782;\n            if (fa_baked_keep(param_20, _741, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _10796 = (_741.fa_gi_px.y > 0.5) && (ln >= fa_cl_ndir);\n            bool _10803;\n            if (_10796)\n            {\n                int param_21 = _10782;\n                _10803 = !fa_light_baked(param_21, _741, fa_light_tex, fa_shadow_smp);\n            }\n            else\n            {\n                _10803 = _10796;\n            }\n            if (_10803)\n            {\n                continue;\n            }\n            float3 sgn = _11492;\n            bool _10812 = _741.fa_leaf_a.x > 0.0;\n            bool _10819;\n            if (_10812)\n            {\n                int param_22 = _10782;\n                _10819 = fa_light_type(param_22, _741, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _10819 = _10812;\n            }\n            if (_10819)\n            {\n                int param_23 = _10782;\n                float3 param_24 = in.fa_world_pos;\n                float3 param_25 = _11492;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25, _741, fa_light_tex, fa_shadow_smp);\n            }\n            int param_26 = _10782;\n            float3 param_27 = in.fa_world_pos;\n            float3 param_28 = sgn;\n            LightSample _10838 = fa_light_shadowed(param_26, param_27, param_28, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _741, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2435, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _10845 = dot(_10678, _10838.direction);\n            float _10846 = fast::max(_10845, 0.0);\n            float _10852 = _10838.attenuation * _10838.shadow;\n            float3 _10857 = fast::normalize(_10838.direction + _10618);\n            float _10862 = fast::max(dot(_10678, _10857), 0.0);\n            float _10867 = fast::max(dot(_10618, _10857), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10741.on)\n                {\n                    _10874 = _10741.f90;\n                }\n                else\n                {\n                    _10874 = 1.0;\n                }\n                int param_29 = _10782;\n                float3 param_30 = in.fa_world_pos;\n                float3 param_31 = _10678;\n                float3 param_32 = _10618;\n                float3 param_33 = _10718;\n                float3 param_34 = f0;\n                float param_35 = _10874;\n                float param_36 = _10689;\n                float param_37 = _10702;\n                float param_38 = _10852;\n                float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, _741, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_10741.on)\n                {\n                    FaLayers param_39 = _10741;\n                    float3 param_40 = area;\n                    int param_41 = _10782;\n                    float3 param_42 = _10678;\n                    float3 param_43 = _10618;\n                    float3 param_44 = _10838.direction;\n                    float param_45 = _10702;\n                    float param_46 = _10852;\n                    area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46, _741, fa_light_tex, fa_shadow_smp);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10741.on)\n                {\n                    FaLayers param_47 = _10741;\n                    float3 param_48 = _10718;\n                    float3 param_49 = f0;\n                    float3 param_50 = _10678;\n                    float3 param_51 = _10618;\n                    float3 param_52 = _10838.direction;\n                    float3 param_53 = _10857;\n                    float param_54 = _10846;\n                    float param_55 = _10702;\n                    float param_56 = _10862;\n                    float param_57 = _10867;\n                    float param_58 = _10693;\n                    float param_59 = _10697;\n                    int param_60 = _10782;\n                    lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60, _741, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _10852));\n                }\n                else\n                {\n                    float _10978 = ((_10862 * _10862) * (_10697 - 1.0)) + 1.0;\n                    int param_61 = _10782;\n                    lit += (((_10718 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _10867, 5.0))) * (((_10697 / ((3.1415927410125732421875 * _10978) * _10978)) * (0.5 / fast::max(mix((2.0 * _10846) * _10702, _10846 + _10702, _10693), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10846))) * (fa_light_rgb(param_61, _741, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_10846 * _10852));\n                }\n            }\n            if (_10812 && (!fa_light_is_area))\n            {\n                float _11046 = fast::clamp(-_10845, 0.0, 1.0);\n                if (_11046 > 0.0)\n                {\n                    int param_62 = _10782;\n                    lit += (((_10718 * _741.fa_leaf_b.xyz) * (fa_light_rgb(param_62, _741, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_10852 * _11046) * powr(fast::clamp(dot(_10618, -_10838.direction), 9.9999997473787516355514526367188e-05, 1.0), _741.fa_leaf_a.y)) * _741.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_741.fa_gi_px.y > 0.5)\n        {\n            float3 param_63 = in.fa_world_pos;\n            float3 param_64 = _10718;\n            float3 param_65 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _11098 = fa_rt_many(param_63, param_64, param_65, fa_rt_many_px, fa_rt_many_err, _741, fa_shadow_smp, fa_screen_tex);\n            lit += _11098;\n        }\n        FaLayers param_66 = _10741;\n        float3 param_67 = _10678;\n        float3 param_68 = _10618;\n        float3 param_69 = f0;\n        float param_70 = _10689;\n        float param_71 = _11528;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71, _741, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_10709 > 0.0)\n        {\n            float _11123;\n            if (_10741.on)\n            {\n                _11123 = _10741.f90;\n            }\n            else\n            {\n                _11123 = 1.0;\n            }\n            float _11131;\n            if (_10741.on)\n            {\n                _11131 = _10741.base_scale;\n            }\n            else\n            {\n                _11131 = 1.0;\n            }\n            Surface param_72 = Surface{ _11523, _11524, _11525, _11526, _11527, _11528, _11529, _11530, _11531, _11532, _11533, _11534, _11535, _11536, _11537, _11538, _11539, _11540, _11541, _11542, _11543, _11544, _11545, _11546, _11547, _11548 };\n            float3 param_73 = _10678;\n            float3 param_74 = _10618;\n            float param_75 = _10689;\n            float3 param_76 = f0;\n            float param_77 = _11123;\n            float param_78 = _11131;\n            float param_79 = _10709;\n            float param_80 = fa_tr_blend;\n            float3 _11155 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, _741, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_80;\n            lit += _11155;\n        }\n        result = lit;\n    }\n    float3 _11162 = result;\n    float3 _11163 = _11162 + _11529;\n    result = _11163;\n    float3 param_81 = _11163;\n    float3 param_82 = in.fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82, _2435);\n    bool _11172 = _741.fa_fog.w > 0.0;\n    bool _11179;\n    if (!_11172)\n    {\n        _11179 = _741.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _11179 = _11172;\n    }\n    if (_11179)\n    {\n        bool _11195;\n        if (_10597)\n        {\n            _11195 = gl_FragCoord.x >= _741.fa_stereo_px.x;\n        }\n        else\n        {\n            _11195 = _10597;\n        }\n        float4 _11196;\n        if (_11195)\n        {\n            _11196 = _741.fa_camera_pos_r;\n        }\n        else\n        {\n            _11196 = _741.fa_camera_pos;\n        }\n        float3 _11206 = in.fa_world_pos - _11196.xyz;\n        float _11212 = dot(_11206, _741.fa_fog_c.xyz);\n        bool _11216 = _741.fa_fog_c.w > 0.5;\n        float _11217;\n        if (_11216)\n        {\n            _11217 = _11212;\n        }\n        else\n        {\n            _11217 = length(_11206);\n        }\n        float _11229 = _11217 - _741.fa_fog_b.x;\n        if (_11229 > 0.0)\n        {\n            float _11238 = _741.fa_fog.w * _11229;\n            float tau = _11238 * _11238;\n            if (_741.fa_fog_b.y > 0.0)\n            {\n                float _11254;\n                if (_11216)\n                {\n                    _11254 = in.fa_world_pos.y - (_741.fa_fog_c.y * _11212);\n                }\n                else\n                {\n                    bool _11274;\n                    if (_10597)\n                    {\n                        _11274 = gl_FragCoord.x >= _741.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11274 = _10597;\n                    }\n                    float4 _11275;\n                    if (_11274)\n                    {\n                        _11275 = _741.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11275 = _741.fa_camera_pos;\n                    }\n                    _11254 = _11275.y;\n                }\n                float _11294 = mix(_11254, in.fa_world_pos.y, fast::clamp(_741.fa_fog_b.x / _11217, 0.0, 1.0));\n                float _11298 = in.fa_world_pos.y - _11294;\n                float _11303 = _11294 - _741.fa_fog_b.z;\n                float _11308 = in.fa_world_pos.y - _741.fa_fog_b.z;\n                bool _11311 = _11303 <= 0.0;\n                bool _11312 = !_11311;\n                bool _11318;\n                if (_11312)\n                {\n                    _11318 = _741.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11318 = _11311;\n                }\n                float _11319;\n                if (_11318)\n                {\n                    _11319 = _741.fa_fog_b.y;\n                }\n                else\n                {\n                    _11319 = _741.fa_fog_b.y * exp(-fast::min(_741.fa_fog_b.w * _11303, 80.0));\n                }\n                bool _11346;\n                if (_11312)\n                {\n                    _11346 = _741.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11346 = _11311;\n                }\n                float _11347;\n                if (_11346)\n                {\n                    _11347 = _741.fa_fog_b.y * _11303;\n                }\n                else\n                {\n                    _11347 = (_741.fa_fog_b.y * (1.0 - exp(-fast::min(_741.fa_fog_b.w * _11303, 80.0)))) / _741.fa_fog_b.w;\n                }\n                bool _11372 = _11308 <= 0.0;\n                bool _11379;\n                if (!_11372)\n                {\n                    _11379 = _741.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11379 = _11372;\n                }\n                float _11380;\n                if (_11379)\n                {\n                    _11380 = _741.fa_fog_b.y * _11308;\n                }\n                else\n                {\n                    _11380 = (_741.fa_fog_b.y * (1.0 - exp(-fast::min(_741.fa_fog_b.w * _11308, 80.0)))) / _741.fa_fog_b.w;\n                }\n                float _11407;\n                if (abs(_11298) < 0.001000000047497451305389404296875)\n                {\n                    _11407 = _11319;\n                }\n                else\n                {\n                    _11407 = (_11380 - _11347) / _11298;\n                }\n                tau += (_11229 * fast::max(_11407, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_741.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_11217 - _741.fa_retro_b.x) / fast::max(_741.fa_retro_b.y - _741.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _741.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11460 = 1.0 - fa_tr_blend;\n        result /= float3(_11460);\n        _11524 *= _11460;\n    }\n    if (_741.fa_retro.x > 0.0)\n    {\n        float3 param_83 = result;\n        float3 _11477 = fa_retro_depth(param_83, _741, gl_FragCoord);\n        result = _11477;\n    }\n    out.fa_frag_color = float4(result, _11524);\n    return out;\n}\n\n",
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
            "inst_name": "_170",
            "msl_buffer_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_741",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _380)\n{\n    int _383 = int(_380.fa_skin_info.y);\n    return (_383 == (-2)) ? fa_anim_header : _383;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _380, thread uint& gl_VertexIndex)\n{\n    int _393 = fa_morph_header(fa_anim_header, _380);\n    if (_393 < 0)\n    {\n        return;\n    }\n    int param = _393;\n    float4 _402 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _408 = min(int(_402.x), 64);\n    int _412 = int(_402.y);\n    int _417 = max(int(_402.z), 1);\n    int _421 = int(_402.w);\n    int _424 = _421 & 1;\n    int _425 = 1 + _424;\n    int _429 = _425 + ((_421 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _412)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _468;\n    for (int i = 0; i < _408; i++)\n    {\n        int param_1 = (_393 + 1) + (i >> 1);\n        float4 _463 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _468 = _463.xy;\n        }\n        else\n        {\n            _468 = _463.zw;\n        }\n        int _486 = ((int(_468.x) * _412) + int(gl_VertexIndex)) * _429;\n        int param_2 = _486;\n        int param_3 = _417;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _468.y);\n        if (shading)\n        {\n            if (_424 != 0)\n            {\n                int param_4 = _486 + 1;\n                int param_5 = _417;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _468.y);\n            }\n            if ((_421 & 2) != 0)\n            {\n                int param_6 = _486 + _425;\n                int param_7 = _417;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _468.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _545 = tangent;\n    float3 _547 = _545.xyz + dt;\n    tangent.x = _547.x;\n    tangent.y = _547.y;\n    tangent.z = _547.z;\n    bool _561;\n    if (shading)\n    {\n        _561 = int(_380.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _561 = shading;\n    }\n    if (_561)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_421 & 2) != 0)\n        {\n            float4 _577 = tangent;\n            float4 _579 = tangent;\n            float4 _584 = tangent;\n            float3 _586 = _584.xyz * rsqrt(fast::max(dot(_577.xyz, _579.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _586.x;\n            tangent.y = _586.y;\n            tangent.z = _586.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _380, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _380, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98)\n{\n    float3 _266 = cross(model[1].xyz, model[2].xyz);\n    float _270 = (dot(model[0].xyz, _266) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_266 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _270, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _270), texcoord0 * _98.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _98, constant fa_material_vs& _231)\n{\n    v.world_pos.x += (_98.fa_time.x * _231.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex)\n{\n    bool _106 = _98.fa_stereo.x > 0.5;\n    bool _116;\n    if (_106)\n    {\n        _116 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _116 = _106;\n    }\n    float4x4 _118;\n    if (_116)\n    {\n        _118 = _98.fa_view_proj_r;\n    }\n    else\n    {\n        _118 = _98.fa_view_proj;\n    }\n    return _118;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _98)\n{\n    bool _135 = _98.fa_retro.x > 0.0;\n    bool _142;\n    if (_135)\n    {\n        _142 = p.w > 0.0;\n    }\n    else\n    {\n        _142 = _135;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_98.fa_retro.x * _98.fa_retro.y, _98.fa_retro.x) * 0.5;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / float2(_159)) * _155) + float2(0.5)) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _98)\n{\n    float2 _183;\n    if (_98.fa_retro.z > 0.5)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex, constant fa_material_vs& _231, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _618 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _98);\n    float2 _807 = _618.uv;\n    VertexData param_6 = _618;\n    vertex0(param_6, _98, _231);\n    _807 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _647 = fa_view_proj_eye(_98, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _647;\n    float4 param_7 = _647;\n    float4 _650 = fa_retro_snap(param_7, _98);\n    clip = _650;\n    float2 param_8 = _807;\n    float4 param_9 = _650;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _98);\n    float inside = 1.0;\n    if (_98.fa_stereo.x > 0.5)\n    {\n        float _669 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _837 = clip;\n        inside = _837.w + (_669 * _837.x);\n        _837.x = (0.5 * _837.x) + ((0.5 * _669) * _837.w);\n        clip = _837;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _98 [[buffer(0)]], constant fa_skin& _380 [[buffer(3)]], constant fa_material_vs& _231 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _380, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _98, gl_InstanceIndex, _231, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_200",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_351",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_741",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _358 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _358) & 65535u);\n    return float((weights[i >> 1] >> _358) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _392)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_392.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _405 = int(_392.fa_skin_layout.x);\n    if (_405 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _422 = as_type<float>(weights[i]);\n            int _435 = base + ((int(joints[i]) + ((_422 < 0.0) ? 256 : 0)) * 3);\n            float _438 = abs(_422);\n            int param = _435;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _438);\n            int param_1 = _435 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _438);\n            int param_2 = _435 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _438);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _405)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _489 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_489 == 0.0)\n            {\n                break;\n            }\n            int _500 = base + (param_6 * 3);\n            total += _489;\n            int param_7 = _500;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _489);\n            int param_8 = _500 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _489);\n            int param_9 = _500 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _489);\n        }\n        if ((_405 < 8) && (total > 0.0))\n        {\n            float4 _538 = float4(total);\n            r0 /= _538;\n            r1 /= _538;\n            r2 /= _538;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _89, constant fa_material_vs& _221)\n{\n    v.world_pos.x += (_89.fa_time.x * _221.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex)\n{\n    bool _96 = _89.fa_stereo.x > 0.5;\n    bool _106;\n    if (_96)\n    {\n        _106 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _106 = _96;\n    }\n    float4x4 _108;\n    if (_106)\n    {\n        _108 = _89.fa_view_proj_r;\n    }\n    else\n    {\n        _108 = _89.fa_view_proj;\n    }\n    return _108;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _125 = _89.fa_retro.x > 0.0;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / float2(_149)) * _145) + float2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _173;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex, constant fa_material_vs& _221, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _612 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float2 _796 = _612.uv;\n    VertexData param_6 = _612;\n    vertex0(param_6, _89, _221);\n    _796 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _641 = fa_view_proj_eye(_89, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _641;\n    float4 param_7 = _641;\n    float4 _644 = fa_retro_snap(param_7, _89);\n    clip = _644;\n    float2 param_8 = _796;\n    float4 param_9 = _644;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _89);\n    float inside = 1.0;\n    if (_89.fa_stereo.x > 0.5)\n    {\n        float _663 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _830 = clip;\n        inside = _830.w + (_663 * _830.x);\n        _830.x = (0.5 * _830.x) + ((0.5 * _663) * _830.w);\n        clip = _830;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_skin& _392 [[buffer(3)]], constant fa_material_vs& _221 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _757 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _392);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _757;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _89, gl_InstanceIndex, _221, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_189",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_362",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_741",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _417)\n{\n    int _642 = int(_417.fa_skin_info.y);\n    return (_642 == (-2)) ? fa_anim_header : _642;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _417, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _652 = fa_morph_header(fa_anim_header, _417);\n    if (_652 < 0)\n    {\n        return;\n    }\n    int param = _652;\n    float4 _661 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _667 = min(int(_661.x), 64);\n    int _671 = int(_661.y);\n    int _676 = max(int(_661.z), 1);\n    int _680 = int(_661.w);\n    int _683 = _680 & 1;\n    int _684 = 1 + _683;\n    int _688 = _684 + ((_680 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _671)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _727;\n    for (int i = 0; i < _667; i++)\n    {\n        int param_1 = (_652 + 1) + (i >> 1);\n        float4 _722 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _727 = _722.xy;\n        }\n        else\n        {\n            _727 = _722.zw;\n        }\n        int _745 = ((int(_727.x) * _671) + int(gl_VertexIndex)) * _688;\n        int param_2 = _745;\n        int param_3 = _676;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _727.y);\n        if (shading)\n        {\n            if (_683 != 0)\n            {\n                int param_4 = _745 + 1;\n                int param_5 = _676;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _727.y);\n            }\n            if ((_680 & 2) != 0)\n            {\n                int param_6 = _745 + _684;\n                int param_7 = _676;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _727.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _804 = tangent;\n    float3 _806 = _804.xyz + dt;\n    tangent.x = _806.x;\n    tangent.y = _806.y;\n    tangent.z = _806.z;\n    bool _820;\n    if (shading)\n    {\n        _820 = int(_417.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _820 = shading;\n    }\n    if (_820)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_680 & 2) != 0)\n        {\n            float4 _836 = tangent;\n            float4 _838 = tangent;\n            float4 _843 = tangent;\n            float3 _845 = _843.xyz * rsqrt(fast::max(dot(_836.xyz, _838.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _845.x;\n            tangent.y = _845.y;\n            tangent.z = _845.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _417, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _417, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _383 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _383) & 65535u);\n    return float((weights[i >> 1] >> _383) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _417)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_417.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _430 = int(_417.fa_skin_layout.x);\n    if (_430 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _447 = as_type<float>(weights[i]);\n            int _460 = base + ((int(joints[i]) + ((_447 < 0.0) ? 256 : 0)) * 3);\n            float _463 = abs(_447);\n            int param = _460;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _463);\n            int param_1 = _460 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _463);\n            int param_2 = _460 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _463);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _430)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _514 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_514 == 0.0)\n            {\n                break;\n            }\n            int _525 = base + (param_6 * 3);\n            total += _514;\n            int param_7 = _525;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _514);\n            int param_8 = _525 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _514);\n            int param_9 = _525 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _514);\n        }\n        if ((_430 < 8) && (total > 0.0))\n        {\n            float4 _563 = float4(total);\n            r0 /= _563;\n            r1 /= _563;\n            r2 /= _563;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _114)\n{\n    float3 _281 = cross(model[1].xyz, model[2].xyz);\n    float _285 = (dot(model[0].xyz, _281) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_281 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _285, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _285), texcoord0 * _114.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _114, constant fa_material_vs& _246)\n{\n    v.world_pos.x += (_114.fa_time.x * _246.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _114, thread uint& gl_InstanceIndex)\n{\n    bool _121 = _114.fa_stereo.x > 0.5;\n    bool _131;\n    if (_121)\n    {\n        _131 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _131 = _121;\n    }\n    float4x4 _133;\n    if (_131)\n    {\n        _133 = _114.fa_view_proj_r;\n    }\n    else\n    {\n        _133 = _114.fa_view_proj;\n    }\n    return _133;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _114)\n{\n    bool _150 = _114.fa_retro.x > 0.0;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_114.fa_retro.x * _114.fa_retro.y, _114.fa_retro.x) * 0.5;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / float2(_174)) * _170) + float2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _114)\n{\n    float2 _198;\n    if (_114.fa_retro.z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _114, thread uint& gl_InstanceIndex, constant fa_material_vs& _246, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _877 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _114);\n    float2 _1076 = _877.uv;\n    VertexData param_6 = _877;\n    vertex0(param_6, _114, _246);\n    _1076 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _906 = fa_view_proj_eye(_114, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _906;\n    float4 param_7 = _906;\n    float4 _909 = fa_retro_snap(param_7, _114);\n    clip = _909;\n    float2 param_8 = _1076;\n    float4 param_9 = _909;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _114);\n    float inside = 1.0;\n    if (_114.fa_stereo.x > 0.5)\n    {\n        float _928 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1118 = clip;\n        inside = _1118.w + (_928 * _1118.x);\n        _1118.x = (0.5 * _1118.x) + ((0.5 * _928) * _1118.w);\n        clip = _1118;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _114 [[buffer(0)]], constant fa_skin& _417 [[buffer(3)]], constant fa_material_vs& _246 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _417, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1042 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _417);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1042;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _114, gl_InstanceIndex, _246, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_215",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_388",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_741",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _83)\n{\n    return _83.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _83)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _83.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _223)\n{\n    v.world_pos.x += (fa_vtime.x * _223.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex)\n{\n    bool _92 = _83.fa_stereo.x > 0.5;\n    bool _102;\n    if (_92)\n    {\n        _102 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83.fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83.fa_view_proj;\n    }\n    return _104;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _83)\n{\n    bool _120 = _83.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83.fa_retro.x * _83.fa_retro.y, _83.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _83)\n{\n    float2 _168;\n    if (_83.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex, constant fa_material_vs& _223, constant fa_vel_params& _389, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _393;\n    if (has_prev)\n    {\n        _393 = _389.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _393 = has_prev;\n    }\n    fa_vtime = fa_time_now(_83);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _408 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _83);\n    float3 _659 = _408.world_pos;\n    float2 _662 = _408.uv;\n    VertexData param_6 = _408;\n    vertex0(param_6, fa_vtime, _223);\n    _659 = param_6.world_pos;\n    _662 = param_6.uv;\n    float4 _422 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _440 = fa_view_proj_eye(_83, gl_InstanceIndex) * _422;\n    float4 clip = _440;\n    float4 param_7 = _440;\n    float4 _446 = fa_retro_snap(param_7, _83);\n    clip = _446;\n    float2 param_8 = _662;\n    float4 param_9 = _446;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _83);\n    fa_pre_depth = -(_83.fa_light_vp * float4(_659, 1.0)).z;\n    fa_pre_r0 = float3(_83.fa_light_vp[0].x, _83.fa_light_vp[1].x, _83.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83.fa_light_vp[0].y, _83.fa_light_vp[1].y, _83.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83.fa_light_vp[0].z, _83.fa_light_vp[1].z, _83.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_393)\n    {\n        fa_vtime.x = _389.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _83);\n        vertex0(param_16, fa_vtime, _223);\n        fa_vel_cur = float3((_389.fa_vel_vp * _422).xyw);\n        fa_vel_prev = float3((_389.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _83 [[buffer(0)]], constant fa_vel_params& _389 [[buffer(2)]], constant fa_material_vs& _223 [[buffer(4)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _83, gl_InstanceIndex, _223, _389, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _199, thread float4& gl_FragCoord)\n{\n    float2 _205;\n    if (_199.fa_retro_b.z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _199, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param = _199.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _973 = base_t;\n    _973.x = _258.x;\n    _973.y = _258.y;\n    _973.z = _258.z;\n    base_t = _973;\n    float4 _274 = (_973 * _199.fa_base_color) * i.vertex_color;\n    float3 _916 = i.world_normal;\n    float2 _939 = float2(0.0);\n    if (_199.fa_maps.z > 0.5)\n    {\n        float param_4 = _199.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0) - float3(1.0);\n        bool _321 = _199.fa_layers_f.w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _939 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199.fa_maps.x;\n            float3 _981 = _337;\n            _981.x = _339.x;\n            _981.y = _339.y;\n            m = _981;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _981;\n            _916 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_10 = _199.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _984 = mrt;\n    _984.x = _370.x;\n    _984.y = _370.y;\n    _984.z = _370.z;\n    mrt = _984;\n    float4 _402 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_14 = _199.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _921 = _199.fa_layers_a.x;\n    float _922 = _199.fa_layers_a.y;\n    float _925 = _199.fa_layers_a.z;\n    float _924 = _199.fa_layers_b.w;\n    float _927 = _199.fa_layers_c.x;\n    if (_199.fa_layers_c.z > 0.5)\n    {\n        if (mod(_199.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _921 *= _414.y;\n            _922 *= _414.z;\n            _924 *= _402.w;\n        }\n        if (_199.fa_layers_c.z > 1.5)\n        {\n            _925 *= mrt.x;\n            _927 *= mrt.w;\n        }\n    }\n    return Surface{ _274.xyz, _274.w, _916, fast::clamp(_199.fa_pbr.x * _370.z, 0.0, 1.0), fast::clamp(_199.fa_pbr.y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_199.fa_maps.y * (_414.x - 1.0)), _199.fa_emissive.xyz + (_199.fa_model_emissive.xyz * _446), _921, _922, _199.fa_layers_b.xyz, _924, _925, _199.fa_layers_a.w, _927, _199.fa_layers_c.y, _199.fa_layers_d.xyz, _199.fa_tr_a.x, _199.fa_tr_a.y, _199.fa_tr_b.xyz, _199.fa_tr_a.z, _199.fa_layers_e.x, _199.fa_layers_e.y, _199.fa_layers_e.z, _199.fa_layers_f.xyz, _199.fa_layers_e.w, _939 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _199 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _787 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _787 = -_787;\n    }\n    float2 param = in.fa_uv;\n    float2 _616 = fa_retro_uv(param, _199, gl_FragCoord);\n    bool _624 = _199.fa_stereo_px.x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199.fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199.fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199.fa_camera_pos;\n    }\n    float3 _646 = fast::normalize(_633.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _787, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _787, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _199, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _661 = fast::normalize(param_3.normal);\n    float3 _676 = fast::normalize(float3(dot(in.fa_pre_r0, _661), dot(in.fa_pre_r1, _661), dot(in.fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / float2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _731 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _406)\n{\n    int _409 = int(_406.fa_skin_info.y);\n    return (_409 == (-2)) ? fa_anim_header : _409;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _406, thread uint& gl_VertexIndex)\n{\n    int _419 = fa_morph_header(fa_anim_header, _406);\n    if (_419 < 0)\n    {\n        return;\n    }\n    int param = _419;\n    float4 _428 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _434 = min(int(_428.x), 64);\n    int _438 = int(_428.y);\n    int _443 = max(int(_428.z), 1);\n    int _447 = int(_428.w);\n    int _450 = _447 & 1;\n    int _451 = 1 + _450;\n    int _455 = _451 + ((_447 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _438)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _494;\n    for (int i = 0; i < _434; i++)\n    {\n        int param_1 = (_419 + 1) + (i >> 1);\n        float4 _489 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _494 = _489.xy;\n        }\n        else\n        {\n            _494 = _489.zw;\n        }\n        int _512 = ((int(_494.x) * _438) + int(gl_VertexIndex)) * _455;\n        int param_2 = _512;\n        int param_3 = _443;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _494.y);\n        if (shading)\n        {\n            if (_450 != 0)\n            {\n                int param_4 = _512 + 1;\n                int param_5 = _443;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _494.y);\n            }\n            if ((_447 & 2) != 0)\n            {\n                int param_6 = _512 + _451;\n                int param_7 = _443;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _494.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _571 = tangent;\n    float3 _573 = _571.xyz + dt;\n    tangent.x = _573.x;\n    tangent.y = _573.y;\n    tangent.z = _573.z;\n    bool _587;\n    if (shading)\n    {\n        _587 = int(_406.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _587 = shading;\n    }\n    if (_587)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_447 & 2) != 0)\n        {\n            float4 _603 = tangent;\n            float4 _605 = tangent;\n            float4 _610 = tangent;\n            float3 _612 = _610.xyz * rsqrt(fast::max(dot(_603.xyz, _605.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _612.x;\n            tangent.y = _612.y;\n            tangent.z = _612.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _406, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _406, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _120)\n{\n    return _120.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120)\n{\n    float3 _293 = cross(model[1].xyz, model[2].xyz);\n    float _297 = (dot(model[0].xyz, _293) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_293 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _297, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _297), texcoord0 * _120.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _258)\n{\n    v.world_pos.x += (fa_vtime.x * _258.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex)\n{\n    bool _128 = _120.fa_stereo.x > 0.5;\n    bool _138;\n    if (_128)\n    {\n        _138 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _138 = _128;\n    }\n    float4x4 _140;\n    if (_138)\n    {\n        _140 = _120.fa_view_proj_r;\n    }\n    else\n    {\n        _140 = _120.fa_view_proj;\n    }\n    return _140;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _120)\n{\n    bool _156 = _120.fa_retro.x > 0.0;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120.fa_retro.x * _120.fa_retro.y, _120.fa_retro.x) * 0.5;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / float2(_180)) * _176) + float2(0.5)) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _120)\n{\n    float2 _204;\n    if (_120.fa_retro.z > 0.5)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _639 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _644 = min(int(_639.x), 64);\n    int _648 = int(_639.y);\n    int _653 = max(int(_639.z), 1);\n    int _657 = int(_639.w);\n    int _665 = (1 + (_657 & 1)) + ((_657 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _648)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _696;\n    for (int i = 0; i < _644; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _691 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _696 = _691.xy;\n        }\n        else\n        {\n            _696 = _691.zw;\n        }\n        int param_2 = ((int(_696.x) * _648) + int(gl_VertexIndex)) * _665;\n        int param_3 = _653;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _696.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _406, thread uint& gl_VertexIndex)\n{\n    int _732 = int(_406.fa_skin_info.z);\n    int hp = _732;\n    if (_732 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _406);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _406, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _406, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex, constant fa_material_vs& _258, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _406, thread uint& gl_VertexIndex, constant fa_vel_params& _841, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _845;\n    if (has_prev)\n    {\n        _845 = _841.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _845 = has_prev;\n    }\n    fa_vtime = fa_time_now(_120);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _860 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _120);\n    float3 _1133 = _860.world_pos;\n    float2 _1136 = _860.uv;\n    VertexData param_6 = _860;\n    vertex0(param_6, fa_vtime, _258);\n    _1133 = param_6.world_pos;\n    _1136 = param_6.uv;\n    float4 _874 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _892 = fa_view_proj_eye(_120, gl_InstanceIndex) * _874;\n    float4 clip = _892;\n    float4 param_7 = _892;\n    float4 _898 = fa_retro_snap(param_7, _120);\n    clip = _898;\n    float2 param_8 = _1136;\n    float4 param_9 = _898;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _120);\n    fa_pre_depth = -(_120.fa_light_vp * float4(_1133, 1.0)).z;\n    fa_pre_r0 = float3(_120.fa_light_vp[0].x, _120.fa_light_vp[1].x, _120.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_120.fa_light_vp[0].y, _120.fa_light_vp[1].y, _120.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_120.fa_light_vp[0].z, _120.fa_light_vp[1].z, _120.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_845)\n    {\n        fa_vtime.x = _841.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _406, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _120);\n        vertex0(param_16, fa_vtime, _258);\n        fa_vel_cur = float3((_841.fa_vel_vp * _874).xyw);\n        fa_vel_prev = float3((_841.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _120 [[buffer(0)]], constant fa_vel_params& _841 [[buffer(2)]], constant fa_skin& _406 [[buffer(3)]], constant fa_material_vs& _258 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _406, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _120, gl_InstanceIndex, _258, fa_pal_tex, fa_pal_smp, fa_morph_tex, _406, gl_VertexIndex, _841, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_228",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_378",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_814",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _386 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _386) & 65535u);\n    return float((weights[i >> 1] >> _386) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _420)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_420.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _432 = int(_420.fa_skin_layout.x);\n    if (_432 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _449 = as_type<float>(weights[i]);\n            int _462 = base + ((int(joints[i]) + ((_449 < 0.0) ? 256 : 0)) * 3);\n            float _465 = abs(_449);\n            int param = _462;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _465);\n            int param_1 = _462 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _465);\n            int param_2 = _462 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _465);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _432)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _516 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_516 == 0.0)\n            {\n                break;\n            }\n            int _527 = base + (param_6 * 3);\n            total += _516;\n            int param_7 = _527;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _516);\n            int param_8 = _527 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _516);\n            int param_9 = _527 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _516);\n        }\n        if ((_432 < 8) && (total > 0.0))\n        {\n            float4 _565 = float4(total);\n            r0 /= _565;\n            r1 /= _565;\n            r2 /= _565;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _113)\n{\n    return _113.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _285 = cross(model[1].xyz, model[2].xyz);\n    float _289 = (dot(model[0].xyz, _285) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_285 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _289, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _289), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _250)\n{\n    v.world_pos.x += (fa_vtime.x * _250.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _148 = _113.fa_retro.x > 0.0;\n    bool _155;\n    if (_148)\n    {\n        _155 = p.w > 0.0;\n    }\n    else\n    {\n        _155 = _148;\n    }\n    if (_155)\n    {\n        float2 _168 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        float2 _184 = (floor(((_169.xy / float2(_172)) * _168) + float2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _196;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _420, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_420.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _650 = int(_420.fa_skin_layout.x);\n    if (_650 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _667 = as_type<float>(weights[i]);\n            int _679 = base + ((int(joints[i]) + ((_667 < 0.0) ? 256 : 0)) * 3);\n            float _682 = abs(_667);\n            int param = _679;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _682);\n            int param_1 = _679 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _682);\n            int param_2 = _679 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _682);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _650)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _733 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_733 == 0.0)\n            {\n                break;\n            }\n            int _744 = base + (param_6 * 3);\n            total += _733;\n            int param_7 = _744;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _733);\n            int param_8 = _744 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _733);\n            int param_9 = _744 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _733);\n        }\n        if ((_650 < 8) && (total > 0.0))\n        {\n            float4 _782 = float4(total);\n            r0 /= _782;\n            r1 /= _782;\n            r2 /= _782;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _420, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1097 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _420, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1097;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, constant fa_material_vs& _250, sampler fa_pal_smp, constant fa_skin& _420, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _900, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _904;\n    if (has_prev)\n    {\n        _904 = _900.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _904 = has_prev;\n    }\n    fa_vtime = fa_time_now(_113);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _919 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float3 _1196 = _919.world_pos;\n    float2 _1199 = _919.uv;\n    VertexData param_6 = _919;\n    vertex0(param_6, fa_vtime, _250);\n    _1196 = param_6.world_pos;\n    _1199 = param_6.uv;\n    float4 _933 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _951 = fa_view_proj_eye(_113, gl_InstanceIndex) * _933;\n    float4 clip = _951;\n    float4 param_7 = _951;\n    float4 _957 = fa_retro_snap(param_7, _113);\n    clip = _957;\n    float2 param_8 = _1199;\n    float4 param_9 = _957;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _113);\n    fa_pre_depth = -(_113.fa_light_vp * float4(_1196, 1.0)).z;\n    fa_pre_r0 = float3(_113.fa_light_vp[0].x, _113.fa_light_vp[1].x, _113.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_113.fa_light_vp[0].y, _113.fa_light_vp[1].y, _113.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_113.fa_light_vp[0].z, _113.fa_light_vp[1].z, _113.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_904)\n    {\n        fa_vtime.x = _900.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _420, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _113);\n        vertex0(param_16, fa_vtime, _250);\n        fa_vel_cur = float3((_900.fa_vel_vp * _933).xyw);\n        fa_vel_prev = float3((_900.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_vel_params& _900 [[buffer(2)]], constant fa_skin& _420 [[buffer(3)]], constant fa_material_vs& _250 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1157 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _420);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1157;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _113, gl_InstanceIndex, _250, fa_pal_smp, _420, fa_prev_pal_tex, _900, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_220",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_392",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_872",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _249 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_249 >> 16) & 255), float((_249 >> 8) & 255), float(_249 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _451)\n{\n    int _892 = int(_451.fa_skin_info.y);\n    return (_892 == (-2)) ? fa_anim_header : _892;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _902 = fa_morph_header(fa_anim_header, _451);\n    if (_902 < 0)\n    {\n        return;\n    }\n    int param = _902;\n    float4 _911 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _917 = min(int(_911.x), 64);\n    int _921 = int(_911.y);\n    int _926 = max(int(_911.z), 1);\n    int _930 = int(_911.w);\n    int _933 = _930 & 1;\n    int _934 = 1 + _933;\n    int _938 = _934 + ((_930 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _921)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _977;\n    for (int i = 0; i < _917; i++)\n    {\n        int param_1 = (_902 + 1) + (i >> 1);\n        float4 _972 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _977 = _972.xy;\n        }\n        else\n        {\n            _977 = _972.zw;\n        }\n        int _995 = ((int(_977.x) * _921) + int(gl_VertexIndex)) * _938;\n        int param_2 = _995;\n        int param_3 = _926;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _977.y);\n        if (shading)\n        {\n            if (_933 != 0)\n            {\n                int param_4 = _995 + 1;\n                int param_5 = _926;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _977.y);\n            }\n            if ((_930 & 2) != 0)\n            {\n                int param_6 = _995 + _934;\n                int param_7 = _926;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _977.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1054 = tangent;\n    float3 _1056 = _1054.xyz + dt;\n    tangent.x = _1056.x;\n    tangent.y = _1056.y;\n    tangent.z = _1056.z;\n    bool _1070;\n    if (shading)\n    {\n        _1070 = int(_451.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1070 = shading;\n    }\n    if (_1070)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_930 & 2) != 0)\n        {\n            float4 _1086 = tangent;\n            float4 _1088 = tangent;\n            float4 _1093 = tangent;\n            float3 _1095 = _1093.xyz * rsqrt(fast::max(dot(_1086.xyz, _1088.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1095.x;\n            tangent.y = _1095.y;\n            tangent.z = _1095.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _451, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _417 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _417) & 65535u);\n    return float((weights[i >> 1] >> _417) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_451.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _463 = int(_451.fa_skin_layout.x);\n    if (_463 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _480 = as_type<float>(weights[i]);\n            int _493 = base + ((int(joints[i]) + ((_480 < 0.0) ? 256 : 0)) * 3);\n            float _496 = abs(_480);\n            int param = _493;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _496);\n            int param_1 = _493 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _496);\n            int param_2 = _493 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _496);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _463)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _547 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_547 == 0.0)\n            {\n                break;\n            }\n            int _558 = base + (param_6 * 3);\n            total += _547;\n            int param_7 = _558;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _547);\n            int param_8 = _558 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _547);\n            int param_9 = _558 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _547);\n        }\n        if ((_463 < 8) && (total > 0.0))\n        {\n            float4 _596 = float4(total);\n            r0 /= _596;\n            r1 /= _596;\n            r2 /= _596;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _144)\n{\n    return _144.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _144)\n{\n    float3 _316 = cross(model[1].xyz, model[2].xyz);\n    float _320 = (dot(model[0].xyz, _316) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_316 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _320, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _320), texcoord0 * _144.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _281)\n{\n    v.world_pos.x += (fa_vtime.x * _281.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _144, thread uint& gl_InstanceIndex)\n{\n    bool _151 = _144.fa_stereo.x > 0.5;\n    bool _161;\n    if (_151)\n    {\n        _161 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _161 = _151;\n    }\n    float4x4 _163;\n    if (_161)\n    {\n        _163 = _144.fa_view_proj_r;\n    }\n    else\n    {\n        _163 = _144.fa_view_proj;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _144)\n{\n    bool _179 = _144.fa_retro.x > 0.0;\n    bool _186;\n    if (_179)\n    {\n        _186 = p.w > 0.0;\n    }\n    else\n    {\n        _186 = _179;\n    }\n    if (_186)\n    {\n        float2 _199 = float2(_144.fa_retro.x * _144.fa_retro.y, _144.fa_retro.x) * 0.5;\n        float4 _200 = p;\n        float _203 = p.w;\n        float _214 = p.w;\n        float2 _215 = (floor(((_200.xy / float2(_203)) * _199) + float2(0.5)) / _199) * _214;\n        p.x = _215.x;\n        p.y = _215.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _144)\n{\n    float2 _227;\n    if (_144.fa_retro.z > 0.5)\n    {\n        _227 = uv * p.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_451.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _681 = int(_451.fa_skin_layout.x);\n    if (_681 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _698 = as_type<float>(weights[i]);\n            int _710 = base + ((int(joints[i]) + ((_698 < 0.0) ? 256 : 0)) * 3);\n            float _713 = abs(_698);\n            int param = _710;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _713);\n            int param_1 = _710 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _713);\n            int param_2 = _710 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _713);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _681)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _764 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_764 == 0.0)\n            {\n                break;\n            }\n            int _775 = base + (param_6 * 3);\n            total += _764;\n            int param_7 = _775;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _764);\n            int param_8 = _775 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _764);\n            int param_9 = _775 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _764);\n        }\n        if ((_681 < 8) && (total > 0.0))\n        {\n            float4 _813 = float4(total);\n            r0 /= _813;\n            r1 /= _813;\n            r2 /= _813;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1122 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1127 = min(int(_1122.x), 64);\n    int _1131 = int(_1122.y);\n    int _1136 = max(int(_1122.z), 1);\n    int _1140 = int(_1122.w);\n    int _1148 = (1 + (_1140 & 1)) + ((_1140 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1131)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1179;\n    for (int i = 0; i < _1127; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1174 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1179 = _1174.xy;\n        }\n        else\n        {\n            _1179 = _1174.zw;\n        }\n        int param_2 = ((int(_1179.x) * _1131) + int(gl_VertexIndex)) * _1148;\n        int param_3 = _1136;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1179.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1215 = int(_451.fa_skin_info.z);\n    int hp = _1215;\n    if (_1215 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _451);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1515 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _451, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1515) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _451, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _144, thread uint& gl_InstanceIndex, constant fa_material_vs& _281, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1319, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1323;\n    if (has_prev)\n    {\n        _1323 = _1319.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1323 = has_prev;\n    }\n    fa_vtime = fa_time_now(_144);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1338 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _144);\n    float3 _1632 = _1338.world_pos;\n    float2 _1635 = _1338.uv;\n    VertexData param_6 = _1338;\n    vertex0(param_6, fa_vtime, _281);\n    _1632 = param_6.world_pos;\n    _1635 = param_6.uv;\n    float4 _1352 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1370 = fa_view_proj_eye(_144, gl_InstanceIndex) * _1352;\n    float4 clip = _1370;\n    float4 param_7 = _1370;\n    float4 _1376 = fa_retro_snap(param_7, _144);\n    clip = _1376;\n    float2 param_8 = _1635;\n    float4 param_9 = _1376;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _144);\n    fa_pre_depth = -(_144.fa_light_vp * float4(_1632, 1.0)).z;\n    fa_pre_r0 = float3(_144.fa_light_vp[0].x, _144.fa_light_vp[1].x, _144.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_144.fa_light_vp[0].y, _144.fa_light_vp[1].y, _144.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_144.fa_light_vp[0].z, _144.fa_light_vp[1].z, _144.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1323)\n    {\n        fa_vtime.x = _1319.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _451, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _144);\n        vertex0(param_16, fa_vtime, _281);\n        fa_vel_cur = float3((_1319.fa_vel_vp * _1352).xyw);\n        fa_vel_prev = float3((_1319.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _144 [[buffer(0)]], constant fa_vel_params& _1319 [[buffer(2)]], constant fa_skin& _451 [[buffer(3)]], constant fa_material_vs& _281 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _451, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1597 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _451);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1597;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _144, gl_InstanceIndex, _281, fa_pal_tex, fa_pal_smp, _451, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1319, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_251",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_423",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1292",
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
    },
    "shadow": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _79)\n{\n    float3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * _79.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _79, constant fa_material_vs& _88)\n{\n    v.world_pos.x += (_79.fa_time.x * _88.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _79 [[buffer(0)]], constant fa_material_vs& _88 [[buffer(4)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _79);\n    vertex0(param_6, _79, _88);\n    out.gl_Position = _79.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 336,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _274)\n{\n    int _277 = int(_274.fa_skin_info.y);\n    return (_277 == (-2)) ? fa_anim_header : _277;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _274, thread uint& gl_VertexIndex)\n{\n    int _287 = fa_morph_header(fa_anim_header, _274);\n    if (_287 < 0)\n    {\n        return;\n    }\n    int param = _287;\n    float4 _296 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _302 = min(int(_296.x), 64);\n    int _306 = int(_296.y);\n    int _311 = max(int(_296.z), 1);\n    int _315 = int(_296.w);\n    int _318 = _315 & 1;\n    int _319 = 1 + _318;\n    int _323 = _319 + ((_315 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _306)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _363;\n    for (int i = 0; i < _302; i++)\n    {\n        int param_1 = (_287 + 1) + (i >> 1);\n        float4 _358 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _363 = _358.xy;\n        }\n        else\n        {\n            _363 = _358.zw;\n        }\n        int _381 = ((int(_363.x) * _306) + int(gl_VertexIndex)) * _323;\n        int param_2 = _381;\n        int param_3 = _311;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _363.y);\n        if (shading)\n        {\n            if (_318 != 0)\n            {\n                int param_4 = _381 + 1;\n                int param_5 = _311;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _363.y);\n            }\n            if ((_315 & 2) != 0)\n            {\n                int param_6 = _381 + _319;\n                int param_7 = _311;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _363.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _440 = tangent;\n    float3 _442 = _440.xyz + dt;\n    tangent.x = _442.x;\n    tangent.y = _442.y;\n    tangent.z = _442.z;\n    bool _456;\n    if (shading)\n    {\n        _456 = int(_274.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _456 = shading;\n    }\n    if (_456)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_315 & 2) != 0)\n        {\n            float4 _472 = tangent;\n            float4 _474 = tangent;\n            float4 _479 = tangent;\n            float3 _481 = _479.xyz * rsqrt(fast::max(dot(_472.xyz, _474.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _481.x;\n            tangent.y = _481.y;\n            tangent.z = _481.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _274, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _274, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109)\n{\n    float3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _159 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _159, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _159), texcoord0 * _109.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _109, constant fa_material_vs& _118)\n{\n    v.world_pos.x += (_109.fa_time.x * _118.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _109 [[buffer(0)]], constant fa_skin& _274 [[buffer(3)]], constant fa_material_vs& _118 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _274, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _109);\n    vertex0(param_9, _109, _118);\n    out.gl_Position = _109.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_109",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_118",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_274",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _251 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _251) & 65535u);\n    return float((weights[i >> 1] >> _251) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _285)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_285.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _298 = int(_285.fa_skin_layout.x);\n    if (_298 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _315 = as_type<float>(weights[i]);\n            int _328 = base + ((int(joints[i]) + ((_315 < 0.0) ? 256 : 0)) * 3);\n            float _331 = abs(_315);\n            int param = _328;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _331);\n            int param_1 = _328 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _331);\n            int param_2 = _328 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _331);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _298)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _382 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_382 == 0.0)\n            {\n                break;\n            }\n            int _393 = base + (param_6 * 3);\n            total += _382;\n            int param_7 = _393;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _382);\n            int param_8 = _393 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _382);\n            int param_9 = _393 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _382);\n        }\n        if ((_298 < 8) && (total > 0.0))\n        {\n            float4 _431 = float4(total);\n            r0 /= _431;\n            r1 /= _431;\n            r2 /= _431;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _99)\n{\n    float3 _143 = cross(model[1].xyz, model[2].xyz);\n    float _148 = (dot(model[0].xyz, _143) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_143 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _148, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _148), texcoord0 * _99.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _99, constant fa_material_vs& _107)\n{\n    v.world_pos.x += (_99.fa_time.x * _107.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _99 [[buffer(0)]], constant fa_skin& _285 [[buffer(3)]], constant fa_material_vs& _107 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _559 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _285);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _559;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _99);\n    vertex0(param_9, _99, _107);\n    out.gl_Position = _99.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_99",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_107",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_285",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _277 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _277) & 65535u);\n    return float((weights[i >> 1] >> _277) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _311)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_311.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _324 = int(_311.fa_skin_layout.x);\n    if (_324 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _341 = as_type<float>(weights[i]);\n            int _354 = base + ((int(joints[i]) + ((_341 < 0.0) ? 256 : 0)) * 3);\n            float _357 = abs(_341);\n            int param = _354;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _357);\n            int param_1 = _354 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _357);\n            int param_2 = _354 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _357);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _324)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _408 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_408 == 0.0)\n            {\n                break;\n            }\n            int _419 = base + (param_6 * 3);\n            total += _408;\n            int param_7 = _419;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _408);\n            int param_8 = _419 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _408);\n            int param_9 = _419 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _408);\n        }\n        if ((_324 < 8) && (total > 0.0))\n        {\n            float4 _457 = float4(total);\n            r0 /= _457;\n            r1 /= _457;\n            r2 /= _457;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _311)\n{\n    int _536 = int(_311.fa_skin_info.y);\n    return (_536 == (-2)) ? fa_anim_header : _536;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _311, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _546 = fa_morph_header(fa_anim_header, _311);\n    if (_546 < 0)\n    {\n        return;\n    }\n    int param = _546;\n    float4 _555 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _561 = min(int(_555.x), 64);\n    int _565 = int(_555.y);\n    int _570 = max(int(_555.z), 1);\n    int _574 = int(_555.w);\n    int _577 = _574 & 1;\n    int _578 = 1 + _577;\n    int _582 = _578 + ((_574 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _565)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _622;\n    for (int i = 0; i < _561; i++)\n    {\n        int param_1 = (_546 + 1) + (i >> 1);\n        float4 _617 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _622 = _617.xy;\n        }\n        else\n        {\n            _622 = _617.zw;\n        }\n        int _640 = ((int(_622.x) * _565) + int(gl_VertexIndex)) * _582;\n        int param_2 = _640;\n        int param_3 = _570;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _622.y);\n        if (shading)\n        {\n            if (_577 != 0)\n            {\n                int param_4 = _640 + 1;\n                int param_5 = _570;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _622.y);\n            }\n            if ((_574 & 2) != 0)\n            {\n                int param_6 = _640 + _578;\n                int param_7 = _570;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _622.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _699 = tangent;\n    float3 _701 = _699.xyz + dt;\n    tangent.x = _701.x;\n    tangent.y = _701.y;\n    tangent.z = _701.z;\n    bool _715;\n    if (shading)\n    {\n        _715 = int(_311.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _715 = shading;\n    }\n    if (_715)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_574 & 2) != 0)\n        {\n            float4 _731 = tangent;\n            float4 _733 = tangent;\n            float4 _738 = tangent;\n            float3 _740 = _738.xyz * rsqrt(fast::max(dot(_731.xyz, _733.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _740.x;\n            tangent.y = _740.y;\n            tangent.z = _740.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _311, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _311, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _125)\n{\n    float3 _169 = cross(model[1].xyz, model[2].xyz);\n    float _174 = (dot(model[0].xyz, _169) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_169 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _174, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _174), texcoord0 * _125.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _125, constant fa_material_vs& _133)\n{\n    v.world_pos.x += (_125.fa_time.x * _133.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _125 [[buffer(0)]], constant fa_skin& _311 [[buffer(3)]], constant fa_material_vs& _133 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _826 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _311);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _311, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _826;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _125);\n    vertex0(param_12, _125, _133);\n    out.gl_Position = _125.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_125",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_133",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_311",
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
