{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _7484 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    float2 _11153;\n    if (_1277.fa_retro_b.z > 0.5)\n    {\n        _11153 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11153 = uv;\n    }\n    return _11153;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    bool _2351 = _1277.fa_cl_info.x < 0.0;\n    bool _2358;\n    if (!_2351)\n    {\n        _2358 = _1277.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _2358 = _2351;\n    }\n    bool _2366;\n    if (!_2358)\n    {\n        _2366 = _1277.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _2366 = _2358;\n    }\n    bool _2373;\n    if (!_2366)\n    {\n        _2373 = _1277.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _2373 = _2366;\n    }\n    bool _2380;\n    if (!_2373)\n    {\n        _2380 = _1277.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2380 = _2373;\n    }\n    if (_2380)\n    {\n        return float4(0.0);\n    }\n    float4 _2389 = float4(world_pos, 1.0);\n    float _2395 = dot(_1277.fa_cl_vpw, _2389);\n    if (!(_2395 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2417 = float2(dot(_1277.fa_cl_vpx, _2389), dot(_1277.fa_cl_vpy, _2389)) / float2(_2395);\n    int _2421 = int(_1277.fa_cl_grid.x);\n    int _2425 = int(_1277.fa_cl_grid.y);\n    int param = (int(_1277.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_1277.fa_cl_fwd.xyz, world_pos) + _1277.fa_cl_fwd.w, _1277.fa_cl_grid.w) / _1277.fa_cl_grid.w) * _1277.fa_cl_grid.z)), 0, int(_1277.fa_cl_info.y) - 1) * _2425) + clamp(int(floor(((_2417.y * 0.5) + 0.5) * _1277.fa_cl_grid.y)), 0, _2425 - 1)) * _2421)) + clamp(int(floor(((_2417.x * 0.5) + 0.5) * _1277.fa_cl_grid.x)), 0, _2421 - 1);\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    float3 param = world_pos;\n    float4 _2501 = fa_cluster_texel(param, fa_shadow_smp, _1277, fa_light_tex);\n    return int2(int(_2501.x), int(_2501.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _9466 = dot(_1277.fa_ct_fwd.xyz, world_pos) + _1277.fa_ct_fwd.w;\n    float _9469 = fwidth(_9466);\n    bool _9472 = _1277.fa_ct_b.y > 0.5;\n    bool _9479;\n    if (!_9472)\n    {\n        _9479 = _1277.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _9479 = _9472;\n    }\n    if (_9479)\n    {\n        fa_rt_slope = fast::min(1.5 * _9469, 0.100000001490116119384765625 * _9466);\n    }\n    fa_cl_ndir = int(_1277.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9494 = fa_cluster_lookup(param, fa_shadow_smp, _1277, fa_light_tex);\n    fa_cl_slot = _9494.x;\n    fa_cl_local = _9494.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _10732;\n    if (info.x < 0.0)\n    {\n        _10732 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10732 = info.x;\n    }\n    int _10743 = int(_10732);\n    int param = _10743 + (level0 >> 1);\n    float4 _10750 = fa_vt_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _10755;\n    if ((level0 & 1) == 0)\n    {\n        _10755 = _10750.xy;\n    }\n    else\n    {\n        _10755 = _10750.zw;\n    }\n    float2 _10773 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10776 = fract(uv);\n    float2 _10790 = fast::min(floor((_10776 * _10773) * float2(0.0078125)), ceil(_10773 * float2(0.0078125)) - float2(1.0));\n    int _10806 = (int(_10755.x) + (int(_10790.y) * int(_10755.y))) + int(_10790.x);\n    int param_1 = (_10743 + 8) + (_10806 >> 2);\n    float4 _10814 = fa_vt_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _10817 = _10806 & 3;\n    float _10821;\n    if (_10817 == 0)\n    {\n        _10821 = _10814.x;\n    }\n    else\n    {\n        float _10829;\n        if (_10817 == 1)\n        {\n            _10829 = _10814.y;\n        }\n        else\n        {\n            float _10837;\n            if (_10817 == 2)\n            {\n                _10837 = _10814.z;\n            }\n            else\n            {\n                _10837 = _10814.w;\n            }\n            _10829 = _10837;\n        }\n        _10821 = _10829;\n    }\n    float _10851 = fast::max(_10821 - 1.0, 0.0);\n    float _10855 = floor(_10851 * 0.000244140625);\n    float _10860 = _10851 - (_10855 * 4096.0);\n    float _10864 = floor(_10860 * 0.015625);\n    float2 _10880 = fast::max(floor(info.yz * exp2(-_10855)), float2(1.0));\n    return float4((((float2(_10860 - (_10864 * 64.0), _10864) * 136.0) + float2(4.0)) + fast::clamp((_10776 * _10880) - (fast::min(floor(_10790 * exp2(float(level0) - _10855)), ceil(_10880 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _10880 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float2 _10933 = dx * info.yz;\n    float2 _10938 = dy * info.yz;\n    float _10942 = dot(_10933, _10933);\n    float _10946 = dot(_10938, _10938);\n    float _10967 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10976 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10942, _10946), fast::max(_10942, _10946) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _10967);\n    float _10979 = floor(_10976);\n    weight = _10976 - _10979;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10979);\n    fine = fa_vt_page(param, param_1, param_2, fa_shadow_smp, fa_light_tex);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_10979 + 1.0, _10967));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _11006 = dx * tap.zw;\n    float2 _11011 = dy * tap.zw;\n    float _11019 = fast::max(length(_11006), length(_11011)) * side;\n    float _11023;\n    if (_11019 > 4.0)\n    {\n        _11023 = 4.0 / _11019;\n    }\n    else\n    {\n        _11023 = 1.0;\n    }\n    return float4(_11006 * _11023, _11011 * _11023);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _11065 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _11071 = fast::min(_11065, float2(128.0) - _11065);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_11071.x, _11071.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _11137 = fa_linear_to_srgb(param);\n        c = _11137;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _11145 = fa_srgb_to_linear(param_1);\n            c = _11145;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _1089;\n    if (bool(i.front_facing))\n    {\n        _1089 = i.world_normal;\n    }\n    else\n    {\n        _1089 = -i.world_normal;\n    }\n    float3 _1112 = fast::normalize(i.world_tangent.xyz - (_1089 * dot(_1089, i.world_tangent.xyz)));\n    float3 _1135 = fast::normalize(((_1112 * m.x) + ((cross(_1089, _1112) * i.world_tangent.w) * m.y)) + (_1089 * m.z));\n    float3 _1138;\n    if (bool(i.front_facing))\n    {\n        _1138 = _1135;\n    }\n    else\n    {\n        _1138 = -_1135;\n    }\n    return _1138;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _11282 = dfdx(i.uv);\n    float2 _11286 = dfdy(i.uv);\n    float4 base_t;\n    if (_1277.fa_vt[0].z > 0.5)\n    {\n        float4 param = _1277.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _11282;\n        float2 param_3 = _11286;\n        float param_4 = _1277.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_shadow_smp, fa_light_tex);\n        float2 param_8 = _11282;\n        float2 param_9 = _11286;\n        float4 param_10 = param_5;\n        float param_11 = _1277.fa_vt[0].w;\n        float4 _11326 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _11282;\n        float2 param_13 = _11286;\n        float4 param_14 = param_6;\n        float param_15 = _1277.fa_vt[0].w;\n        float4 _11337 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_11326.xy, _11326.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_11337.xy, _11337.zw)), float4(param_7));\n        if (_1277.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _1277.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_19 = _1277.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11396 = fa_tex_fix(param_21, param_22);\n    float4 _17509 = base_t;\n    _17509.x = _11396.x;\n    _17509.y = _11396.y;\n    _17509.z = _11396.z;\n    base_t = _17509;\n    float4 _11410 = (_17509 * _1277.fa_base_color) * i.vertex_color;\n    float3 _17140 = i.world_normal;\n    float2 _17163 = float2(0.0);\n    if (_1277.fa_maps.z > 0.5)\n    {\n        float2 _11430 = dfdx(i.uv);\n        float2 _11434 = dfdy(i.uv);\n        float4 normal_t;\n        if (_1277.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _1277.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11430;\n            float2 param_26 = _11434;\n            float param_27 = _1277.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_light_tex);\n            float2 param_31 = _11430;\n            float2 param_32 = _11434;\n            float4 param_33 = param_28;\n            float param_34 = _1277.fa_vt[1].w;\n            float4 _11473 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11430;\n            float2 param_36 = _11434;\n            float4 param_37 = param_29;\n            float param_38 = _1277.fa_vt[1].w;\n            float4 _11484 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_11473.xy, _11473.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_11484.xy, _11484.zw)), float4(param_30));\n            if (_1277.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _1277.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n        }\n        float param_42 = _1277.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11543 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11543 * 2.0) - float3(1.0);\n        bool _11550 = _1277.fa_layers_f.w > 0.5;\n        bool _11557;\n        if (_11550)\n        {\n            _11557 = _1277.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _11557 = _11550;\n        }\n        if (_11557)\n        {\n            _17163 = m.xy;\n        }\n        else\n        {\n            float3 _11566 = m;\n            float2 _11568 = _11566.xy * _1277.fa_maps.x;\n            float3 _17518 = _11566;\n            _17518.x = _11568.x;\n            _17518.y = _11568.y;\n            m = _17518;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17518;\n            _17140 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11582 = dfdx(i.uv);\n    float2 _11586 = dfdy(i.uv);\n    float4 mrt;\n    if (_1277.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _1277.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11582;\n        float2 param_51 = _11586;\n        float param_52 = _1277.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_shadow_smp, fa_light_tex);\n        float2 param_56 = _11582;\n        float2 param_57 = _11586;\n        float4 param_58 = param_53;\n        float param_59 = _1277.fa_vt[2].w;\n        float4 _11625 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11582;\n        float2 param_61 = _11586;\n        float4 param_62 = param_54;\n        float param_63 = _1277.fa_vt[2].w;\n        float4 _11636 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_11625.xy, _11625.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_11636.xy, _11636.zw)), float4(param_55));\n        if (_1277.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _1277.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_67 = _1277.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11694 = fa_tex_fix(param_69, param_70);\n    float4 _17522 = mrt;\n    _17522.x = _11694.x;\n    _17522.y = _11694.y;\n    _17522.z = _11694.z;\n    mrt = _17522;\n    float2 _11718 = dfdx(i.uv);\n    float2 _11722 = dfdy(i.uv);\n    float4 occ_t;\n    if (_1277.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _1277.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11718;\n        float2 param_74 = _11722;\n        float param_75 = _1277.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_shadow_smp, fa_light_tex);\n        float2 param_79 = _11718;\n        float2 param_80 = _11722;\n        float4 param_81 = param_76;\n        float param_82 = _1277.fa_vt[3].w;\n        float4 _11761 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11718;\n        float2 param_84 = _11722;\n        float4 param_85 = param_77;\n        float param_86 = _1277.fa_vt[3].w;\n        float4 _11772 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_11761.xy, _11761.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_11772.xy, _11772.zw)), float4(param_78));\n        if (_1277.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _1277.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    float param_90 = _1277.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11831 = fa_tex_fix(param_92, param_93);\n    float2 _11843 = dfdx(i.uv);\n    float2 _11847 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_1277.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _1277.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11843;\n        float2 param_97 = _11847;\n        float param_98 = _1277.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_shadow_smp, fa_light_tex);\n        float2 param_102 = _11843;\n        float2 param_103 = _11847;\n        float4 param_104 = param_99;\n        float param_105 = _1277.fa_vt[4].w;\n        float4 _11886 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11843;\n        float2 param_107 = _11847;\n        float4 param_108 = param_100;\n        float param_109 = _1277.fa_vt[4].w;\n        float4 _11897 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_11886.xy, _11886.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_11897.xy, _11897.zw)), float4(param_101));\n        if (_1277.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _1277.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_1277.fa_env_horizon.w));\n    }\n    if (_1277.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _1277.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11967 = fa_tex_fix(param_115, param_116);\n    float _17145 = _1277.fa_layers_a.x;\n    float _17146 = _1277.fa_layers_a.y;\n    float _17149 = _1277.fa_layers_a.z;\n    float _17148 = _1277.fa_layers_b.w;\n    float _17151 = _1277.fa_layers_c.x;\n    if (_1277.fa_layers_c.z > 0.5)\n    {\n        if (mod(_1277.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _17145 *= _11831.y;\n            _17146 *= _11831.z;\n            _17148 *= occ_t.w;\n        }\n        if (_1277.fa_layers_c.z > 1.5)\n        {\n            _17149 *= mrt.x;\n            _17151 *= mrt.w;\n        }\n    }\n    return Surface{ _11410.xyz, _11410.w, _17140, fast::clamp(_1277.fa_pbr.x * _11694.z, 0.0, 1.0), fast::clamp(_1277.fa_pbr.y * _11694.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_1277.fa_maps.y * (_11831.x - 1.0)), _1277.fa_emissive.xyz + (_1277.fa_model_emissive.xyz * _11967), _17145, _17146, _1277.fa_layers_b.xyz, _17148, _17149, _1277.fa_layers_a.w, _17151, _1277.fa_layers_c.y, _1277.fa_layers_d.xyz, _1277.fa_tr_a.x, _1277.fa_tr_a.y, _1277.fa_tr_b.xyz, _1277.fa_tr_a.z, _1277.fa_layers_e.x, _1277.fa_layers_e.y, _1277.fa_layers_e.z, _1277.fa_layers_f.xyz, _1277.fa_layers_e.w, _17163 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> height, sampler height_smp)\n{\n    s.albedo *= mix(0.5, 1.0, height.sample(height_smp, i.uv).x);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _14860 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _14865;\n    if ((level0 & 1) == 0)\n    {\n        _14865 = _14860.xy;\n    }\n    else\n    {\n        _14865 = _14860.zw;\n    }\n    float2 _14883 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _14897 = fast::min(floor((uv * _14883) * float2(0.0078125)), ceil(_14883 * float2(0.0078125)) - float2(1.0));\n    int _14913 = (int(_14865.x) + (int(_14897.y) * int(_14865.y))) + int(_14897.x);\n    int param_1 = (base_levels + 8) + (_14913 >> 2);\n    float4 _14921 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _14924 = _14913 & 3;\n    float _14928;\n    if (_14924 == 0)\n    {\n        _14928 = _14921.x;\n    }\n    else\n    {\n        float _14936;\n        if (_14924 == 1)\n        {\n            _14936 = _14921.y;\n        }\n        else\n        {\n            float _14944;\n            if (_14924 == 2)\n            {\n                _14944 = _14921.z;\n            }\n            else\n            {\n                _14944 = _14921.w;\n            }\n            _14936 = _14944;\n        }\n        _14928 = _14936;\n    }\n    float _14958 = fast::max(_14928 - 1.0, 0.0);\n    float _14962 = floor(_14958 * 0.000244140625);\n    float _14967 = _14958 - (_14962 * 4096.0);\n    float _14971 = floor(_14967 * 0.015625);\n    float2 _14987 = fast::max(floor(g0.yz * exp2(-_14962)), float2(1.0));\n    return float4(((float2(_14967 - (_14971 * 64.0), _14971) * 136.0) + float2(4.0)) + fast::clamp((uv * _14987) - (fast::min(floor(_14897 * exp2(float(level0) - _14962)), ceil(_14987 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _14987);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _15034 = int(_1277.fa_retro_b.w + 0.5);\n    int param = _15034 - 1;\n    float4 _15039 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = _15034;\n    float4 _15044 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _15034 + 1;\n    float4 _15049 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = _15034 + 2;\n    float4 _15054 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    int param_4 = _15034 + 3;\n    float4 _15059 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _15034 + 4;\n    float4 _15064 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    float4 _15070 = float4(world, 1.0);\n    float _15077 = dot(_15044, _15070);\n    float3 _15084 = dfdx(world);\n    float3 _15087 = dfdy(world);\n    float2 _15092 = _15059.xy;\n    float2 _15095 = (float3(dot(_15039, _15070), _15077, dot(_15049, _15070)).xz * _15092) + float2(0.5);\n    bool _15099 = any(_15095 < float2(0.0));\n    bool _15106;\n    if (!_15099)\n    {\n        _15106 = any(_15095 > float2(1.0));\n    }\n    else\n    {\n        _15106 = _15099;\n    }\n    if (_15106)\n    {\n        return;\n    }\n    float3 _15112 = _15039.xyz;\n    float3 _15116 = _15049.xyz;\n    float2 _15124 = _15054.yz;\n    float2 _15125 = (float2(dot(_15112, _15084), dot(_15116, _15084)) * _15092) * _15124;\n    float2 _15141 = (float2(dot(_15112, _15087), dot(_15116, _15087)) * _15092) * _15124;\n    float _15145 = dot(_15125, _15125);\n    float _15149 = dot(_15141, _15141);\n    float4 param_6 = _15054;\n    int param_7 = int(_15054.x + 0.5);\n    float2 param_8 = _15095;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_15145, _15149), fast::max(_15145, _15149) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _15059.z - 1.0));\n    float4 _15182 = fa_ground_page(param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex);\n    float2 _15187 = _15182.xy - float2(0.5);\n    float2 _15190 = floor(_15187);\n    int2 _15191 = int2(_15190);\n    float2 _15202 = _15187 - _15190;\n    float4 _15209 = fa_emissive_tex.read(uint2(_15191), 0);\n    float4 _15217 = fa_emissive_tex.read(uint2((_15191 + int2(1, 0))), 0);\n    float4 _15225 = fa_emissive_tex.read(uint2((_15191 + int2(0, 1))), 0);\n    float4 _15233 = fa_emissive_tex.read(uint2((_15191 + int2(1))), 0);\n    int2 _15240 = _15191 + int2(int(_15054.w + 0.5), 0);\n    float4 _15242 = fa_emissive_tex.read(uint2(_15240), 0);\n    float4 _15252 = fa_emissive_tex.read(uint2((_15240 + int2(1, 0))), 0);\n    float4 _15262 = fa_emissive_tex.read(uint2((_15240 + int2(0, 1))), 0);\n    float4 _15272 = fa_emissive_tex.read(uint2((_15240 + int2(1))), 0);\n    float _15283 = ((_15209.w * 65280.0) + (_15242.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15292 = ((_15217.w * 65280.0) + (_15252.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15301 = ((_15225.w * 65280.0) + (_15262.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15310 = ((_15233.w * 65280.0) + (_15272.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15317 = _15202.x;\n    float _15325 = _15202.y;\n    float _15328 = _15064.y;\n    float _15343 = 1.0 - smoothstep(0.0, _1277.fa_leaf_b.w, (_15077 - (_15064.x + (mix(mix(_15283, _15292, _15317), mix(_15301, _15310, _15317), _15325) * _15328))) * _15064.z);\n    if (_15343 <= 0.0)\n    {\n        return;\n    }\n    float4 _15354 = float4(_15317);\n    float4 _15364 = float4(_15325);\n    float4 _15365 = mix(mix(_15209, _15217, _15354), mix(_15225, _15233, _15354), _15364);\n    float4 _15382 = mix(mix(_15242, _15252, _15354), mix(_15262, _15272, _15354), _15364);\n    float2 _15392 = float2(1.0) / fast::max(_15092 * _15182.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _15430 = (_15382.xy * 2.0) - float2(1.0);\n    float3 _15450 = (fast::normalize(float3(-((mix(_15292 - _15283, _15310 - _15301, _15325) * _15328) / _15392.x), 1.0, -((mix(_15301 - _15283, _15310 - _15292, _15317) * _15328) / _15392.y))) * sqrt(fast::max(1.0 - dot(_15430, _15430), 0.0))) + float3(_15430.x, 0.0, _15430.y);\n    float3 _15475;\n    if (_15059.w > 0.5)\n    {\n        float3 param_10 = _15365.xyz;\n        float param_11 = 1.0;\n        float3 _15482 = fa_tex_fix(param_10, param_11);\n        _15475 = _15482;\n    }\n    else\n    {\n        _15475 = _15365.xyz;\n    }\n    float3 _15488 = float3(_15343);\n    s.albedo = mix(s.albedo, _15475, _15488);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_15112 * _15450.x) + (_15044.xyz * _15450.y)) + (_15116 * _15450.z)), _15488));\n    s.roughness = mix(s.roughness, _15382.z, _15343);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2581 = rect.zw - rect.xy;\n    float2 _2585 = _2581 * atlas;\n    float2 _2589 = ddx * _2585;\n    float2 _2593 = ddy * _2585;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2581)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2589, _2589), dot(_2593, _2593)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2626 = _1277.fa_counts.y < 0.5;\n    bool _2633;\n    if (!_2626)\n    {\n        _2633 = _1277.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2633 = _2626;\n    }\n    if (_2633)\n    {\n        return;\n    }\n    float3 _2639 = dfdx(world_pos);\n    float3 _2642 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2646 = fa_cluster_texel(param, fa_shadow_smp, _1277, fa_light_tex);\n    int _2650 = int(_2646.w);\n    if (_2650 < 1)\n    {\n        return;\n    }\n    int _2660 = int(_1277.fa_counts.y + 0.5);\n    int param_1 = _2660;\n    float4 _2664 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    float2 _2667 = _2664.yz;\n    int _2671 = int(_2664.w);\n    int param_2 = _2660 + 1;\n    float4 _2676 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _2677 = _2676.x;\n    int _2683 = int(_1277.fa_counts.w + 0.5) - 1;\n    int _2687 = int(_2646.z);\n    float3 _2952;\n    for (int k = 0; k < _2650; k++)\n    {\n        int _2700 = _2687 + k;\n        int param_3 = _2671 + (_2700 >> 2);\n        int _2717 = (_2660 + 2) + (int(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex)[_2700 & 3]) * 7);\n        int param_4 = _2717 + 6;\n        float4 _2722 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        if (((int(_2722.w + 0.5) >> _2683) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2717;\n        float4 _2737 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        int param_6 = _2717 + 1;\n        float4 _2742 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n        int param_7 = _2717 + 2;\n        float4 _2747 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n        float3 _2750 = _2737.xyz;\n        float _2755 = dot(_2750, world_pos) + _2737.w;\n        float3 _2757 = _2742.xyz;\n        float _2762 = dot(_2757, world_pos) + _2742.w;\n        float3 _2764 = _2747.xyz;\n        float _2769 = dot(_2764, world_pos) + _2747.w;\n        bool _2774 = abs(_2755) > 0.5;\n        bool _2782;\n        if (!_2774)\n        {\n            _2782 = abs(_2762) > 0.5;\n        }\n        else\n        {\n            _2782 = _2774;\n        }\n        bool _2790;\n        if (!_2782)\n        {\n            _2790 = abs(_2769) > 0.5;\n        }\n        else\n        {\n            _2790 = _2782;\n        }\n        if (_2790)\n        {\n            continue;\n        }\n        float _2805 = fast::clamp(dot(geo_normal, fast::normalize(_2764)) * _2722.z, 0.0, 1.0);\n        if (_2805 <= 0.0)\n        {\n            continue;\n        }\n        float _2825 = (fast::clamp((0.5 - abs(_2769)) * 10.0, 0.0, 1.0) * _2805) * _2722.x;\n        float2 _2833 = float2(_2755 + 0.5, 0.5 - _2762);\n        float2 _2843 = float2(dot(_2750, _2639), dot(_2757, _2639));\n        float2 _2853 = float2(dot(_2750, _2642), dot(_2757, _2642));\n        int param_8 = _2717 + 5;\n        float4 _2858 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n        int param_9 = _2717 + 3;\n        float4 _2863 = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        int param_10 = _2717 + 4;\n        float4 _2868 = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n        float tex_a = 1.0;\n        float3 col = _2858.xyz;\n        bool _2878 = _2863.z > _2863.x;\n        if (_2878)\n        {\n            float4 param_11 = _2863;\n            float2 param_12 = _2833;\n            float2 param_13 = _2667;\n            float2 param_14 = _2843;\n            float2 param_15 = _2853;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2677 > 0.5) && (_2677 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2904 = fa_dc_to_linear(param_16);\n                float4 _17259 = tx;\n                _17259.x = _2904.x;\n                _17259.y = _2904.y;\n                _17259.z = _2904.z;\n                tx = _17259;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2825 * tex_a) * _2858.w, 0.0, 1.0)));\n        if (_2868.z > _2868.x)\n        {\n            float4 param_17 = _2868;\n            float2 param_18 = _2833;\n            float2 param_19 = _2667;\n            float2 param_20 = _2843;\n            float2 param_21 = _2853;\n            float4 _2948 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2677 > 1.5)\n            {\n                float3 param_22 = _2948.xyz;\n                float3 _2958 = fa_dc_to_srgb(param_22);\n                _2952 = _2958;\n            }\n            else\n            {\n                _2952 = _2948.xyz;\n            }\n            float3 _2967 = (_2952 * 2.0) - float3(1.0);\n            float2 _2972 = _2967.xy * _2722.y;\n            float3 _2994 = (fast::normalize(_2750) * _2972.x) + (fast::normalize(_2757) * _2972.y);\n            float3 _2997 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2997, fast::normalize((_2997 * fast::max(_2967.z, 0.0500000007450580596923828125)) + (_2994 - (_2997 * dot(_2997, _2994)))), float3(fast::clamp(_2825 * (_2878 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    bool _12296 = ix < org.x;\n    bool _12305;\n    if (!_12296)\n    {\n        _12305 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12305 = _12296;\n    }\n    bool _12313;\n    if (!_12305)\n    {\n        _12313 = iz < org.y;\n    }\n    else\n    {\n        _12313 = _12305;\n    }\n    bool _12322;\n    if (!_12313)\n    {\n        _12322 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12322 = _12313;\n    }\n    if (_12322)\n    {\n        return 0.0;\n    }\n    int _12332 = ((ix & 31) * 32) + (iz & 31);\n    int _12337 = base + (_12332 >> 2);\n    float4 _12348 = fa_light_tex.read(uint2(int2(_12337 & 1023, _12337 >> 10)), 0);\n    int _12351 = _12332 & 3;\n    float _12355;\n    if (_12351 == 0)\n    {\n        _12355 = _12348.x;\n    }\n    else\n    {\n        float _12363;\n        if (_12351 == 1)\n        {\n            _12363 = _12348.y;\n        }\n        else\n        {\n            float _12371;\n            if (_12351 == 2)\n            {\n                _12371 = _12348.z;\n            }\n            else\n            {\n                _12371 = _12348.w;\n            }\n            _12363 = _12371;\n        }\n        _12355 = _12363;\n    }\n    return float(y < (_12355 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    if (_1277.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _12401 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _12406 = _12401.xz - float2(0.5);\n    float2 _12409 = floor(_12406);\n    float2 _12413 = _12406 - _12409;\n    int _12417 = int(_12409.x);\n    int _12421 = int(_12409.y);\n    int _12425 = int(_1277.fa_weather3.x);\n    int2 _12433 = int2(int(_1277.fa_weather3.y), int(_1277.fa_weather3.z));\n    int param = _12417;\n    int param_1 = _12421;\n    float _12441 = _12401.y;\n    float param_2 = _12441;\n    int param_3 = _12425;\n    int2 param_4 = _12433;\n    int _12449 = _12417 + 1;\n    int param_5 = _12449;\n    int param_6 = _12421;\n    float param_7 = _12441;\n    int param_8 = _12425;\n    int2 param_9 = _12433;\n    int _12463 = _12421 + 1;\n    int param_10 = _12417;\n    int param_11 = _12463;\n    float param_12 = _12441;\n    int param_13 = _12425;\n    int2 param_14 = _12433;\n    int param_15 = _12449;\n    int param_16 = _12463;\n    float param_17 = _12441;\n    int param_18 = _12425;\n    int2 param_19 = _12433;\n    float _12493 = _12413.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex), _12493), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_shadow_smp, fa_light_tex), _12493), _12413.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _1277)\n{\n    return _1277.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _12083 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _12093 = _12083 + float3(dot(_12083, _12083.yzx + float3(33.3300018310546875)));\n    return fract((_12093.x + _12093.y) * _12093.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _12107 = floor(p);\n    float2 _12110 = fract(p);\n    float2 _12118 = (_12110 * _12110) * (float2(3.0) - (_12110 * 2.0));\n    float2 _12123 = mod(_12107, float2(period));\n    float2 _12130 = mod(_12107 + float2(1.0), float2(period));\n    float2 param = _12123;\n    float2 param_1 = float2(_12130.x, _12123.y);\n    float _12142 = _12118.x;\n    float2 param_2 = float2(_12123.x, _12130.y);\n    float2 param_3 = _12130;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _12142), mix(fa_hash21(param_2), fa_hash21(param_3), _12142), _12118.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _1277)\n{\n    float _12185 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_12185 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _12193 = xz * 3.0;\n    float2 _12199 = mod(floor(_12193), float2(3840.0));\n    float2 param = _12199 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _12217 = fract(_12193) - float2(0.5);\n    float2 param_1 = _12199 + float2(3.0);\n    float2 param_2 = _12199 + float2(29.0);\n    float2 _12235 = _12217 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _12199 + float2(17.0);\n    float _12247 = fract((_1277.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _12250 = length(_12235);\n    float _12255 = _12250 - (_12247 * 0.3499999940395355224609375);\n    return (_12235 / float2(fast::max(_12250, 9.9999997473787516355514526367188e-05))) * ((sin(_12255 * 70.0) * (((1.0 - _12247) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_12255)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_12217.x), abs(_12217.y))))) * _12185);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    float _12509 = fast::clamp(_1277.fa_weather.x, 0.0, 1.0);\n    float wet = _12509;\n    float _12513 = fast::clamp(_1277.fa_weather.y, 0.0, 1.0);\n    float snow = _12513;\n    float _12517 = fast::clamp(_1277.fa_weather.w, 0.0, 1.0);\n    float pud = _12517;\n    if (((_12509 <= 0.0) && (_12513 <= 0.0)) && (_12517 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12535 = 1.0 - fa_shelter(param, fa_shadow_smp, _1277, fa_light_tex, fa_world_pos);\n    float _12537 = wet;\n    float _12538 = _12537 * _12535;\n    wet = _12538;\n    float _12540 = snow;\n    float _12541 = _12540 * _12535;\n    snow = _12541;\n    float _12543 = pud;\n    float _12544 = _12543 * _12535;\n    pud = _12544;\n    if (((_12538 <= 0.0) && (_12541 <= 0.0)) && (_12544 <= 0.0))\n    {\n        return;\n    }\n    float3 _12559 = s.normal;\n    float _12563 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_12559).y);\n    float _12566 = s.metallic;\n    float _12568 = 1.0 - fast::clamp(_12566, 0.0, 1.0);\n    float _12572 = 1.0 - _12563;\n    float _12573 = wet * _12572;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12573) * _12568));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _12573);\n    float _12596 = (0.300000011920928955078125 * _12573) * _12568;\n    if (_12596 > s.clearcoat)\n    {\n        s.clearcoat = _12596;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12609;\n    if (pud > 0.0)\n    {\n        _12609 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12609 = 0.0;\n    }\n    if (_12609 > 0.0)\n    {\n        float2 _12627 = fa_world_pos.xz + fa_weather_origin(_1277);\n        float2 param_1 = _12627 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_12627 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12659 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12609) * _12572;\n        if (_12659 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_12659));\n            float _12674 = fast::clamp(_1277.fa_weather2.x, 0.0, 1.0);\n            if (_12674 > 0.0)\n            {\n                float2 param_5 = _12627;\n                float param_6 = _12674;\n                float param_7 = fa_footprint;\n                float2 _12686 = fa_ripples(param_5, param_6, param_7, _1277);\n                n += (float3(_12686.x, 0.0, _12686.y) * _12659);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12659));\n            s.metallic *= (1.0 - _12659);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12659);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12659);\n            s.clearcoat = fast::max(s.clearcoat, _12659);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_1277.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_12563 * 0.949999988079071044921875));\n    s.metallic *= _12572;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12563);\n    s.clearcoat *= _12572;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _13388 = float(3 << rootLevel);\n    float span = _13388;\n    float3 _13394 = floor(rel / float3(_13388));\n    bool _13397 = any(_13394 < float3(0.0));\n    bool _13405;\n    if (!_13397)\n    {\n        _13405 = any(_13394 >= dims);\n    }\n    else\n    {\n        _13405 = _13397;\n    }\n    if (_13405)\n    {\n        return 0;\n    }\n    int _13425 = int((_13394.x + (dims.x * (_13394.y + (dims.y * _13394.z)))) + 0.5);\n    int param = base + (_13425 / 4);\n    int code = int(fa_light_texel(param, fa_shadow_smp, fa_light_tex)[_13425 & 3]);\n    float3 org = _13394 * span;\n    int _13443 = rootLevel + 2;\n    for (int k = 0; (k < _13443) && (code > 0); k++)\n    {\n        float _13456 = span;\n        float _13457 = _13456 * 0.5;\n        span = _13457;\n        float3 _13459 = org;\n        float3 _13464 = step(_13459 + float3(_13457), rel);\n        org = _13459 + (_13464 * _13457);\n        int _13482 = int(((_13464.x + (2.0 * _13464.y)) + (4.0 * _13464.z)) + 0.5);\n        int param_1 = (base + code) + (_13482 / 4);\n        code = int(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex)[_13482 & 3]);\n    }\n    int _13499;\n    if (code < 0)\n    {\n        _13499 = -code;\n    }\n    else\n    {\n        _13499 = 0;\n    }\n    return _13499;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _6590 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6593 = _6590.x;\n    float _6595 = _6590.z;\n    float2 e = float2(_6593, _6595);\n    if (_6590.y < 0.0)\n    {\n        e = float2((1.0 - abs(_6595)) * ((_6593 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6593)) * ((_6595 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, sampler fa_shadow_smp, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _13514 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13522 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13530 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _13534 = fast::max(_13514.w, 9.9999997473787516355514526367188e-05);\n    float3 _13542 = (fa_world_pos - _13514.xyz) / float3(_13534);\n    int _13549 = region + int(_13530.x + 0.5);\n    int param_3 = _13549;\n    float3 param_4 = _13542;\n    float3 param_5 = _13522.xyz;\n    int param_6 = int(_13522.w + 0.5);\n    int _13563 = fa_pv_find(param_3, param_4, param_5, param_6, fa_shadow_smp, fa_light_tex);\n    if (_13563 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _13577 = _13542 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13581 = _13549 + _13563;\n    int param_7 = _13581;\n    float4 _13583 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n    bool _13587 = _13583.x < 0.0;\n    int _13590;\n    if (_13587)\n    {\n        _13590 = min(int(_13583.y + 0.5), 8);\n    }\n    else\n    {\n        _13590 = 1;\n    }\n    float _13604 = 0.3257350027561187744140625 * n.y;\n    float _13608 = 0.3257350027561187744140625 * n.z;\n    float _13612 = 0.3257350027561187744140625 * n.x;\n    float _13619 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13626 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13635 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13642 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13655 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13665 = 8 + int(_13530.w);\n    int _13677;\n    float _13833;\n    float _13846;\n    float _13860;\n    for (int i = 0; i < _13590; i++)\n    {\n        if (_13587)\n        {\n            int param_8 = (_13581 + 1) + (i / 4);\n            _13677 = int(fa_light_texel(param_8, fa_shadow_smp, fa_light_tex)[i & 3]);\n        }\n        else\n        {\n            _13677 = _13563;\n        }\n        float4 brick = _13583;\n        if (_13587)\n        {\n            int param_9 = _13549 + _13677;\n            brick = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        }\n        int _13710 = int(brick.x + 0.5);\n        int _13713 = _13710 & 15;\n        float _13717 = float(1 << _13713);\n        bool _13720 = !_13587;\n        bool _13726;\n        if (_13720)\n        {\n            _13726 = (_13710 & 16) != 0;\n        }\n        else\n        {\n            _13726 = _13720;\n        }\n        bool _13730 = (_13710 & 32) != 0;\n        float3 spot = _13542;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13587)\n        {\n            float3 _13739 = spot;\n            float3 _13748 = fast::clamp(_13739, brick.yzw, brick.yzw + float3(3.0 * _13717));\n            float _13755 = 1.0 - (length(_13739 - _13748) / _13717);\n            within = _13755;\n            spot = _13748;\n            if (!(_13755 > 0.0))\n            {\n                continue;\n            }\n            float _13765 = 1.0 - within;\n            pull = within / fast::max(_13765 * _13765, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13534 * _13717;\n            info.x = float(_13713);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _13792 = (spot - brick.yzw) / float3(_13717);\n        float3 _13795 = floor(_13792);\n        float3 _13796 = fast::clamp(_13795, float3(0.0), float3(2.0));\n        float3 _13801 = fast::clamp(_13792 - _13796, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _13665; k++)\n        {\n            float _13819 = float(k & 1);\n            float _13823 = float((k >> 1) & 1);\n            float _13827 = float((k >> 2) & 1);\n            if (_13819 > 0.5)\n            {\n                _13833 = _13801.x;\n            }\n            else\n            {\n                _13833 = 1.0 - _13801.x;\n            }\n            if (_13823 > 0.5)\n            {\n                _13846 = _13801.y;\n            }\n            else\n            {\n                _13846 = 1.0 - _13801.y;\n            }\n            if (_13827 > 0.5)\n            {\n                _13860 = _13801.z;\n            }\n            else\n            {\n                _13860 = 1.0 - _13801.z;\n            }\n            float w = (_13833 * _13846) * _13860;\n            float3 _13874 = _13796 + float3(_13819, _13823, _13827);\n            int _13887 = int(((_13874.x + (4.0 * _13874.y)) + (16.0 * _13874.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13549 + _13677) + 1) + (_13887 / 4);\n                blocks = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n            }\n            int _13907 = int(blocks[_13887 & 3]);\n            if (_13907 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13907 < 0))\n            {\n                continue;\n            }\n            float2 _13934 = float2(float(_13907 % 102) * 10.0, 1024.0 + (float(_13907 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_13730)\n            {\n                float2 param_11 = _13934 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _13957 = ((_13577 - (brick.yzw + (_13874 * _13717))) * _13534) - moved;\n            float _13960 = length(_13957);\n            if (_13960 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _13969 = _13957 / float3(_13960);\n                float _13976 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13969, n)) * 0.5);\n                w *= (_13976 * _13976);\n                if (!_13726)\n                {\n                    float3 param_12 = _13969;\n                    float2 param_13 = (_13934 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _13997 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _14004 = fast::min(_13960 / _13530.y, 1.0);\n                    float _14007 = _13997.x;\n                    if (_14004 > _14007)\n                    {\n                        float _14020 = fast::max(_13997.y - (_14007 * _14007), 0.0);\n                        float _14025 = _14004 - _14007;\n                        float _14034 = _14020 / fast::max(_14020 + (_14025 * _14025), 9.9999999600419720025001879548654e-13);\n                        w *= ((_14034 * _14034) * _14034);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _13934 + float2(0.5, 10.5);\n            float4 _14054 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _13934 + float2(1.5, 10.5);\n            float4 _14059 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _13934 + float2(2.5, 10.5);\n            float4 _14064 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _13934 + float2(3.5, 10.5);\n            float4 _14069 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _13934 + float2(4.5, 10.5);\n            float4 _14074 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _13934 + float2(5.5, 10.5);\n            float4 _14079 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _13934 + float2(6.5, 10.5);\n            here += ((((((((((_14054.xyz * 0.2820948064327239990234375) + (float3(_14054.w, _14059.xy) * _13604)) + (float3(_14059.zw, _14064.x) * _13608)) + (_14064.yzw * _13612)) + (_14069.xyz * _13619)) + (float3(_14069.w, _14074.xy) * _13626)) + (float3(_14074.zw, _14079.x) * _13635)) + (_14079.yzw * _13642)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _13655)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _14170 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_14170 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_14170 / total));\n        weights += _14170;\n        if (_13720 || (_14170 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13795, float3(1.0)), 2.0);\n        }\n        if (_13587 && (_14170 > strongest))\n        {\n            strongest = _14170;\n            spacing = _13534 * _13717;\n            info.x = float(_13713);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _13530.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _14244 = !moving;\n    bool _14251;\n    if (_14244)\n    {\n        _14251 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14251 = _14244;\n    }\n    if (_14251)\n    {\n        return;\n    }\n    float4 _14256 = slot;\n    float _14258 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14256;\n    spacing = _14258;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _14267 = left * layer.w;\n    bool _14270 = !(left > 0.001000000047497451305389404296875);\n    bool _14277;\n    if (!_14270)\n    {\n        _14277 = !(_14267 > 0.0);\n    }\n    else\n    {\n        _14277 = _14270;\n    }\n    if (_14277)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14267);\n    left -= _14267;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _14295 = int(_1277.fa_pv.x + 0.5);\n    int _14300 = int(_1277.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _14300) && (i < 8); i++)\n    {\n        int param = _14295;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _14342 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_shadow_smp, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _14342;\n        if (!(_14342.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14300 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _7410 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7418 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7421 = int(_7410);\n    int _7424 = int(_7418);\n    float _7434 = _7418 - float(_7424);\n    int _7488 = (_7421 * 9) + _7424;\n    int _7508 = ((_7421 + 1) * 9) + _7424;\n    return mix(mix(_7484[_7488], _7484[_7488 + 1], _7434), mix(_7484[_7508], _7484[_7508 + 1], _7434), _7410 - float(_7421));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _17049 = false;\n    float _17050 = 1.0;\n    float _17051 = 1.0;\n    float _17052 = 1.0;\n    float _17053 = 0.0;\n    float _17054 = 0.0;\n    float _17055 = 0.0;\n    float _17056 = 0.0;\n    float _17058 = 1.0;\n    bool _17059 = false;\n    float3 _17060 = float3(0.0);\n    float _17061 = 1.0;\n    float _17062 = 1.0;\n    float _17063 = 1.0;\n    float _17064 = 0.0;\n    float _17065 = 0.0;\n    float3 _17066 = float3(1.0, 0.0, 0.0);\n    float3 _17067 = float3(0.0, 0.0, 1.0);\n    float _17068 = 1.0;\n    float _17069 = 1.0;\n    bool _17070 = false;\n    float _17071 = 0.0;\n    float3 _17072 = float3(1.0, 0.0, 0.0);\n    float _17073 = 0.0;\n    float _17074 = 0.0;\n    float3 _17075 = float3(1.0);\n    float _17076 = 0.0;\n    float _7567 = fast::clamp(s.specular, 0.0, 1.0);\n    float _7571 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _7576 = (_7567 != 1.0) || (_7571 != 1.5);\n    bool _7584;\n    if (!_7576)\n    {\n        _7584 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _7584 = _7576;\n    }\n    if (_7584)\n    {\n        float _7592 = (_7571 - 1.0) / (_7571 + 1.0);\n        f0 = mix(fast::min(float3(_7592 * _7592) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _7567, s.albedo, float3(metallic));\n        _17050 = mix(_7567, 1.0, metallic);\n        _17049 = true;\n    }\n    float _7619 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_7619 > 0.0)\n    {\n        float _7627 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _17053 = _7619;\n        _17054 = _7627;\n        float _7634 = _7627 * _7627;\n        _17055 = _7634;\n        _17056 = _7634 * _7634;\n        float _7646 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _17058 = _7646;\n        _17051 = 1.0 - (_7619 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _7646, 0.0, 1.0), 5.0))));\n        _17049 = true;\n    }\n    float3 _7665 = fast::max(s.sheen_color, float3(0.0));\n    float _7674 = fast::max(_7665.x, fast::max(_7665.y, _7665.z));\n    if (_7674 > 0.0)\n    {\n        float _7682 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _17059 = true;\n        _17060 = _7665;\n        _17061 = _7682;\n        _17062 = _7682 * _7682;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7682;\n        float _7699 = fa_sheen_albedo(param, param_1);\n        _17064 = _7699;\n        _17063 = 1.0 - fast::min(_7674 * _7699, 1.0);\n        _17049 = true;\n    }\n    _17052 = _17051 * _17063;\n    float _7718 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_7718 != 0.0)\n    {\n        float3 _7733 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7733;\n        if (dot(_7733, _7733) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7749 = t;\n        float3 _7750 = fast::normalize(_7749);\n        t = _7750;\n        float3 _7775 = fast::normalize((_7750 * cos(s.anisotropy_rotation)) + ((cross(n, _7750) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _17066 = _7775;\n        _17067 = cross(n, _7775);\n        float _7785 = roughness * roughness;\n        float _7791 = mix(_7785, 1.0, _7718 * _7718);\n        bool _7793 = _7718 > 0.0;\n        _17068 = _7793 ? _7791 : _7785;\n        _17069 = _7793 ? _7785 : _7791;\n        _17065 = _7718;\n        _17049 = true;\n    }\n    float _7810 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_7810 > 0.0)\n    {\n        float3 _7825 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7825;\n        if (dot(_7825, _7825) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _7840 = t_1;\n        float3 _7841 = fast::normalize(_7840);\n        t_1 = _7841;\n        float3 _7850 = cross(n, _7841) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _17072 = fast::normalize((t_1 * s.hair_flow.x) + (_7850 * s.hair_flow.y));\n        }\n        else\n        {\n            _17072 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_7850 * sin(s.anisotropy_rotation)));\n        }\n        _17070 = true;\n        _17071 = _7810;\n        _17073 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _17074 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _17075 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _17076 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _7810;\n        _17049 = true;\n    }\n    return FaLayers{ short(_17049), _17050, _17051, _17052, _17053, _17054, _17055, _17056, i.world_normal, _17058, short(_17059), _17060, _17061, _17062, _17063, _17064, _17065, _17066, _17067, _17068, _17069, short(_17070), _17071, _17072, _17073, _17074, _17075, _17076 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_1277.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _6570 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _6570;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _1277)\n{\n    return 1.0 + (3.0 * fast::clamp(_1277.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _7222 = (1.0 - _1277.fa_rpa_tile.w) - _1277.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _7227 = _1277.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_7222 > 0.0005000000237487256526947021484375)\n    {\n        if (_7227)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1277.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _1277, fa_env_smp, fa_probe_atlas) * _7222;\n            }\n        }\n        else\n        {\n            amb = _1277.fa_ambient.xyz * _7222;\n        }\n    }\n    bool _7277 = _1277.fa_rpa_tile.w > 0.0;\n    if (_7277)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1277.fa_rpa_tile.xy;\n            float param_4 = _1277.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _1277, fa_env_smp, fa_probe_atlas) * _1277.fa_rpa_tile.w);\n        }\n    }\n    bool _7308 = _1277.fa_rpb_tile.w > 0.0;\n    if (_7308)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1277.fa_rpb_tile.xy;\n            float param_7 = _1277.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _1277, fa_env_smp, fa_probe_atlas) * _1277.fa_rpb_tile.w);\n        }\n    }\n    if ((_7227 || _7277) || _7308)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _12774 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = rec + 1;\n    float4 _12779 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = rec + 2;\n    float4 _12784 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = rec + 3;\n    float4 _12789 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    bool _12792 = _12789.z < 0.5;\n    bool _12800;\n    if (!_12792)\n    {\n        _12800 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _12800 = _12792;\n    }\n    if (_12800)\n    {\n        return float3(0.0);\n    }\n    float _12807 = fast::max(_12774.w, 9.9999997473787516355514526367188e-05);\n    float3 _12810 = _12779.xyz;\n    float3 _12814 = _12774.xyz;\n    float3 _12818 = (fa_world_pos - _12814) / float3(_12807);\n    float3 _12827 = fast::min(_12818 + float3(0.5), (_12810 - float3(0.5)) - _12818);\n    float _12836 = fast::min(_12827.x, fast::min(_12827.y, _12827.z));\n    if (!(_12836 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _12851 = _12810 - float3(1.0);\n    float3 _12852 = fast::clamp(_12818, float3(0.0), _12851);\n    float3 _12860 = fast::min(floor(_12852), fast::max(_12810 - float3(2.0), float3(0.0)));\n    float3 _12864 = _12852 - _12860;\n    float3 _12875 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12807));\n    int _12880 = int(_12784.y + 0.5);\n    float _12885 = 0.3257350027561187744140625 * n.y;\n    float _12889 = 0.3257350027561187744140625 * n.z;\n    float _12893 = 0.3257350027561187744140625 * n.x;\n    float _12900 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12907 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12916 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12923 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12936 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _12943 = 8 + int(_12789.w);\n    float _12970;\n    float _12983;\n    float _12997;\n    for (int k = 0; k < _12943; k++)\n    {\n        float _12956 = float(k & 1);\n        float _12960 = float((k >> 1) & 1);\n        float _12964 = float((k >> 2) & 1);\n        if (_12956 > 0.5)\n        {\n            _12970 = _12864.x;\n        }\n        else\n        {\n            _12970 = 1.0 - _12864.x;\n        }\n        if (_12960 > 0.5)\n        {\n            _12983 = _12864.y;\n        }\n        else\n        {\n            _12983 = 1.0 - _12864.y;\n        }\n        if (_12964 > 0.5)\n        {\n            _12997 = _12864.z;\n        }\n        else\n        {\n            _12997 = 1.0 - _12864.z;\n        }\n        float _13007 = (_12970 * _12983) * _12997;\n        if (!(_13007 > 0.0))\n        {\n            continue;\n        }\n        float3 _13020 = fast::min(_12860 + float3(_12956, _12960, _12964), _12851);\n        int _13040 = int(((_12784.x + _13020.x) + (_12779.x * (_13020.y + (_12779.y * _13020.z)))) + 0.5);\n        float2 _13054 = float2(float(_13040 % _12880) * 10.0, 1024.0 + (float(_13040 / _12880) * 11.0));\n        float2 param_4 = _13054 + float2(9.5, 10.5);\n        float4 _13062 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _13065 = _13062.y < 0.5;\n        bool _13074;\n        if (!_13065)\n        {\n            _13074 = _13062.x > _12789.y;\n        }\n        else\n        {\n            _13074 = _13065;\n        }\n        if (_13074)\n        {\n            continue;\n        }\n        float3 _13086 = _12875 - (_12814 + (_13020 * _12807));\n        float _13089 = length(_13086);\n        float3 _13095 = _13086 / float3(fast::max(_13089, 9.9999997473787516355514526367188e-05));\n        float _13105 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_13095, n) + 1.0) * 0.5);\n        float w = _13007 * (_13105 * _13105);\n        float3 param_5 = _13095;\n        float2 param_6 = (_13054 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _13124 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _13131 = _13089 / fast::max(_12784.z, 9.9999997473787516355514526367188e-05);\n        float _13134 = _13124.x;\n        if (_13131 > _13134)\n        {\n            float _13147 = fast::max(_13124.y - (_13134 * _13134), 0.0);\n            float _13152 = _13131 - _13134;\n            float _13161 = _13147 / fast::max(_13147 + (_13152 * _13152), 9.9999999600419720025001879548654e-13);\n            w *= ((_13161 * _13161) * _13161);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _13054 + float2(0.5, 10.5);\n        float2 param_8 = _13054 + float2(1.5, 10.5);\n        float2 param_9 = _13054 + float2(2.5, 10.5);\n        float2 param_10 = _13054 + float2(3.5, 10.5);\n        float2 param_11 = _13054 + float2(4.5, 10.5);\n        float2 param_12 = _13054 + float2(5.5, 10.5);\n        float2 param_13 = _13054 + float2(6.5, 10.5);\n        float2 param_14 = _13054 + float2(7.5, 10.5);\n        float2 param_15 = _13054 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _12885)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _12889)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _12893)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _12900)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _12907)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _12916)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _12923)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _12936)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_12836 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _13285;\n    if (_1277.fa_gi.z > 0.5)\n    {\n        _13285 = _12789.x;\n    }\n    else\n    {\n        _13285 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_12784.w * _13285);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _13305 = _1277.fa_stereo_px.x > 0.0;\n    bool _13313;\n    if (_13305)\n    {\n        _13313 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _13313 = _13305;\n    }\n    float4 _13314;\n    if (_13313)\n    {\n        _13314 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _13314 = _1277.fa_camera_pos;\n    }\n    float3 _13326 = fast::normalize(_13314.xyz - fa_world_pos);\n    int _13331 = int(_1277.fa_gi.x + 0.5);\n    int _13336 = int(_1277.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _13336) && (k < 8); k++)\n    {\n        int param = _13331 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _13326;\n        float3 _13361 = fa_gi_grid(param, param_1, param_2, param_3, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _13366 = param_3 * left;\n        acc += (_13361 * _13366);\n        left -= _13366;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _14679 = 1.0 - fa_pv_cover;\n    float left = _14679;\n    if ((_1277.fa_gi.y > 0.5) && (_14679 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14694 = fa_gi_light(param, param_1, param_2, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _14694;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _1277, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_1277.fa_gi_px.x > 0.5)\n    {\n        float4 _14735 = float4(fa_world_pos, 1.0);\n        float2 _14754 = float2(dot(_1277.fa_ct_vpx, _14735), dot(_1277.fa_ct_vpy, _14735)) / float2(fast::max(dot(_1277.fa_ct_vpw, _14735), 9.9999997473787516355514526367188e-05));\n        float _14763;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _14763 = (_14754.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14763 = 0.5 - (_14754.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_14754.x * 0.5) + 0.5, _14763) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_1277.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1277.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _1277, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_1277.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = (int(_1277.fa_cl_info.x) + int(_1277.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, fa_shadow_smp, _1277, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _1277)\n{\n    return li * ((_1277.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float3& fa_lm)\n{\n    float _9396;\n    if (fa_lm.z > 0.5)\n    {\n        _9396 = 0.0;\n    }\n    else\n    {\n        _9396 = (1.0 - fast::clamp(_1277.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9412 = _1277.fa_gi_px.y > 0.5;\n    if ((_9396 >= 1.0) && (!_9412))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 3;\n    float4 _9427 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    bool _9442;\n    if (_9412)\n    {\n        _9442 = (int(_9427.y + 0.5) & (int(_1277.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9442 = _9412;\n    }\n    if (_9442)\n    {\n        return 0.0;\n    }\n    bool _9447 = _9396 < 1.0;\n    bool _9453;\n    if (_9447)\n    {\n        _9453 = _9427.w > 0.5;\n    }\n    else\n    {\n        _9453 = _9447;\n    }\n    return _9453 ? _9396 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_looped(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 3;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w > 0.100000001490116119384765625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277);\n    float3 _9715 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n    int param_2 = li;\n    float3 _9721;\n    if (fa_light_type(param_2, fa_shadow_smp, _1277, fa_light_tex) < 0.5)\n    {\n        _9721 = fast::normalize(_9715);\n    }\n    else\n    {\n        _9721 = fast::normalize(_9715 - world_pos);\n    }\n    float3 _9736;\n    if (dot(gn, _9721) < 0.0)\n    {\n        _9736 = -gn;\n    }\n    else\n    {\n        _9736 = gn;\n    }\n    return _9736;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cloud_shadow(thread const float4& e, thread const float2& centre, thread const float3& p, thread const float3& l, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 _1390 = ((p.xz - ((l.xz / float2(fast::max(l.y, 0.07999999821186065673828125))) * p.y)) * float2(e.w, -e.w)) + float2(0.5);\n    float2 _1403 = abs(_1390 - ((centre * float2(e.w, -e.w)) + float2(0.5)));\n    float _1409 = floor(e.z * 0.000244140625);\n    float2 param = float2(e.z - (_1409 * 4096.0), _1409);\n    float2 param_1 = fract(_1390);\n    return mix(mix(fa_cookie_sample(param, param_1, fa_light_atlas, fa_env_smp), float3(e.x), float3(fast::clamp((fast::max(_1403.x, _1403.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), float3(1.0), float3(fast::clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1544 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1557 = (c - (ru * hx)) - p;\n        float3 _1563 = ru * (2.0 * hx);\n        float _1569 = fast::max(dot(_1563, _1563), 9.9999999392252902907785028219223e-09);\n        float _1573 = dot(_1557, _1563);\n        float t = fast::clamp((-_1573) / _1569, 0.0, 1.0);\n        if (_1544)\n        {\n            float _1588 = dot(r, _1563);\n            float _1594 = _1569 - (_1588 * _1588);\n            if (abs(_1594) > (9.9999997473787516355514526367188e-06 * _1569))\n            {\n                t = fast::clamp(((dot(r, _1557) * _1588) - _1573) / _1594, 0.0, 1.0);\n            }\n        }\n        return (p + _1557) + (_1563 * t);\n    }\n    float3 q = p;\n    float _1626 = dot(r, axis);\n    bool _1633;\n    if (_1544)\n    {\n        _1633 = abs(_1626) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1633 = _1544;\n    }\n    if (_1633)\n    {\n        float _1643 = dot(c - p, axis) / _1626;\n        if (_1643 > 0.0)\n        {\n            q = p + (r * _1643);\n        }\n    }\n    float3 _1656 = q - c;\n    float2 xy = float2(dot(_1656, ru), dot(_1656, uu));\n    if (shape > 0.5)\n    {\n        float _1671 = length(xy);\n        if (_1671 > hx)\n        {\n            xy *= (hx / _1671);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _1150 = abs(d);\n    float _1152 = _1150.x;\n    float _1154 = _1150.y;\n    bool _1155 = _1152 >= _1154;\n    bool _1163;\n    if (_1155)\n    {\n        _1163 = _1152 >= _1150.z;\n    }\n    else\n    {\n        _1163 = _1155;\n    }\n    int _1164;\n    if (_1163)\n    {\n        _1164 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _1177;\n        if (_1154 >= _1150.z)\n        {\n            _1177 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _1177 = (d.z > 0.0) ? 4 : 5;\n        }\n        _1164 = _1177;\n    }\n    return _1164;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1464 = dot(d, right);\n    float _1468 = dot(d, up);\n    float _1479;\n    if (((_1464 * _1464) + (_1468 * _1468)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1479 = precise::atan2(_1468, _1464) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1479 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1479 - floor(_1479)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1709 = fa_light_base(param, _1277);\n    bool _1713 = _1277.fa_ambient.w > 4.5;\n    int param_1 = _1709;\n    float4 _1717 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _1709 + 1;\n    float4 _1722 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _1725 = _1722.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1735 = _1713 && (_1725 > 2.5);\n    fa_light_is_area = _1735;\n    bool _1737 = _1725 < 0.5;\n    float3 l;\n    if (_1737)\n    {\n        l = fast::normalize(_1717.xyz);\n        if (_1713)\n        {\n            int param_3 = _1709 + 6;\n            float4 _1751 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n            float _1753 = _1751.z;\n            if (_1753 > 0.5)\n            {\n                int param_4 = _1709 + 4;\n                float4 _1761 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n                int param_5 = _1709 + 5;\n                float4 _1766 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n                bool _1787 = _1753 < 1.5;\n                bool _1794;\n                if (!_1787)\n                {\n                    _1794 = _1753 > 2.5;\n                }\n                else\n                {\n                    _1794 = _1787;\n                }\n                if (_1794)\n                {\n                    float2 param_6 = _1751.xy;\n                    float2 param_7 = fract(float2(dot(world_pos, _1761.xyz) * _1761.w, (-dot(world_pos, _1766.xyz)) * _1766.w) + float2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n                }\n                if (_1753 > 1.5)\n                {\n                    int param_8 = _1709 + 7;\n                    int param_9 = _1709 + 2;\n                    float4 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n                    float2 param_11 = float2(_1751.w, fa_light_texel(param_9, fa_shadow_smp, fa_light_tex).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13, fa_light_atlas, fa_env_smp);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1834 = _1717.xyz;\n        float3 _1836 = _1834 - world_pos;\n        float3 to_light = _1836;\n        float _1839 = length(_1836);\n        float reach = _1839;\n        bool front = true;\n        if (_1735)\n        {\n            int param_14 = _1709 + 7;\n            reach = fast::max(_1839 - fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).w, 0.0);\n            int param_15 = _1709 + 4;\n            float4 _1862 = fa_light_texel(param_15, fa_shadow_smp, fa_light_tex);\n            int param_16 = _1709 + 5;\n            float4 _1867 = fa_light_texel(param_16, fa_shadow_smp, fa_light_tex);\n            int param_17 = _1709 + 6;\n            float4 _1872 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n            float _1873 = _1872.w;\n            int param_18 = _1709 + 2;\n            float3 _1880 = fast::normalize(fa_light_texel(param_18, fa_shadow_smp, fa_light_tex).xyz);\n            bool _1882 = _1873 > 1.5;\n            bool _1890;\n            if (!_1882)\n            {\n                _1890 = dot(_1880, to_light) < 0.0;\n            }\n            else\n            {\n                _1890 = _1882;\n            }\n            front = _1890;\n            float3 r = float3(0.0);\n            bool _1896 = _1277.fa_stereo_px.x > 0.0;\n            bool _1907;\n            if (_1896)\n            {\n                _1907 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n            }\n            else\n            {\n                _1907 = _1896;\n            }\n            float4 _1908;\n            if (_1907)\n            {\n                _1908 = _1277.fa_camera_pos_r;\n            }\n            else\n            {\n                _1908 = _1277.fa_camera_pos;\n            }\n            float3 _1921 = _1908.xyz - world_pos;\n            bool _1925 = dot(n, n) > 0.5;\n            bool _1933;\n            if (_1925)\n            {\n                _1933 = dot(_1921, _1921) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1933 = _1925;\n            }\n            if (_1933)\n            {\n                r = reflect(-fast::normalize(_1921), fast::normalize(n));\n            }\n            float3 param_19 = _1834;\n            float3 param_20 = _1880;\n            float3 param_21 = _1862.xyz;\n            float3 param_22 = _1867.xyz;\n            float param_23 = _1862.w;\n            float param_24 = _1867.w;\n            float param_25 = _1873;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1969 = length(to_light);\n        dist = _1969;\n        l = to_light / float3(fast::max(_1969, 9.9999997473787516355514526367188e-05));\n        float _1983 = reach / fast::max(_1717.w, 0.001000000047497451305389404296875);\n        float _1989 = fast::clamp(1.0 - (_1983 * _1983), 0.0, 1.0);\n        float _1991;\n        if (front)\n        {\n            _1991 = _1989 * _1989;\n        }\n        else\n        {\n            _1991 = 0.0;\n        }\n        atten = _1991;\n        bool _2002 = _1725 < 2.5;\n        if ((_1725 > 1.5) && _2002)\n        {\n            int param_28 = _1709 + 2;\n            float4 _2010 = fa_light_texel(param_28, fa_shadow_smp, fa_light_tex);\n            float _2020 = _2010.w;\n            int param_29 = _1709 + 3;\n            float4 _2025 = fa_light_texel(param_29, fa_shadow_smp, fa_light_tex);\n            float _2026 = _2025.x;\n            float cos_inner = _2026;\n            if (_2026 > 1.5)\n            {\n                cos_inner = mix(_2020, 1.0, 0.25);\n            }\n            atten *= smoothstep(_2020, cos_inner, dot(-l, fast::normalize(_2010.xyz)));\n        }\n        if (_1713 && (_1725 < 1.5))\n        {\n            int param_30 = _1709 + 6;\n            float4 _2050 = fa_light_texel(param_30, fa_shadow_smp, fa_light_tex);\n            if (_2050.z > 0.5)\n            {\n                float3 _2058 = -to_light;\n                int param_31 = _1709 + 4;\n                int param_32 = _1709 + 5;\n                float3 _2072 = fa_light_texel(param_31, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2076 = fa_light_texel(param_32, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _2085 = float3(dot(_2058, _2072), dot(_2058, _2076), dot(_2058, cross(_2072, _2076)));\n                float3 param_33 = _2085;\n                int _2089 = fa_cube_face(param_33);\n                int param_34 = _2089;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _2116 = float2(dot(_2085, cross(param_35, param_36)), dot(_2085, param_36)) / float2(fast::max(dot(_2085, param_35), 9.9999997473787516355514526367188e-05));\n                int _2120 = _2089 / 3;\n                float2 param_37 = _2050.xy + (float2(float(_2089 - (_2120 * 3)), float(_2120)) * 256.0);\n                float2 param_38 = float2(0.5 + (0.5 * _2116.x), 0.5 - (0.5 * _2116.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38, fa_light_atlas, fa_env_smp);\n            }\n            int param_39 = _1709 + 7;\n            float4 _2150 = fa_light_texel(param_39, fa_shadow_smp, fa_light_tex);\n            if (_2150.z > 0.5)\n            {\n                int param_40 = _1709 + 2;\n                int param_41 = _1709 + 4;\n                int param_42 = _1709 + 5;\n                float2 param_43 = _2150.xy;\n                float3 param_44 = -l;\n                float3 param_45 = fast::normalize(fa_light_texel(param_40, fa_shadow_smp, fa_light_tex).xyz);\n                float3 param_46 = fa_light_texel(param_41, fa_shadow_smp, fa_light_tex).xyz;\n                float3 param_47 = fa_light_texel(param_42, fa_shadow_smp, fa_light_tex).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1713 && _2002)\n            {\n                int param_48 = _1709 + 6;\n                float4 _2197 = fa_light_texel(param_48, fa_shadow_smp, fa_light_tex);\n                int param_49 = _1709 + 7;\n                float4 _2202 = fa_light_texel(param_49, fa_shadow_smp, fa_light_tex);\n                bool _2205 = _2197.z > 0.5;\n                bool _2212;\n                if (!_2205)\n                {\n                    _2212 = _2202.z > 0.5;\n                }\n                else\n                {\n                    _2212 = _2205;\n                }\n                if (_2212)\n                {\n                    int param_50 = _1709 + 2;\n                    float4 _2219 = fa_light_texel(param_50, fa_shadow_smp, fa_light_tex);\n                    float3 _2223 = fast::normalize(_2219.xyz);\n                    int param_51 = _1709 + 4;\n                    float4 _2228 = fa_light_texel(param_51, fa_shadow_smp, fa_light_tex);\n                    int param_52 = _1709 + 5;\n                    float4 _2233 = fa_light_texel(param_52, fa_shadow_smp, fa_light_tex);\n                    if (_2205)\n                    {\n                        float3 _2241 = -to_light;\n                        float _2248 = _2219.w;\n                        float _2264 = 0.5 / fast::max(dot(_2241, _2223) * (sqrt(fast::max(1.0 - (_2248 * _2248), 0.0)) / fast::max(_2248, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_53 = _2197.xy;\n                        float2 param_54 = float2(0.5 + (dot(_2241, _2228.xyz) * _2264), 0.5 - (dot(_2241, _2233.xyz) * _2264));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_2202.z > 0.5)\n                    {\n                        float2 param_55 = _2202.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2223;\n                        float3 param_58 = _2228.xyz;\n                        float3 param_59 = _2233.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _17037 = _1722.xyz * atten;\n    if (_1713)\n    {\n        _17037 *= fa_light_tint;\n    }\n    int _2333;\n    if (_1737)\n    {\n        _2333 = 0;\n    }\n    else\n    {\n        _2333 = ((_1725 > 1.5) && (_1725 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _17037, atten, 1.0, dist, _2333 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _3088)\n{\n    float _3076;\n    if (i == 0)\n    {\n        _3076 = _3088.fa_shadow_split.x;\n    }\n    else\n    {\n        float _3094;\n        if (i == 1)\n        {\n            _3094 = _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            float _3102;\n            if (i == 2)\n            {\n                _3102 = _3088.fa_shadow_split.z;\n            }\n            else\n            {\n                _3102 = _3088.fa_shadow_split.w;\n            }\n            _3094 = _3102;\n        }\n        _3076 = _3094;\n    }\n    return _3076;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    int param = (int(_3088.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3544 = fa_vsm_texel(param, fa_shadow_smp, fa_light_tex, _3088);\n    int _3547 = entry & 3;\n    float _3550;\n    if (_3547 == 0)\n    {\n        _3550 = _3544.x;\n    }\n    else\n    {\n        float _3558;\n        if (_3547 == 1)\n        {\n            _3558 = _3544.y;\n        }\n        else\n        {\n            float _3566;\n            if (_3547 == 2)\n            {\n                _3566 = _3544.z;\n            }\n            else\n            {\n                _3566 = _3544.w;\n            }\n            _3558 = _3566;\n        }\n        _3550 = _3558;\n    }\n    return _3550;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _3088)\n{\n    float _3593 = 0.125 * exp2(float(level0));\n    float _3599 = exp2(float(got - level0));\n    float _3622 = _3593 * _3599;\n    return float4(_3088.fa_vsm_win[got].xy + (floor((page + floor(((_3088.fa_vsm_win[level0].xy - _3088.fa_vsm_win[got].xy) / float2(_3593)) + float2(0.5))) / float2(_3599)) * _3622), _3622, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    float _3641 = 0.125 * exp2(float(level0));\n    float2 _3650 = floor((at - _3088.fa_vsm_win[level0].xy) / float2(_3641));\n    float _3652 = _3650.x;\n    bool _3653 = _3652 < 0.0;\n    bool _3660;\n    if (!_3653)\n    {\n        _3660 = _3650.y < 0.0;\n    }\n    else\n    {\n        _3660 = _3653;\n    }\n    bool _3667;\n    if (!_3660)\n    {\n        _3667 = _3652 >= 64.0;\n    }\n    else\n    {\n        _3667 = _3660;\n    }\n    bool _3674;\n    if (!_3667)\n    {\n        _3674 = _3650.y >= 64.0;\n    }\n    else\n    {\n        _3674 = _3667;\n    }\n    if (_3674)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3690 = (int2(_3088.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3650)) & int2(63);\n    int param = level0;\n    int param_1 = (_3690.y * 64) + _3690.x;\n    float _3702 = fa_vsm_entry(param, param_1, fa_shadow_smp, fa_light_tex, _3088);\n    if (_3702 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3714 = (int(_3702 + 0.5) >> 14) & 15;\n    if (_3714 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3714;\n        float2 param_4 = _3650;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _3088).xyz, _3702);\n    }\n    return float4(_3088.fa_vsm_win[level0].xy + (_3650 * _3641), _3641, _3702);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _3088)\n{\n    int _3751 = int(found.w + 0.5);\n    int _3759 = (_3751 & 16383) - 1;\n    int _3765 = int(_3088.fa_vsm_az.w + 0.5);\n    float _3769 = found.z * 0.0078125;\n    float _3774;\n    if (_3088.fa_shadow_bias.y > 0.0)\n    {\n        _3774 = _3088.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3774 = found.z * 0.01171875;\n    }\n    float _3787 = _3774 * b.z;\n    int _3813 = _3759 / _3765;\n    float2 _3824 = float2(float(_3759 - (_3813 * _3765)), float(_3813)) * 136.0;\n    uv = ((_3824 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3787)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _3088.fa_vsm_atlas.xy;\n    rect = float4((_3824 + float2(0.5)) / _3088.fa_vsm_atlas.xy, (_3824 + float2(135.5)) / _3088.fa_vsm_atlas.xy);\n    float _3858 = fast::max(_3088.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3863;\n    if (_3088.fa_shadow_bias.x > 0.0)\n    {\n        _3863 = _3088.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3863 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3787)) - _3088.fa_vsm_ax.w) * _3088.fa_vsm_ay.w, 0.0, 1.0) - ((_3863 * (1.0 + (0.5 * b.w))) / _3858), _3769, _3858, ((_3769 * fast::min(b.w, 3.0)) * 0.5) / _3858);\n    fa_vsm_fresh = float(_3751 >> 18);\n    return (_3751 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _3088)\n{\n    float _3391 = fast::max(_3088.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3396 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3402 = sqrt(1.0 - (_3396 * _3396));\n    float _3410 = fast::min(_3402 / fast::max(_3396, 0.20000000298023223876953125), 4.0);\n    float _3415;\n    if (_3088.fa_shadow_bias.y > 0.0)\n    {\n        _3415 = _3088.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3415 = 1.5 * _3088.fa_shadow_info[ci].x;\n    }\n    float4 _3440 = _3088.fa_shadow_mat[ci] * float4(world + (n * (_3415 * _3402)), 1.0);\n    rect = _3088.fa_shadow_rect[ci];\n    uv = _3440.xy;\n    z = float4(0.0);\n    float _3448 = _3440.x;\n    bool _3451 = _3448 < rect.x;\n    bool _3460;\n    if (!_3451)\n    {\n        _3460 = _3448 > rect.z;\n    }\n    else\n    {\n        _3460 = _3451;\n    }\n    bool _3469;\n    if (!_3460)\n    {\n        _3469 = _3440.y < rect.y;\n    }\n    else\n    {\n        _3469 = _3460;\n    }\n    bool _3478;\n    if (!_3469)\n    {\n        _3478 = _3440.y > rect.w;\n    }\n    else\n    {\n        _3478 = _3469;\n    }\n    bool _3485;\n    if (!_3478)\n    {\n        _3485 = _3440.z > 1.0;\n    }\n    else\n    {\n        _3485 = _3478;\n    }\n    if (_3485)\n    {\n        return false;\n    }\n    float _3494;\n    if (_3088.fa_shadow_bias.x > 0.0)\n    {\n        _3494 = _3088.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3494 = 1.5 * _3088.fa_shadow_info[ci].x;\n    }\n    z = float4(_3440.z - ((_3494 * (1.0 + (0.5 * _3410))) / _3391), _3088.fa_shadow_info[ci].x, _3391, ((_3088.fa_shadow_info[ci].x * fast::min(_3410, 3.0)) * 0.5) / _3391);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _3135 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _3139;\n    if (conv.x < 0.5)\n    {\n        _3139 = _3135;\n    }\n    else\n    {\n        _3139 = (conv.y * conv.z) / (conv.z - (_3135 * (conv.z - conv.y)));\n    }\n    return _3139;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    float _3037;\n    if (gl_FragCoord.x >= _1277.fa_stereo_px.x)\n    {\n        _3037 = _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _3037 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_3037, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _3185 = fa_shadow_noise(_1277, gl_FragCoord) * 6.283185482025146484375;\n    float2 _3191 = float2(cos(_3185), sin(_3185));\n    float2 dir = _3191;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _3200;\n        if (k < 0.0)\n        {\n            _3200 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _3200 = k;\n        }\n        float _3222 = fast::clamp((_3200 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3240 = sqrt((float(i) + 0.5) * 0.0625) * _3222;\n            float2 param_3 = uv + (dir * (_3088.fa_shadow_bias.zw * _3240));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3254 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_3254 < (zr - (_3240 * plane)))\n            {\n                sum += _3254;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3282 = sum / cnt;\n        float _3292;\n        if (k < 0.0)\n        {\n            _3292 = (-k) / fast::max(_3282, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3292 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _3282, 0.0) * unit) * _3292) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _3191;\n    }\n    float lit = 0.0;\n    int _3326 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3326; i_1++)\n    {\n        float _3345 = sqrt((float(i_1) + 0.5) / float(_3326)) * radius;\n        float2 param_7 = uv + (dir * (_3088.fa_shadow_bias.zw * _3345));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3345 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3326);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    if (_1277.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4846 = int(_3088.fa_shadow_cfg.x + 0.5);\n    if (_4846 < 1)\n    {\n        return 1.0;\n    }\n    bool _4855 = _3088.fa_shadow_lcfg.y > 0.5;\n    float _4865 = dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz);\n    float _4868;\n    if (_4855)\n    {\n        _4868 = _3088.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4846 - 1;\n        _4868 = fa_shadow_split_at(param, _3088);\n    }\n    if (_4865 > _4868)\n    {\n        return 1.0;\n    }\n    int _4890 = int(_3088.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4855)\n    {\n        int _4907 = int(_3088.fa_vsm_sel.w + 0.5);\n        float _4922 = log2(fast::max(((_3088.fa_vsm_sel.x * _4865) + _3088.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3088.fa_vsm_sel.z;\n        int _4927 = clamp(int(floor(_4922)), 0, _4907);\n        own = _4927;\n        if (((_3088.fa_shadow_cfg.y > 0.0) && (_4922 > 0.0)) && (_4927 < _4907))\n        {\n            t = fast::clamp((fract(_4922) - (1.0 - _3088.fa_shadow_cfg.y)) / _3088.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4952 = (_4890 == 2) && (own < _4907);\n        wide = _4952;\n        int _4954;\n        if (_4952)\n        {\n            _4954 = min((own + 2), _4907);\n        }\n        else\n        {\n            _4954 = own;\n        }\n        m = _4954;\n        end = _4907 + 1;\n        tries = _4907 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4970 = _4846 > 1;\n        bool _4977;\n        if (_4970)\n        {\n            _4977 = _4865 > _3088.fa_shadow_split.x;\n        }\n        else\n        {\n            _4977 = _4970;\n        }\n        if (_4977)\n        {\n            m = 1;\n        }\n        bool _4981 = _4846 > 2;\n        bool _4988;\n        if (_4981)\n        {\n            _4988 = _4865 > _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            _4988 = _4981;\n        }\n        if (_4988)\n        {\n            m = 2;\n        }\n        bool _4992 = _4846 > 3;\n        bool _4999;\n        if (_4992)\n        {\n            _4999 = _4865 > _3088.fa_shadow_split.z;\n        }\n        else\n        {\n            _4999 = _4992;\n        }\n        if (_4999)\n        {\n            m = 3;\n        }\n        int _5003 = min(_4846, 4);\n        end = _5003;\n        tries = _5003;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4855)\n    {\n        pa = float4(dot(world, _3088.fa_vsm_ax.xyz), dot(world, _3088.fa_vsm_ay.xyz), dot(n, _3088.fa_vsm_ax.xyz), dot(n, _3088.fa_vsm_ay.xyz));\n        float _5039 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _5045 = sqrt(1.0 - (_5039 * _5039));\n        pb = float4(dot(world, _3088.fa_vsm_az.xyz), dot(n, _3088.fa_vsm_az.xyz), _5045, fast::min(_5045 / fast::max(_5039, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _5138;\n    int _5209;\n    float _5237;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4855)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _5092 = fa_vsm_page_at(param_1, param_2, fa_shadow_smp, fa_light_tex, _3088);\n            float _5094 = _5092.w;\n            bool _5095 = _5094 >= 0.0;\n            has = _5095;\n            none = (_5094 > (-1.5)) && (!_5095);\n            if (_5095)\n            {\n                float4 param_3 = _5092;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _5115 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _3088);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5115;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _5131 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _3088);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5131;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _5138 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _5138 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4890;\n            float param_25 = _3088.fa_shadow_cfg.w;\n            float param_26 = _5138;\n            float _5180 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1277, gl_FragCoord, _3088, fa_shadow_tex);\n            v = _5180;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5209 = end;\n            }\n            else\n            {\n                _5209 = m + 1;\n            }\n            m = _5209;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4855)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_3088.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5237 = fa_shadow_split_at(param_27, _3088);\n                }\n                else\n                {\n                    _5237 = _3088.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5256 = _3088.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _3088) - _5237, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4865 - (fa_shadow_split_at(param_29, _3088) - _5256)) / _5256, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4855)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4855)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5305 = fast::max(_3088.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _3088.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4865 - (_3088.fa_shadow_split.x - _5305)) / _5305, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5326;\n        if ((found + 1) < _4846)\n        {\n            _5326 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5326 = 1.0;\n        }\n        s = mix(s, _5326, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5516 = _1277.fa_ct_b.y > 0.5;\n    bool _5522;\n    if (_5516)\n    {\n        _5522 = _1277.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5522 = _5516;\n    }\n    if (_5522)\n    {\n        float _5536 = dot(_1277.fa_ct_fwd.xyz, fa_world_pos) + _1277.fa_ct_fwd.w;\n        float4 _5544 = float4(fa_world_pos, 1.0);\n        float _5550 = dot(_1277.fa_ct_vpw, _5544);\n        if (_5550 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5569 = float2(dot(_1277.fa_ct_vpx, _5544), dot(_1277.fa_ct_vpy, _5544)) / float2(_5550);\n            float _5574 = (_5569.x * 0.5) + 0.5;\n            float _5578;\n            if (_1277.fa_ct_a.y > 0.5)\n            {\n                _5578 = (_5569.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5578 = 0.5 - (_5569.y * 0.5);\n            }\n            bool _5594 = _5574 >= 0.0;\n            bool _5600;\n            if (_5594)\n            {\n                _5600 = _5574 < 1.0;\n            }\n            else\n            {\n                _5600 = _5594;\n            }\n            bool _5606;\n            if (_5600)\n            {\n                _5606 = _5578 >= 0.0;\n            }\n            else\n            {\n                _5606 = _5600;\n            }\n            bool _5612;\n            if (_5606)\n            {\n                _5612 = _5578 < 1.0;\n            }\n            else\n            {\n                _5612 = _5606;\n            }\n            if (_5612)\n            {\n                int2 _5628 = clamp(int2(float2(_5574, _5578) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1));\n                float4 _5635 = fa_screen_tex.read(uint2(_5628), 0);\n                bool _5638 = _5635.w > 0.5;\n                bool _5654;\n                if (_5638)\n                {\n                    _5654 = abs(_5536 - _5635.x) <= (((0.00200000009499490261077880859375 * _5536) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5654 = _5638;\n                }\n                if (_5654)\n                {\n                    rt_hit = true;\n                    rt_vis = _5635.y;\n                    if (_1277.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5674 = fa_screen_tex.read(uint2((_5628 + int2(int(_1277.fa_ct_a.z), 0))), 0);\n                        float _5675 = _5674.x;\n                        if (_5675 < 16777214.0)\n                        {\n                            float param = _5675;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5688 = _1277.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5688)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5701 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n        sun = _5701;\n    }\n    if (rt_hit)\n    {\n        float _5706;\n        if (_5688)\n        {\n            _5706 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5706 = rt_vis;\n        }\n        return _5706;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5724 = clamp(p, int2(0), size - int2(1));\n    float4 _5731 = fa_screen_tex.read(uint2(_5724), 0);\n    bool _5734 = _5731.w > 0.5;\n    bool _5744;\n    if (_5734)\n    {\n        _5744 = abs(d - _5731.x) <= tol;\n    }\n    else\n    {\n        _5744 = _5734;\n    }\n    if (_5744)\n    {\n        best = fast::min(best, mod(floor(_5731.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5724;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _3088)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3921 = int(face.y + 0.5);\n    int _3932 = 32 >> _3921;\n    int _3935 = 32 >> ((want < _3921) ? _3921 : want);\n    int n = _3935;\n    float2 _3947 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3959 = int2(fast::clamp(floor(_3947 * float(_3935)), float2(0.0), float2(float(_3935 - 1))));\n    int2 page = _3959;\n    int _3977 = (((((_3932 * _3932) - (_3935 * _3935)) * 4) / 3) + (_3959.y * _3935)) + _3959.x;\n    int param = int(face.x + 0.5) + (_3977 >> 2);\n    float4 _3987 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int _3990 = _3977 & 3;\n    float _3994;\n    if (_3990 == 0)\n    {\n        _3994 = _3987.x;\n    }\n    else\n    {\n        float _4002;\n        if (_3990 == 1)\n        {\n            _4002 = _3987.y;\n        }\n        else\n        {\n            float _4010;\n            if (_3990 == 2)\n            {\n                _4010 = _3987.z;\n            }\n            else\n            {\n                _4010 = _3987.w;\n            }\n            _4002 = _4010;\n        }\n        _3994 = _4002;\n    }\n    if (_3994 < 0.5)\n    {\n        return -1;\n    }\n    int _4029 = int(_3994 + 0.5);\n    int _4033 = (_4029 >> 14) & 15;\n    int _4035 = 32 >> _4033;\n    n = _4035;\n    float _4038 = float(_4035);\n    page = int2(fast::clamp(floor(_3947 * _4038), float2(0.0), float2(float(_4035 - 1))));\n    int _4050 = (_4029 & 16383) - 1;\n    int _4055 = int(_3088.fa_vsm_az.w + 0.5);\n    float _4066 = ((2.0 * face.z) * q.z) / (_4038 * 128.0);\n    float _4071;\n    if (biases.y > 0.0)\n    {\n        _4071 = biases.y;\n    }\n    else\n    {\n        _4071 = 1.5 * _4066;\n    }\n    float3 _4085 = q + (dq * _4071);\n    float _4093 = _4085.z;\n    int _4113 = _4050 / _4055;\n    float2 _4123 = float2(float(_4050 - (_4113 * _4055)), float(_4113)) * 136.0;\n    uv = ((_4123 + float2(4.0)) + fast::clamp(((((_4085.xy / float2((2.0 * face.z) * fast::max(_4093, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _3088.fa_vsm_atlas.xy;\n    rect = float4((_4123 + float2(0.5)) / _3088.fa_vsm_atlas.xy, (_4123 + float2(135.5)) / _3088.fa_vsm_atlas.xy);\n    float _4153;\n    if (biases.x > 0.0)\n    {\n        _4153 = biases.x;\n    }\n    else\n    {\n        _4153 = 1.5 * _4066;\n    }\n    z = float4(_4093 - (_4153 * (1.0 + (0.5 * biases.z))), _4066, (_4066 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_4029 >> 18);\n    return _4033;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    bool _4187 = _1277.fa_pbr.z < 0.5;\n    bool _4194;\n    if (!_4187)\n    {\n        _4194 = _3088.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _4194 = _4187;\n    }\n    if (_4194)\n    {\n        return 1.0;\n    }\n    int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _4207 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _4208 = _4207.x;\n    if (_4208 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4217 = int(_4208 + 0.5);\n    int param_1 = _4217;\n    float4 _4221 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _4217 + 1;\n    float4 _4226 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float fade = 1.0;\n    float _4229 = _4221.y;\n    if (_4229 > 0.0)\n    {\n        float _4246 = 1.0 - smoothstep(0.75 * _4229, _4229, length(world - _3088.fa_shadow_eye.xyz));\n        fade = _4246;\n        if (_4246 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4254 = _4221.x;\n    bool _4255 = _4254 > 2.5;\n    int face = 0;\n    bool _4259 = _4254 > 3.5;\n    bool _4271;\n    if (!_4259)\n    {\n        bool _4264 = !_4255;\n        bool _4270;\n        if (_4264)\n        {\n            _4270 = _4254 > 1.5;\n        }\n        else\n        {\n            _4270 = _4264;\n        }\n        _4271 = _4270;\n    }\n    else\n    {\n        _4271 = _4259;\n    }\n    if (_4271)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4285 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _4291 = sqrt(1.0 - (_4285 * _4285));\n    int _4296 = int(_4221.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4255)\n    {\n        int param_4 = _4217 + 2;\n        float4 _4315 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        int param_5 = (_4217 + 3) + face;\n        float4 _4322 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        if (_4322.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _4333 = world - lpos;\n        float3 axis;\n        if (_4259)\n        {\n            int param_6 = face;\n            float3 param_7 = _4333;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4291;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4217 + 4;\n            float3 _4363 = fa_light_texel(param_12, fa_shadow_smp, fa_light_tex).xyz;\n            int param_13 = _4217 + 5;\n            float3 _4369 = fa_light_texel(param_13, fa_shadow_smp, fa_light_tex).xyz;\n            int param_14 = _4217 + 6;\n            float3 _4375 = fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).xyz;\n            q = float3(dot(_4333, _4363), dot(_4333, _4369), dot(_4333, _4375));\n            float3 _4395 = float3(dot(n, _4363), dot(n, _4369), dot(n, _4375));\n            axis = _4395;\n            dq = _4395 * _4291;\n        }\n        planes = _4315.xy;\n        bool _4405 = q.z < _4315.x;\n        bool _4414;\n        if (!_4405)\n        {\n            _4414 = q.z > planes.y;\n        }\n        else\n        {\n            _4414 = _4405;\n        }\n        bool _4427;\n        if (!_4414)\n        {\n            _4427 = abs(q.x) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4427 = _4414;\n        }\n        bool _4440;\n        if (!_4427)\n        {\n            _4440 = abs(q.y) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4440 = _4427;\n        }\n        if (_4440)\n        {\n            return 1.0;\n        }\n        float _4447 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_4226.xy, fast::min(sqrt(1.0 - (_4447 * _4447)) / fast::max(abs(dot(n, _4333)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_4322.xy, _4315.w, 0.0);\n        int _4520 = clamp(int(floor(log2(fast::max(fast::max((_3088.fa_vsm_sel.x * dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz)) + _3088.fa_vsm_sel.y, 0.0) / fast::max(_4315.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4226.z)), int(_4322.z + 0.5), 5);\n        own = _4520;\n        bool _4525 = (_4296 == 2) && (_4520 < 5);\n        wide = _4525;\n        tries = _4525 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4534 = (_4217 + 2) + (face * 6);\n        int param_15 = _4534;\n        int param_16 = _4534 + 1;\n        int param_17 = _4534 + 3;\n        float4 _4548 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n        int param_18 = _4534 + 4;\n        rect = fa_light_texel(param_18, fa_shadow_smp, fa_light_tex);\n        int param_19 = _4534 + 5;\n        float4 _4557 = fa_light_texel(param_19, fa_shadow_smp, fa_light_tex);\n        float _4569 = _4557.x * fast::max(dot(_4548, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4586 = fast::clamp(dot(n, _4548.xyz), -1.0, 1.0);\n        float _4605 = fast::min(sqrt(1.0 - (_4586 * _4586)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4548, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4608 = _4226.y;\n        float _4610;\n        if (_4608 > 0.0)\n        {\n            _4610 = _4608;\n        }\n        else\n        {\n            _4610 = 1.5 * _4569;\n        }\n        float4 _4630 = float4(world + (n * (_4610 * _4291)), 1.0);\n        float _4634 = dot(_4548, _4630);\n        if (_4634 < _4557.y)\n        {\n            return 1.0;\n        }\n        float2 _4651 = float2(dot(fa_light_texel(param_15, fa_shadow_smp, fa_light_tex), _4630), dot(fa_light_texel(param_16, fa_shadow_smp, fa_light_tex), _4630)) / float2(_4634);\n        uv = _4651;\n        bool _4656 = _4651.x < rect.x;\n        bool _4665;\n        if (!_4656)\n        {\n            _4665 = uv.x > rect.z;\n        }\n        else\n        {\n            _4665 = _4656;\n        }\n        bool _4674;\n        if (!_4665)\n        {\n            _4674 = uv.y < rect.y;\n        }\n        else\n        {\n            _4674 = _4665;\n        }\n        bool _4683;\n        if (!_4674)\n        {\n            _4683 = uv.y > rect.w;\n        }\n        else\n        {\n            _4683 = _4674;\n        }\n        if (_4683)\n        {\n            return 1.0;\n        }\n        float _4689 = _4226.x;\n        float _4691;\n        if (_4689 > 0.0)\n        {\n            _4691 = _4689;\n        }\n        else\n        {\n            _4691 = 1.5 * _4569;\n        }\n        z = float4(_4634 - (_4691 * (1.0 + (0.5 * _4605))), _4569, (_4569 * fast::min(_4605, 3.0)) * 0.5, 0.0);\n        planes = _4557.yz;\n    }\n    float s = -1.0;\n    int _4731;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4763;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4255)\n        {\n            if (wide)\n            {\n                _4731 = min((own + 2), 5);\n            }\n            else\n            {\n                _4731 = own;\n            }\n            int param_20 = _4731;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4752 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_shadow_smp, fa_light_tex, _3088);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4752;\n            if (_4752 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4763 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4763 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _4296;\n        float param_37 = _4221.w;\n        float param_38 = _4763;\n        float _4806 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1277, gl_FragCoord, _3088, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4806 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4806;\n        if (_4255)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4826;\n    if (s < 0.0)\n    {\n        _4826 = 1.0;\n    }\n    else\n    {\n        _4826 = mix(1.0, s, fade);\n    }\n    return _4826;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _6107 = _1277.fa_ct_b.w > 0.5;\n    bool _6113;\n    if (_6107)\n    {\n        _6113 = _1277.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _6113 = _6107;\n    }\n    bool _6119;\n    if (_6113)\n    {\n        _6119 = _3088.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _6119 = _6113;\n    }\n    if (_6119)\n    {\n        int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _6131 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n        float _6132 = _6131.z;\n        if (_6132 > 0.5)\n        {\n            traced = true;\n            float _6145 = dot(_1277.fa_ct_fwd.xyz, world) + _1277.fa_ct_fwd.w;\n            float _6151 = ((0.00200000009499490261077880859375 * _6145) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _6157 = float4(world, 1.0);\n            float _6162 = dot(_1277.fa_ct_vpw, _6157);\n            if (_6162 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _6179 = float2(dot(_1277.fa_ct_vpx, _6157), dot(_1277.fa_ct_vpy, _6157)) / float2(_6162);\n                float _6184 = (_6179.x * 0.5) + 0.5;\n                float _6188;\n                if (_1277.fa_ct_a.y > 0.5)\n                {\n                    _6188 = (_6179.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _6188 = 0.5 - (_6179.y * 0.5);\n                }\n                bool _6204 = _6184 >= 0.0;\n                bool _6210;\n                if (_6204)\n                {\n                    _6210 = _6184 < 1.0;\n                }\n                else\n                {\n                    _6210 = _6204;\n                }\n                bool _6216;\n                if (_6210)\n                {\n                    _6216 = _6188 >= 0.0;\n                }\n                else\n                {\n                    _6216 = _6210;\n                }\n                bool _6222;\n                if (_6216)\n                {\n                    _6222 = _6188 < 1.0;\n                }\n                else\n                {\n                    _6222 = _6216;\n                }\n                if (_6222)\n                {\n                    int2 _6229 = int2(_1277.fa_ct_a.zw);\n                    int2 _6240 = clamp(int2(float2(_6184, _6188) * _1277.fa_ct_a.zw), int2(0), _6229 - int2(1));\n                    bool _6243 = _6132 < 1.5;\n                    float _6244;\n                    if (_6243)\n                    {\n                        _6244 = 1.0;\n                    }\n                    else\n                    {\n                        _6244 = (_6132 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _6258 = fa_screen_tex.read(uint2(_6240), 0);\n                    bool _6261 = _6258.w > 0.5;\n                    bool _6271;\n                    if (_6261)\n                    {\n                        _6271 = abs(_6145 - _6258.x) <= _6151;\n                    }\n                    else\n                    {\n                        _6271 = _6261;\n                    }\n                    if (_6271)\n                    {\n                        best = mod(floor(_6258.z / _6244), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _6240;\n                    }\n                    else\n                    {\n                        int2 param_1 = _6240 + int2(-1);\n                        int2 param_2 = _6229;\n                        float param_3 = _6145;\n                        float param_4 = _6151;\n                        float param_5 = _6244;\n                        float param_6 = best;\n                        float _6296 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6296;\n                        int2 param_7 = _6240 + int2(0, -1);\n                        int2 param_8 = _6229;\n                        float param_9 = _6145;\n                        float param_10 = _6151;\n                        float param_11 = _6244;\n                        float param_12 = _6296;\n                        float _6310 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6310;\n                        int2 param_13 = _6240 + int2(1, -1);\n                        int2 param_14 = _6229;\n                        float param_15 = _6145;\n                        float param_16 = _6151;\n                        float param_17 = _6244;\n                        float param_18 = _6310;\n                        float _6324 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6324;\n                        int2 param_19 = _6240 + int2(-1, 0);\n                        int2 param_20 = _6229;\n                        float param_21 = _6145;\n                        float param_22 = _6151;\n                        float param_23 = _6244;\n                        float param_24 = _6324;\n                        float _6338 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6338;\n                        int2 param_25 = _6240 + int2(1, 0);\n                        int2 param_26 = _6229;\n                        float param_27 = _6145;\n                        float param_28 = _6151;\n                        float param_29 = _6244;\n                        float param_30 = _6338;\n                        float _6352 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6352;\n                        int2 param_31 = _6240 + int2(-1, 1);\n                        int2 param_32 = _6229;\n                        float param_33 = _6145;\n                        float param_34 = _6151;\n                        float param_35 = _6244;\n                        float param_36 = _6352;\n                        float _6366 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6366;\n                        int2 param_37 = _6240 + int2(0, 1);\n                        int2 param_38 = _6229;\n                        float param_39 = _6145;\n                        float param_40 = _6151;\n                        float param_41 = _6244;\n                        float param_42 = _6366;\n                        float _6380 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6380;\n                        int2 param_43 = _6240 + int2(1);\n                        int2 param_44 = _6229;\n                        float param_45 = _6145;\n                        float param_46 = _6151;\n                        float param_47 = _6244;\n                        float param_48 = _6380;\n                        float _6394 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _6394;\n                    }\n                    if ((_1277.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _6413 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_6229.x, 0))), 0);\n                        float _6417;\n                        if (_6243)\n                        {\n                            _6417 = _6413.y;\n                        }\n                        else\n                        {\n                            float _6425;\n                            if (_6132 < 2.5)\n                            {\n                                _6425 = _6413.z;\n                            }\n                            else\n                            {\n                                _6425 = _6413.w;\n                            }\n                            _6417 = _6425;\n                        }\n                        if (_6417 < 16777214.0)\n                        {\n                            float param_49 = _6417;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6444 = !traced;\n    bool _6451;\n    if (!_6444)\n    {\n        _6451 = _1277.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _6451 = _6444;\n    }\n    if (_6451)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6464 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n        m = _6464;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _3088)\n{\n    bool _8595 = _1277.fa_ct_a.x < 0.5;\n    bool _8602;\n    if (!_8595)\n    {\n        _8602 = _3088.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _8602 = _8595;\n    }\n    if (_8602)\n    {\n        return 1.0;\n    }\n    int param = (int(_3088.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _8615 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _8616 = _8615.y;\n    float len = _8616;\n    if (_8616 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8626 = _1277.fa_stereo_px.x > 0.0;\n    bool _8634;\n    if (_8626)\n    {\n        _8634 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _8634 = _8626;\n    }\n    float4 _8635;\n    if (_8634)\n    {\n        _8635 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _8635 = _1277.fa_camera_pos;\n    }\n    float _8646 = length(world - _8635.xyz);\n    float _8655 = 1.0 - smoothstep(0.5 * _1277.fa_ct_b.x, _1277.fa_ct_b.x, _8646);\n    if (_8655 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8661 = len;\n    float _8664 = fast::min(_8661, 0.89999997615814208984375 * dist);\n    len = _8664;\n    float _8669 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8646);\n    float _8674 = _8669 + (0.5 * _8664);\n    float3 _8680 = world + (gn * _8669);\n    float _8682 = fa_shadow_noise(_1277, gl_FragCoord);\n    float occ = 0.0;\n    float _8743;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8697 = (float(k) + _8682) * 0.083333335816860198974609375;\n        float3 _8705 = _8680 + (l * (_8697 * len));\n        float4 _8711 = float4(_8705, 1.0);\n        float _8716 = dot(_1277.fa_ct_vpw, _8711);\n        if (_8716 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _8734 = float2(dot(_1277.fa_ct_vpx, _8711), dot(_1277.fa_ct_vpy, _8711)) / float2(_8716);\n        float _8738 = _8734.x * 0.5;\n        float _8739 = _8738 + 0.5;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _8743 = (_8734.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8743 = 0.5 - (_8734.y * 0.5);\n        }\n        bool _8759 = _8739 < 0.0;\n        bool _8766;\n        if (!_8759)\n        {\n            _8766 = _8739 >= 1.0;\n        }\n        else\n        {\n            _8766 = _8759;\n        }\n        bool _8773;\n        if (!_8766)\n        {\n            _8773 = _8743 < 0.0;\n        }\n        else\n        {\n            _8773 = _8766;\n        }\n        bool _8780;\n        if (!_8773)\n        {\n            _8780 = _8743 >= 1.0;\n        }\n        else\n        {\n            _8780 = _8773;\n        }\n        if (_8780)\n        {\n            break;\n        }\n        float4 _8804 = fa_screen_tex.read(uint2(clamp(int2(float2(_8739, _8743) * _1277.fa_ct_a.zw), int2(0), int2(_1277.fa_ct_a.zw) - int2(1))), 0);\n        if (_8804.w < 0.5)\n        {\n            continue;\n        }\n        float _8822 = (dot(_1277.fa_ct_fwd.xyz, _8705) + _1277.fa_ct_fwd.w) - _8804.x;\n        if ((_8822 > _8669) && (_8822 < _8674))\n        {\n            occ = fast::max(occ, (1.0 - (_8697 * _8697)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_8739, 0.5 - _8738), fast::min(_8743, 1.0 - _8743))));\n        }\n    }\n    return 1.0 - (occ * _8655);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _3088, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread float3& fa_lm)\n{\n    int param = li;\n    float _9520 = fa_baked_keep(param, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_lm);\n    if (_9520 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, fa_shadow_smp, _1277, fa_light_tex) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9546 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _17120 = _9546.color;\n    float _17121 = _9546.attenuation;\n    float _17122 = _9546.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _9550 = shadow_always || fa_light_is_area;\n    bool _9557;\n    if (!_9550)\n    {\n        _9557 = _3088.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _9557 = _9550;\n    }\n    bool _9566;\n    if (!_9557)\n    {\n        _9566 = dot(seen, _9546.direction) > 0.0;\n    }\n    else\n    {\n        _9566 = _9557;\n    }\n    bool _9575;\n    if (!_9566)\n    {\n        _9575 = dot(coat, _9546.direction) > 0.0;\n    }\n    else\n    {\n        _9575 = _9566;\n    }\n    bool _9582;\n    if (_9575)\n    {\n        _9582 = _9546.type == 0;\n    }\n    else\n    {\n        _9582 = _9575;\n    }\n    if (_9582 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9546.direction;\n        float _9593 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex, fa_world_pos);\n        _17122 = _9593;\n        _17120 = (_17120 * _9593) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9610;\n        if (_9575)\n        {\n            _9610 = _9546.type != 0;\n        }\n        else\n        {\n            _9610 = _9575;\n        }\n        bool _9616;\n        if (_9610)\n        {\n            _9616 = _17121 > 0.0;\n        }\n        else\n        {\n            _9616 = _9610;\n        }\n        if (_9616)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _1277);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9546.direction;\n            float _9635 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088, fa_shadow_tex);\n            _17122 = _9635;\n            _17120 = (_17120 * _9635) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9654;\n    if (_9575)\n    {\n        _9654 = _1277.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _9654 = _9575;\n    }\n    bool _9660;\n    if (_9654)\n    {\n        _9660 = _17121 > 0.0;\n    }\n    else\n    {\n        _9660 = _9654;\n    }\n    if (_9660)\n    {\n        float _9667;\n        if (_9546.type == 0)\n        {\n            _9667 = 1000000000.0;\n        }\n        else\n        {\n            _9667 = _9546._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9546.direction;\n        float param_18 = _9667;\n        float _9685 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, gl_FragCoord, _3088);\n        _17122 *= _9685;\n        _17120 *= _9685;\n    }\n    float _9698 = _17121;\n    float _9699 = _9698 * _9520;\n    _17121 = _9699;\n    float3 _9703 = _17120;\n    float3 _9704 = _9703 * _9520;\n    _17120 = _9704;\n    return LightSample{ _9546.direction, _9704, _9699, _17122, _9546._distance, _9546.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _9775 = v - (n * dot(v, n));\n    float3 t = _9775;\n    float _9779 = dot(_9775, _9775);\n    float l2 = _9779;\n    if (_9779 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _9789;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9789 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9789 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _9789;\n        l2 = dot(_9789, _9789);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _10176;\n    if ((j == 0) || (j == 7))\n    {\n        _10176 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10186;\n        if ((j == 3) || (j == 4))\n        {\n            _10186 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10186 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10176 = _10186;\n    }\n    float _10207;\n    if ((j == 1) || (j == 2))\n    {\n        _10207 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10216;\n        if ((j == 5) || (j == 6))\n        {\n            _10216 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10216 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10207 = _10216;\n    }\n    return (pc + (ex * _10176)) + (ey * _10207);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _9824 = dot(a, a);\n    float _9828 = dot(b, b);\n    if ((_9824 < 1.0000000195414813782625560981111e-24) || (_9828 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _9842 = a * rsqrt(_9824);\n    float3 _9847 = b * rsqrt(_9828);\n    float _9851 = dot(_9842, _9847);\n    float _9854 = abs(_9851);\n    float g = (((((((((((0.0416471660137176513671875 * _9854) - 0.1924748718738555908203125) * _9854) + 0.4179156124591827392578125) * _9854) - 0.616057217121124267578125) * _9854) + 0.777722418308258056640625) * _9854) - 0.999542415142059326171875) * _9854) + 1.570791721343994140625;\n    if (_9851 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_9851 * _9851), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9842, _9847) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _9911 = a.z > 0.0;\n    bool _9915 = b.z > 0.0;\n    if (_9911 && _9915)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9911 != _9915)\n        {\n            float3 _9950 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9950.z = 0.0;\n            if (_9911)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9950;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9950;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _9950;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9950;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9999 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _10025 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _10051 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _10077 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9999;\n    float3 param_1 = _10025;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _10025;\n    float3 param_7 = _10051;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _10051;\n    float3 param_13 = _10077;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _10077;\n    float3 param_19 = _9999;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _10245 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _10263;\n    for (int k = 0; k < (2 * _10245); k++)\n    {\n        bool _10260 = k >= _10245;\n        if (_10260)\n        {\n            _10263 = k - _10245;\n        }\n        else\n        {\n            _10263 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_10245 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10309 = 2 * _10263;\n            int param_4 = _10309 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10309 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10309 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_10260));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _10357 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10260)\n        {\n            float2 _17475 = sum;\n            _17475.y = _17475.y + _10357;\n            sum = _17475;\n        }\n        else\n        {\n            float2 _17478 = sum;\n            _17478.x = _17478.x + _10357;\n            sum = _17478;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _10381 = fa_light_base(param, _1277);\n    int param_1 = _10381;\n    int param_2 = _10381 + 1;\n    int param_3 = _10381 + 2;\n    int param_4 = _10381 + 4;\n    float4 _10403 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _10381 + 5;\n    float4 _10408 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    int param_6 = _10381 + 6;\n    float4 _10413 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n    float _10414 = _10413.w;\n    float3 _10419 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz - world_pos;\n    bool _10421 = _10414 < 1.5;\n    bool _10428;\n    if (_10421)\n    {\n        _10428 = dot(fast::normalize(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex).xyz), _10419) >= 0.0;\n    }\n    else\n    {\n        _10428 = _10421;\n    }\n    if (_10428)\n    {\n        return float3(0.0);\n    }\n    bool _10437 = (_10414 > 0.5) && _10421;\n    float _10441 = _10437 ? 1.0539000034332275390625 : 1.0;\n    float3 _10444 = _10403.xyz;\n    float _10446 = _10403.w;\n    float3 _10452 = _10408.xyz;\n    float _10454 = _10408.w;\n    float3 up = _10452 * (_10454 * _10441);\n    float _10460;\n    if (_10437)\n    {\n        _10460 = (3.1415927410125732421875 * _10446) * _10446;\n    }\n    else\n    {\n        _10460 = (4.0 * _10446) * _10454;\n    }\n    if (_10414 > 1.5)\n    {\n        float3 _10486 = cross(_10444, -_10419);\n        float3 perp = _10486;\n        float _10490 = dot(_10486, _10486);\n        float3 _10493;\n        if (_10490 > 1.0000000133514319600180897396058e-10)\n        {\n            _10493 = perp * rsqrt(_10490);\n        }\n        else\n        {\n            _10493 = _10452;\n        }\n        perp = _10493;\n        up = _10493 * _10454;\n    }\n    float _10514 = fast::max(_10460, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10524 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10524;\n    float3 param_10 = n;\n    float3 param_11 = _10419;\n    float3 param_12 = _10524;\n    float3 param_13 = n;\n    float3 param_14 = _10444 * (_10446 * _10441);\n    float3 param_15 = _10524;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10555 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _10555;\n    float2 param_21 = _10555 + float2(64.0, 0.0);\n    float4 _10565 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _10414;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10577 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10577.x) + (((f0 * _10565.x) + ((float3(f90) - f0) * _10565.y)) * _10577.y)) * fa_light_texel(param_2, fa_shadow_smp, fa_light_tex).xyz) * ((((3.1415927410125732421875 * dot(_10419, _10419)) + _10514) / _10514) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1277) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _8206 = 1.0 / alpha;\n    return ((2.0 + _8206) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _8206)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _8241 = fast::max(dot(L.nc, l), 0.0);\n    float _8247 = fast::max(dot(L.nc, h), 0.0);\n    float _8256 = ((_8247 * _8247) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _8256) * _8256)) * (0.5 / fast::max(mix((2.0 * _8241) * L.coat_ndv, _8241 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _8241)) * _8241;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, texture2d<float> fa_light_tex)\n{\n    float _10614;\n    if (bool(L.sheen_on))\n    {\n        _10614 = L.sheen_scale;\n    }\n    else\n    {\n        _10614 = 1.0;\n    }\n    float3 result = base * (L.keep * _10614);\n    float3 _10627 = fast::normalize(l + v);\n    int param = li;\n    float3 _10638 = fa_light_rgb(param, fa_shadow_smp, _1277, fa_light_tex) * window;\n    if (bool(L.sheen_on))\n    {\n        float _10647 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _10627), 0.0);\n        float param_3 = _10647;\n        float param_4 = ndv;\n        result += ((L.sheen * _10638) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10647)) * _10647) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10627;\n        float param_8 = fast::max(dot(v, _10627), 0.0);\n        result += (_10638 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _8109 = tdh / at;\n    float _8113 = bdh / ab;\n    float _8125 = ((_8109 * _8109) + (_8113 * _8113)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _8125) * _8125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _8309 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _8313 = fast::max(_8309 * 0.25, 1.0);\n    float _8335 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _8339 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _8335) * powr(sqrt(fast::max(1.0 - (_8335 * _8335), 0.0)), _8309)) * (_8309 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _8339) * powr(sqrt(fast::max(1.0 - (_8339 * _8339), 0.0)), _8313)) * (_8313 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _8386 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _8399 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8465 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8465) * _8465);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_8399 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8386);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _8399;\n        float param_17 = a2;\n        base = diffuse_color + mix((_8399 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8386, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _8386));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_rt_many_tap(thread const int2& p, thread const int2& size, thread const float& d, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5765 = clamp(p, int2(0), size - int2(1));\n    float4 _5772 = fa_screen_tex.read(uint2(_5765), 0);\n    float _5778 = abs(d - _5772.x);\n    if ((_5772.w > 0.5) && (_5778 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5778;\n        fa_rt_many_px = _5765;\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_many(thread const float3& world, thread const float3& diffuse_color, thread const float3& spec_color, thread int2& fa_rt_many_px, thread float& fa_rt_many_err, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    float4 _5795 = float4(world, 1.0);\n    float2 _5814 = float2(dot(_1277.fa_ct_vpx, _5795), dot(_1277.fa_ct_vpy, _5795)) / float2(fast::max(dot(_1277.fa_ct_vpw, _5795), 9.9999997473787516355514526367188e-05));\n    float _5823;\n    if (_1277.fa_ct_a.y > 0.5)\n    {\n        _5823 = (_5814.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5823 = 0.5 - (_5814.y * 0.5);\n    }\n    int2 _5841 = int2(_1277.fa_ct_a.zw);\n    int2 _5852 = clamp(int2(float2((_5814.x * 0.5) + 0.5, _5823) * _1277.fa_ct_a.zw), int2(0), _5841 - int2(1));\n    float _5861 = dot(_1277.fa_ct_fwd.xyz, world) + _1277.fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    int2 param = _5852;\n    int2 param_1 = _5841;\n    float param_2 = _5861;\n    fa_rt_many_tap(param, param_1, param_2, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5861)))\n    {\n        int2 param_3 = _5852 + int2(-1, 0);\n        int2 param_4 = _5841;\n        float param_5 = _5861;\n        fa_rt_many_tap(param_3, param_4, param_5, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_6 = _5852 + int2(1, 0);\n        int2 param_7 = _5841;\n        float param_8 = _5861;\n        fa_rt_many_tap(param_6, param_7, param_8, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_9 = _5852 + int2(0, -1);\n        int2 param_10 = _5841;\n        float param_11 = _5861;\n        fa_rt_many_tap(param_9, param_10, param_11, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_12 = _5852 + int2(0, 1);\n        int2 param_13 = _5841;\n        float param_14 = _5861;\n        fa_rt_many_tap(param_12, param_13, param_14, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_15 = _5852 + int2(-1);\n        int2 param_16 = _5841;\n        float param_17 = _5861;\n        fa_rt_many_tap(param_15, param_16, param_17, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_18 = _5852 + int2(1, -1);\n        int2 param_19 = _5841;\n        float param_20 = _5861;\n        fa_rt_many_tap(param_18, param_19, param_20, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_21 = _5852 + int2(-1, 1);\n        int2 param_22 = _5841;\n        float param_23 = _5861;\n        fa_rt_many_tap(param_21, param_22, param_23, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_24 = _5852 + int2(1);\n        int2 param_25 = _5841;\n        float param_26 = _5861;\n        fa_rt_many_tap(param_24, param_25, param_26, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5852 + int2(-2, 0);\n        int2 param_28 = _5841;\n        float param_29 = _5861;\n        fa_rt_many_tap(param_27, param_28, param_29, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_30 = _5852 + int2(2, 0);\n        int2 param_31 = _5841;\n        float param_32 = _5861;\n        fa_rt_many_tap(param_30, param_31, param_32, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_33 = _5852 + int2(0, -2);\n        int2 param_34 = _5841;\n        float param_35 = _5861;\n        fa_rt_many_tap(param_33, param_34, param_35, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_36 = _5852 + int2(0, 2);\n        int2 param_37 = _5841;\n        float param_38 = _5861;\n        fa_rt_many_tap(param_36, param_37, param_38, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_39 = _5852 + int2(-2);\n        int2 param_40 = _5841;\n        float param_41 = _5861;\n        fa_rt_many_tap(param_39, param_40, param_41, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_42 = _5852 + int2(2, -2);\n        int2 param_43 = _5841;\n        float param_44 = _5861;\n        fa_rt_many_tap(param_42, param_43, param_44, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_45 = _5852 + int2(-2, 2);\n        int2 param_46 = _5841;\n        float param_47 = _5861;\n        fa_rt_many_tap(param_45, param_46, param_47, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_48 = _5852 + int2(2);\n        int2 param_49 = _5841;\n        float param_50 = _5861;\n        fa_rt_many_tap(param_48, param_49, param_50, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_51 = _5852 + int2(-3, 0);\n        int2 param_52 = _5841;\n        float param_53 = _5861;\n        fa_rt_many_tap(param_51, param_52, param_53, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_54 = _5852 + int2(3, 0);\n        int2 param_55 = _5841;\n        float param_56 = _5861;\n        fa_rt_many_tap(param_54, param_55, param_56, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_57 = _5852 + int2(0, -3);\n        int2 param_58 = _5841;\n        float param_59 = _5861;\n        fa_rt_many_tap(param_57, param_58, param_59, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n        int2 param_60 = _5852 + int2(0, 3);\n        int2 param_61 = _5841;\n        float param_62 = _5861;\n        fa_rt_many_tap(param_60, param_61, param_62, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return float3(0.0);\n    }\n    int _6075 = _5841.x;\n    return (diffuse_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(2 * _6075, 0))), 0).xyz) + (spec_color * fa_screen_tex.read(uint2((fa_rt_many_px + int2(_6075, 0))), 0).yzw);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _7374 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _7377 = _7374.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_7377 * _7377, exp2((-9.27999973297119140625) * ndv)) * _7377) + _7374.y)) + _7374.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6809 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6816 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6823 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6829 = dot(bx.xyz, d);\n    float _6833 = dot(by.xyz, d);\n    float _6837 = dot(bz.xyz, d);\n    float _6843;\n    if (_6829 > 9.9999999747524270787835121154785e-07)\n    {\n        _6843 = (1.0 - _6809) / _6829;\n    }\n    else\n    {\n        float _6857;\n        if (_6829 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6857 = ((-1.0) - _6809) / _6829;\n        }\n        else\n        {\n            _6857 = 1000000015047466219876688855040.0;\n        }\n        _6843 = _6857;\n    }\n    float tx = _6843;\n    float _6874;\n    if (_6833 > 9.9999999747524270787835121154785e-07)\n    {\n        _6874 = (1.0 - _6816) / _6833;\n    }\n    else\n    {\n        float _6887;\n        if (_6833 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6887 = ((-1.0) - _6816) / _6833;\n        }\n        else\n        {\n            _6887 = 1000000015047466219876688855040.0;\n        }\n        _6874 = _6887;\n    }\n    float ty = _6874;\n    float _6903;\n    if (_6837 > 9.9999999747524270787835121154785e-07)\n    {\n        _6903 = (1.0 - _6823) / _6837;\n    }\n    else\n    {\n        float _6916;\n        if (_6837 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6916 = ((-1.0) - _6823) / _6837;\n        }\n        else\n        {\n            _6916 = 1000000015047466219876688855040.0;\n        }\n        _6903 = _6916;\n    }\n    float _6928 = tx;\n    float _6931 = (_6928 > 0.0) ? _6928 : 1000000015047466219876688855040.0;\n    tx = _6931;\n    float _6932 = ty;\n    float _6935 = (_6932 > 0.0) ? _6932 : 1000000015047466219876688855040.0;\n    ty = _6935;\n    float _6945 = fast::min(_6931, fast::min(_6935, (_6903 > 0.0) ? _6903 : 1000000015047466219876688855040.0));\n    if (_6945 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6961 = (fa_world_pos + (d * _6945)) - posw.xyz;\n    float3 _6966;\n    if (dot(_6961, _6961) > 1.0000000133514319600180897396058e-10)\n    {\n        _6966 = fast::normalize(_6961);\n    }\n    else\n    {\n        _6966 = d;\n    }\n    return _6966;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6642;\n    if (lv == 0)\n    {\n        _6642 = 0.0;\n    }\n    else\n    {\n        _6642 = res + 2.0;\n    }\n    float _6652;\n    if (lv == 0)\n    {\n        _6652 = 0.0;\n    }\n    else\n    {\n        _6652 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_6642, _6652)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6698;\n    if (res > 64.5)\n    {\n        _6698 = 5.0;\n    }\n    else\n    {\n        _6698 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6713 = fast::clamp(rough, 0.0, 1.0) * (_6698 - 1.0);\n    int _6720 = int(fast::min(floor(_6713), _6698 - 2.0));\n    float _6725 = _6713 - float(_6720);\n    float3 param = d;\n    float2 _6729 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6720;\n    float2 param_4 = _6729;\n    float3 _6739 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_6725 < 0.00200000009499490261077880859375)\n    {\n        return _6739;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6720 + 1;\n    float2 param_8 = _6729;\n    return mix(_6739, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_6725));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6992 = (1.0 - _1277.fa_rpa_tile.w) - _1277.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6996 = _6992 > 0.0005000000237487256526947021484375;\n    bool _7002;\n    if (_6996)\n    {\n        _7002 = _1277.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _7002 = _6996;\n    }\n    if (_7002)\n    {\n        float _7008 = rough * rough;\n        float _7037 = 0.60000002384185791015625 * _7008;\n        outc = mix(mix(_1277.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_1277.fa_env_horizon.xyz, _1277.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _7008)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _7037, 0.0500000007450580596923828125 + _7037, d.y))), ((_1277.fa_env_sky.xyz + _1277.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_7008 * 0.60000002384185791015625)) * _6992;\n    }\n    float4 _7101;\n    float4 _7122;\n    float4 _7136;\n    float4 _7150;\n    float4 _7164;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1277.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6992;\n        bool _7091;\n        if (_6996)\n        {\n            _7091 = _1277.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _7091 = _6996;\n        }\n        bool run = _7091;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7101 = _1277.fa_rpa_tile;\n            }\n            else\n            {\n                _7101 = _1277.fa_rpb_tile;\n            }\n            origin = _7101.xy;\n            res = _7101.z;\n            wgt = _7101.w;\n            run = _7101.w > 0.0;\n            if (t == 1)\n            {\n                _7122 = _1277.fa_rpa_pos;\n            }\n            else\n            {\n                _7122 = _1277.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _7136 = _1277.fa_rpa_bx;\n            }\n            else\n            {\n                _7136 = _1277.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _7150 = _1277.fa_rpa_by;\n            }\n            else\n            {\n                _7150 = _1277.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _7164 = _1277.fa_rpa_bz;\n            }\n            else\n            {\n                _7164 = _1277.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _7122;\n                float4 param_2 = _7136;\n                float4 param_3 = _7150;\n                float4 param_4 = _7164;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _7929 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7929, _7929) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_7929), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7957;\n            if (L.aniso >= 0.0)\n            {\n                _7957 = L.b;\n            }\n            else\n            {\n                _7957 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7957, v), _7957), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7988 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7988.x) + (float3(L.f90) * _7988.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _8058 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _8058.x) + _8058.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _1277, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_pv_reflect(thread const float3& n, thread const float& roughness, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _1277, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _14576 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14576 > 0.0))\n    {\n        return 1.0;\n    }\n    float3 param = n;\n    return mix(1.0, fast::clamp((dot(fa_pv_light, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / fast::max(dot(fa_ambient_light(param, _1277, fa_env_smp, fa_probe_atlas), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14576);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _1277)\n{\n    return fast::max(floor(_1277.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _1277)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _1277).y;\n    }\n    return float2(_1277.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    int param = k;\n    float2 _8925 = fa_xm_size(param, _1277);\n    int param_1 = k;\n    float2 _8929 = fa_xm_origin(param_1, _1277);\n    float2 _8935 = (uv * _8925) - float2(0.5);\n    float2 _8938 = fract(_8935);\n    float2 _8941 = floor(_8935);\n    float2 param_2 = _8925;\n    float2 param_3 = _8929;\n    float2 param_4 = _8941;\n    float2 param_5 = _8925;\n    float2 param_6 = _8929;\n    float2 param_7 = _8941 + float2(1.0, 0.0);\n    float2 param_8 = _8925;\n    float2 param_9 = _8929;\n    float2 param_10 = _8941 + float2(0.0, 1.0);\n    float2 param_11 = _8925;\n    float2 param_12 = _8929;\n    float2 param_13 = _8941 + float2(1.0);\n    float3 _8983 = float3(_8938.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp), _8983), mix(fa_xm_texel(param_8, param_9, param_10, fa_screen_tex, fa_shadow_smp), fa_xm_texel(param_11, param_12, param_13, fa_screen_tex, fa_shadow_smp), _8983), float3(_8938.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277)\n{\n    float _9002 = fast::max(_1277.fa_tr_b.w - 1.0, 0.0);\n    float _9006 = fast::clamp(lod, 0.0, _9002);\n    int _9010 = int(floor(_9006));\n    int param = _9010;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, fa_screen_tex, fa_shadow_smp, _1277);\n    float _9020 = float(_9010);\n    float _9021 = _9006 - _9020;\n    bool _9023 = _9021 > 0.001000000047497451305389404296875;\n    bool _9030;\n    if (_9023)\n    {\n        _9030 = _9020 < _9002;\n    }\n    else\n    {\n        _9030 = _9023;\n    }\n    if (_9030)\n    {\n        int param_2 = _9010 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, fa_screen_tex, fa_shadow_smp, _1277), float3(_9021));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1277, thread float3& fa_world_pos)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _9056 = fa_env_brdf(param, param_1);\n    float3 _9080 = ((float3(1.0) - fast::clamp((f0 * _9056.x) + (float3(f90) * _9056.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _9080;\n    float _9086 = fast::max(s.thickness, 0.0);\n    bool _9091 = _9086 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _9091)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _9086);\n    }\n    bool _9116 = _1277.fa_tr_a.w > 1.5;\n    bool _9122;\n    if (_9116)\n    {\n        _9122 = _1277.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _9122 = _9116;\n    }\n    bool _9129;\n    if (!_9122)\n    {\n        _9129 = _1277.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _9129 = _9122;\n    }\n    if (_9129)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _9144 = float4(fa_world_pos, 1.0);\n    float _9149 = dot(_1277.fa_ct_vpw, _9144);\n    float2 uv0 = float2(0.5);\n    if (_9149 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _9167 = float2(dot(_1277.fa_ct_vpx, _9144), dot(_1277.fa_ct_vpy, _9144)) / float2(_9149);\n        float _9175;\n        if (_1277.fa_ct_a.y > 0.5)\n        {\n            _9175 = (_9167.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9175 = 0.5 - (_9167.y * 0.5);\n        }\n        uv0 = float2((_9167.x * 0.5) + 0.5, _9175);\n    }\n    if (_1277.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _9196 = fa_xm_size(param_2, _1277);\n        float2 _9204 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _9196);\n        if (fa_screen_tex.read(uint2(int2(_9204)), 0).w > 0.5)\n        {\n            int _9224 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9246 = abs(dx) > _9224;\n                    bool _9254;\n                    if (!_9246)\n                    {\n                        _9254 = abs(dy) > _9224;\n                    }\n                    else\n                    {\n                        _9254 = _9246;\n                    }\n                    if (_9254)\n                    {\n                        continue;\n                    }\n                    float4 _9275 = fa_screen_tex.read(uint2(int2(fast::clamp(_9204 + float2(float(dx), float(dy)), float2(0.0), _9196 - float2(1.0)))), 0);\n                    if (_9275.w > 0.5)\n                    {\n                        acc += _9275.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _9080 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_9091)\n    {\n        float4 _9323 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _9086), 1.0);\n        float _9328 = dot(_1277.fa_ct_vpw, _9323);\n        uv = float2(0.5);\n        if (_9328 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _9345 = float2(dot(_1277.fa_ct_vpx, _9323), dot(_1277.fa_ct_vpy, _9323)) / float2(_9328);\n            float _9353;\n            if (_1277.fa_ct_a.y > 0.5)\n            {\n                _9353 = (_9345.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _9353 = 0.5 - (_9345.y * 0.5);\n            }\n            uv = float2((_9345.x * 0.5) + 0.5, _9353);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_1277.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, fa_screen_tex, fa_shadow_smp, _1277);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _3088)\n{\n    if (_3088.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_3088.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5370 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5373;\n            if (_5370 == 0)\n            {\n                _5373 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5381;\n                if (_5370 == 1)\n                {\n                    _5381 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5389;\n                    if (_5370 == 2)\n                    {\n                        _5389 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5397;\n                        if (_5370 == 3)\n                        {\n                            _5397 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5397 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_5370 == 4));\n                        }\n                        _5389 = _5397;\n                    }\n                    _5381 = _5389;\n                }\n                _5373 = _5381;\n            }\n            paint = mix(_5373, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5429 = int(_3088.fa_shadow_cfg.x + 0.5);\n    float _5439 = dot(world - _3088.fa_shadow_eye.xyz, _3088.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5442 = _5429 > 0;\n    bool _5451;\n    if (_5442)\n    {\n        int param = _5429 - 1;\n        _5451 = _5439 <= fa_shadow_split_at(param, _3088);\n    }\n    else\n    {\n        _5451 = _5442;\n    }\n    if (_5451)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5455 = _5429 > 1;\n        bool _5462;\n        if (_5455)\n        {\n            _5462 = _5439 > _3088.fa_shadow_split.x;\n        }\n        else\n        {\n            _5462 = _5455;\n        }\n        if (_5462)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5466 = _5429 > 2;\n        bool _5473;\n        if (_5466)\n        {\n            _5473 = _5439 > _3088.fa_shadow_split.y;\n        }\n        else\n        {\n            _5473 = _5466;\n        }\n        if (_5473)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5477 = _5429 > 3;\n        bool _5484;\n        if (_5477)\n        {\n            _5484 = _5439 > _3088.fa_shadow_split.z;\n        }\n        else\n        {\n            _5484 = _5477;\n        }\n        if (_5484)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _1277)\n{\n    if (_1277.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14628 = int(fa_pv_info.x + 0.5);\n    float3 _14632;\n    if (_14628 == 0)\n    {\n        _14632 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _14639;\n        if (_14628 == 1)\n        {\n            _14639 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _14639 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_14628 == 2));\n        }\n        _14632 = _14639;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14632 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int _800 = int(g0.w);\n    float2 _814 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _817 = int2(_814);\n    int2 _828 = min((_817 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _833 = _814 - float2(_817);\n    int2 _859 = int2((k - ((k / _800) * _800)) * int(g0.x), ((k / _800) * int(g0.y)) + int(g1.w));\n    float4 _890 = float4(_833.x);\n    return mix(mix(fa_screen_tex.read(uint2((_859 + _817)), 0), fa_screen_tex.read(uint2((_859 + int2(_828.x, _817.y))), 0), _890), mix(fa_screen_tex.read(uint2((_859 + int2(_817.x, _828.y))), 0), fa_screen_tex.read(uint2((_859 + _828)), 0), _890), float4(_833.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    float _936 = fast::clamp(r, 0.0, g1.y);\n    float _941;\n    if (_936 < g1.x)\n    {\n        _941 = _936 / g1.x;\n    }\n    else\n    {\n        _941 = 1.0 + (((g0.z - 1.0) * log(_936 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _966 = g0.z - 1.0;\n    int _968 = int(fast::clamp(floor(_941), 0.0, _966));\n    float _972;\n    if (_968 == 0)\n    {\n        _972 = 0.0;\n    }\n    else\n    {\n        _972 = g1.x * exp((g1.z * float(_968 - 1)) / _966);\n    }\n    float _1010 = fast::clamp((_936 - _972) / fast::max((g1.x * exp((g1.z * float(_968)) / _966)) - _972, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_968 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _968 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_screen_tex, fa_shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _968;\n    float2 param_7 = s;\n    float4 _1036 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp);\n    float _1039 = _1036.w;\n    float _1043 = fast::max(_1039 - lo.w, 0.0);\n    float _1047;\n    if (_1043 > 9.9999997473787516355514526367188e-05)\n    {\n        float _1051 = -_1043;\n        _1047 = (1.0 - exp(_1051 * _1010)) / (1.0 - exp(_1051));\n    }\n    else\n    {\n        _1047 = _1010;\n    }\n    return float4(mix(lo.xyz, _1036.xyz, float3(_1047)), exp(-mix(lo.w, _1039, _1010)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _11169 = int2(frag) & int2(3);\n    int _11172 = _11169.x;\n    int _11175 = _11169.y;\n    int _11176 = _11175 & 1;\n    int _11189 = _11175 >> 1;\n    return (float((4 * ((2 * ((_11172 & 1) ^ _11176)) + _11176)) + ((2 * ((_11172 >> 1) ^ _11189)) + _11189)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _1277, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _11212 = _1277.fa_retro.z > 0.5;\n    if (_11212)\n    {\n        float3 param = c;\n        float3 _11217 = fa_linear_to_srgb(param);\n        c = _11217;\n    }\n    float _11222 = exp2(_1277.fa_retro.x) - 1.0;\n    float _11227;\n    if (_1277.fa_retro.y > 0.5)\n    {\n        float _11237;\n        if (gl_FragCoord.x >= _1277.fa_stereo_px.x)\n        {\n            _11237 = _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _11237 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_11237, 0.0);\n        _11227 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11227 = 0.5;\n    }\n    c = floor((c * _11222) + float3(_11227)) / float3(_11222);\n    if (_11212)\n    {\n        float3 param_2 = c;\n        float3 _11267 = fa_srgb_to_linear(param_2);\n        c = _11267;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _1277 [[buffer(1)]], constant fa_shadows& _3088 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> height [[texture(6)]], texture2d<float> fa_probe_atlas [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], texture2d<float> fa_light_atlas [[texture(9)]], texture2d<float> fa_lightmap [[texture(10)]], texture2d<float> fa_decal_tex [[texture(11)]], texture2d<float> fa_screen_tex [[texture(12)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler height_smp [[sampler(2)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _16588 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _16588 = -_16588;\n    }\n    float2 param = in.fa_uv;\n    float2 _15535 = fa_retro_uv(param, _1277, gl_FragCoord);\n    bool _15542 = _1277.fa_stereo_px.x > 0.0;\n    bool _15550;\n    if (_15542)\n    {\n        _15550 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n    }\n    else\n    {\n        _15550 = _15542;\n    }\n    float4 _15551;\n    if (_15550)\n    {\n        _15551 = _1277.fa_camera_pos_r;\n    }\n    else\n    {\n        _15551 = _1277.fa_camera_pos;\n    }\n    float3 _15563 = fast::normalize(_15551.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, fa_shadow_smp, _1277, fa_light_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _16588, in.fa_world_tangent, _15535, in.fa_vertex_color, _15563, short(gl_FrontFacing) };\n    Surface _15571 = fa_standard_surface(param_2, fa_shadow_smp, _1277, fa_light_tex, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _16619 = _15571.albedo;\n    float _16620 = _15571.alpha;\n    float3 _16621 = _15571.normal;\n    float _16622 = _15571.metallic;\n    float _16623 = _15571.roughness;\n    float _16624 = _15571.occlusion;\n    float3 _16625 = _15571.emission;\n    float _16626 = _15571.clearcoat;\n    float _16627 = _15571.clearcoat_roughness;\n    float3 _16628 = _15571.sheen_color;\n    float _16629 = _15571.sheen_roughness;\n    float _16630 = _15571.anisotropy;\n    float _16631 = _15571.anisotropy_rotation;\n    float _16632 = _15571.specular;\n    float _16633 = _15571.ior;\n    float3 _16634 = _15571.specular_color;\n    float _16635 = _15571.transmission;\n    float _16636 = _15571.thickness;\n    float3 _16637 = _15571.attenuation_color;\n    float _16638 = _15571.attenuation_distance;\n    float _16639 = _15571.hair;\n    float _16640 = _15571.hair_shift;\n    float _16641 = _15571.hair_secondary_shift;\n    float3 _16642 = _15571.hair_secondary_color;\n    float _16643 = _15571.hair_wrap;\n    float2 _16644 = _15571.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _16588, in.fa_world_tangent, _15535, in.fa_vertex_color, _15563, short(gl_FrontFacing) };\n    Surface param_4 = _15571;\n    surface(param_3, param_4, height, height_smp);\n    _16619 = param_4.albedo;\n    _16620 = param_4.alpha;\n    _16621 = param_4.normal;\n    _16622 = param_4.metallic;\n    _16623 = param_4.roughness;\n    _16624 = param_4.occlusion;\n    _16625 = param_4.emission;\n    _16626 = param_4.clearcoat;\n    _16627 = param_4.clearcoat_roughness;\n    _16628 = param_4.sheen_color;\n    _16629 = param_4.sheen_roughness;\n    _16630 = param_4.anisotropy;\n    _16631 = param_4.anisotropy_rotation;\n    _16632 = param_4.specular;\n    _16633 = param_4.ior;\n    _16634 = param_4.specular_color;\n    _16635 = param_4.transmission;\n    _16636 = param_4.thickness;\n    _16637 = param_4.attenuation_color;\n    _16638 = param_4.attenuation_distance;\n    _16639 = param_4.hair;\n    _16640 = param_4.hair_shift;\n    _16641 = param_4.hair_secondary_shift;\n    _16642 = param_4.hair_secondary_color;\n    _16643 = param_4.hair_wrap;\n    _16644 = param_4.hair_flow;\n    if (_1277.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644 };\n        fa_ground_blend(param_5, param_6, fa_shadow_smp, _1277, fa_light_tex, fa_smp, fa_emissive_tex);\n        _16619 = param_6.albedo;\n        _16620 = param_6.alpha;\n        _16621 = param_6.normal;\n        _16622 = param_6.metallic;\n        _16623 = param_6.roughness;\n        _16624 = param_6.occlusion;\n        _16625 = param_6.emission;\n        _16626 = param_6.clearcoat;\n        _16627 = param_6.clearcoat_roughness;\n        _16628 = param_6.sheen_color;\n        _16629 = param_6.sheen_roughness;\n        _16630 = param_6.anisotropy;\n        _16631 = param_6.anisotropy_rotation;\n        _16632 = param_6.specular;\n        _16633 = param_6.ior;\n        _16634 = param_6.specular_color;\n        _16635 = param_6.transmission;\n        _16636 = param_6.thickness;\n        _16637 = param_6.attenuation_color;\n        _16638 = param_6.attenuation_distance;\n        _16639 = param_6.hair;\n        _16640 = param_6.hair_shift;\n        _16641 = param_6.hair_secondary_shift;\n        _16642 = param_6.hair_secondary_color;\n        _16643 = param_6.hair_wrap;\n        _16644 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _16588;\n    float3 param_9 = _16619;\n    float3 param_10 = _16621;\n    fa_apply_decals(param_7, param_8, param_9, param_10, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, fa_decal_tex);\n    _16619 = param_9;\n    _16621 = param_10;\n    if (_1277.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644 };\n        float3 param_12 = _16588;\n        fa_apply_weather(param_11, param_12, fa_footprint, fa_shadow_smp, _1277, fa_light_tex, in.fa_world_pos);\n        _16619 = param_11.albedo;\n        _16620 = param_11.alpha;\n        _16621 = param_11.normal;\n        _16622 = param_11.metallic;\n        _16623 = param_11.roughness;\n        _16624 = param_11.occlusion;\n        _16625 = param_11.emission;\n        _16626 = param_11.clearcoat;\n        _16627 = param_11.clearcoat_roughness;\n        _16628 = param_11.sheen_color;\n        _16629 = param_11.sheen_roughness;\n        _16630 = param_11.anisotropy;\n        _16631 = param_11.anisotropy_rotation;\n        _16632 = param_11.specular;\n        _16633 = param_11.ior;\n        _16634 = param_11.specular_color;\n        _16635 = param_11.transmission;\n        _16636 = param_11.thickness;\n        _16637 = param_11.attenuation_color;\n        _16638 = param_11.attenuation_distance;\n        _16639 = param_11.hair;\n        _16640 = param_11.hair_shift;\n        _16641 = param_11.hair_secondary_shift;\n        _16642 = param_11.hair_secondary_color;\n        _16643 = param_11.hair_wrap;\n        _16644 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_1277.fa_emissive.w > 0.5)\n    {\n        result = _16619;\n    }\n    else\n    {\n        float3 _15635 = fast::normalize(_16621);\n        bool _15641 = _1277.fa_pv.y > 0.5;\n        bool _15647;\n        if (_15641)\n        {\n            _15647 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15647 = _15641;\n        }\n        if (_15647)\n        {\n            float3 param_13 = _15635;\n            float3 param_14 = _15563;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        float _15658 = fast::clamp(_16622, 0.0, 1.0);\n        float _15662 = fast::clamp(_16623, 0.0500000007450580596923828125, 1.0);\n        float _15666 = _15662 * _15662;\n        float _15670 = _15666 * _15666;\n        float _15675 = fast::max(dot(_15635, _15563), 9.9999997473787516355514526367188e-05);\n        float _15681 = 1.0 - _15658;\n        float _15682 = fast::clamp(_16635, 0.0, 1.0) * _15681;\n        float3 _15691 = (_16619 * _15681) * (1.0 - _15682);\n        float3 _15698 = mix(float3(0.039999999105930328369140625), _16619, float3(_15658));\n        float3 f0 = _15698;\n        SurfaceInput param_15 = SurfaceInput{ in.fa_world_pos, _16588, in.fa_world_tangent, _15535, in.fa_vertex_color, _15563, short(gl_FrontFacing) };\n        Surface param_16 = Surface{ _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644 };\n        float3 param_17 = _15635;\n        float3 param_18 = _15563;\n        float param_19 = _15658;\n        float param_20 = _15662;\n        float3 param_21 = _15698;\n        FaLayers _15714 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15635;\n        float3 lit = (fa_indirect_diffuse(param_22, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _15691) * _16624;\n        if (_15714.on)\n        {\n            lit *= _15714.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_1277.fa_gi_px.z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15812;\n        float _15883;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15755 = fa_cl_light(param_23, fa_shadow_smp, _1277, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n            int param_24 = _15755;\n            if (fa_baked_keep(param_24, fa_pv_cover, fa_shadow_smp, _1277, fa_light_tex, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            bool _15769 = (_1277.fa_gi_px.z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15776;\n            if (_15769)\n            {\n                int param_25 = _15755;\n                _15776 = !fa_light_looped(param_25, fa_shadow_smp, _1277, fa_light_tex);\n            }\n            else\n            {\n                _15776 = _15769;\n            }\n            if (_15776)\n            {\n                continue;\n            }\n            float3 sgn = _16588;\n            bool _15785 = _1277.fa_leaf_a.x > 0.0;\n            bool _15792;\n            if (_15785)\n            {\n                int param_26 = _15755;\n                _15792 = fa_light_type(param_26, fa_shadow_smp, _1277, fa_light_tex) < 2.5;\n            }\n            else\n            {\n                _15792 = _15785;\n            }\n            if (_15792)\n            {\n                int param_27 = _15755;\n                float3 param_28 = in.fa_world_pos;\n                float3 param_29 = _16588;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29, fa_shadow_smp, _1277, fa_light_tex);\n            }\n            bool _15811;\n            if (_15714.on)\n            {\n                _15811 = _15714.coat > 0.0;\n            }\n            else\n            {\n                _15811 = _15714.on;\n            }\n            if (_15811)\n            {\n                _15812 = _15714.nc;\n            }\n            else\n            {\n                _15812 = _15635;\n            }\n            bool _15832;\n            if (!_15785)\n            {\n                _15832 = _15714.on && _15714.hair_on;\n            }\n            else\n            {\n                _15832 = _15785;\n            }\n            int param_30 = _15755;\n            float3 param_31 = in.fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15635;\n            float3 param_34 = _15812;\n            bool param_35 = _15832;\n            LightSample _15847 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _3088, fa_shadow_tex, in.fa_world_pos, in.fa_lm);\n            float _15854 = dot(_15635, _15847.direction);\n            float _15855 = fast::max(_15854, 0.0);\n            float _15861 = _15847.attenuation * _15847.shadow;\n            float3 _15866 = fast::normalize(_15847.direction + _15563);\n            float _15871 = fast::max(dot(_15635, _15866), 0.0);\n            float _15876 = fast::max(dot(_15563, _15866), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15714.on)\n                {\n                    _15883 = _15714.f90;\n                }\n                else\n                {\n                    _15883 = 1.0;\n                }\n                int param_36 = _15755;\n                float3 param_37 = in.fa_world_pos;\n                float3 param_38 = _15635;\n                float3 param_39 = _15563;\n                float3 param_40 = _15691;\n                float3 param_41 = f0;\n                float param_42 = _15883;\n                float param_43 = _15662;\n                float param_44 = _15675;\n                float param_45 = _15861;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, fa_shadow_smp, _1277, fa_light_tex, fa_light_atlas, fa_env_smp);\n                if (_15714.on)\n                {\n                    FaLayers param_46 = _15714;\n                    float3 param_47 = area;\n                    int param_48 = _15755;\n                    float3 param_49 = _15635;\n                    float3 param_50 = _15563;\n                    float3 param_51 = _15847.direction;\n                    float param_52 = _15675;\n                    float param_53 = _15861;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, fa_shadow_smp, _1277, fa_light_tex);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15714.on)\n                {\n                    FaLayers param_54 = _15714;\n                    float3 param_55 = _15691;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15635;\n                    float3 param_58 = _15563;\n                    float3 param_59 = _15847.direction;\n                    float3 param_60 = _15866;\n                    float param_61 = _15855;\n                    float param_62 = _15675;\n                    float param_63 = _15871;\n                    float param_64 = _15876;\n                    float param_65 = _15666;\n                    float param_66 = _15670;\n                    int param_67 = _15755;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint) * _15861));\n                }\n                else\n                {\n                    float _15987 = ((_15871 * _15871) * (_15670 - 1.0)) + 1.0;\n                    int param_68 = _15755;\n                    lit += (((_15691 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _15876, 5.0))) * (((_15670 / ((3.1415927410125732421875 * _15987) * _15987)) * (0.5 / fast::max(mix((2.0 * _15855) * _15675, _15855 + _15675, _15666), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15855))) * (fa_light_rgb(param_68, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint)) * (_15855 * _15861));\n                }\n            }\n            if (_15785 && (!fa_light_is_area))\n            {\n                float _16055 = fast::clamp(-_15854, 0.0, 1.0);\n                if (_16055 > 0.0)\n                {\n                    int param_69 = _15755;\n                    lit += (((_15691 * _1277.fa_leaf_b.xyz) * (fa_light_rgb(param_69, fa_shadow_smp, _1277, fa_light_tex) * fa_light_tint)) * (((_15861 * _16055) * powr(fast::clamp(dot(_15563, -_15847.direction), 9.9999997473787516355514526367188e-05, 1.0), _1277.fa_leaf_a.y)) * _1277.fa_leaf_a.x));\n                }\n            }\n        }\n        if (_1277.fa_gi_px.z > 0.5)\n        {\n            float3 param_70 = in.fa_world_pos;\n            float3 param_71 = _15691;\n            float3 param_72 = fast::max(f0, float3(0.039999999105930328369140625));\n            float3 _16106 = fa_rt_many(param_70, param_71, param_72, fa_rt_many_px, fa_rt_many_err, fa_screen_tex, fa_shadow_smp, _1277);\n            lit += _16106;\n        }\n        FaLayers param_73 = _15714;\n        float3 param_74 = _15635;\n        float3 param_75 = _15563;\n        float3 param_76 = f0;\n        float param_77 = _15662;\n        float param_78 = _16624;\n        float3 param_79 = _15635;\n        float param_80 = _15662;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78, _1277, fa_env_smp, in.fa_world_pos, fa_probe_atlas) * fa_pv_reflect(param_79, param_80, fa_pv_light, fa_pv_cover, _1277, fa_env_smp, fa_probe_atlas));\n        if (_15682 > 0.0)\n        {\n            float _16138;\n            if (_15714.on)\n            {\n                _16138 = _15714.f90;\n            }\n            else\n            {\n                _16138 = 1.0;\n            }\n            float _16146;\n            if (_15714.on)\n            {\n                _16146 = _15714.base_scale;\n            }\n            else\n            {\n                _16146 = 1.0;\n            }\n            Surface param_81 = Surface{ _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644 };\n            float3 param_82 = _15635;\n            float3 param_83 = _15563;\n            float param_84 = _15662;\n            float3 param_85 = f0;\n            float param_86 = _16138;\n            float param_87 = _16146;\n            float param_88 = _15682;\n            float param_89 = fa_tr_blend;\n            float3 _16170 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, fa_screen_tex, fa_shadow_smp, _1277, in.fa_world_pos);\n            fa_tr_blend = param_89;\n            lit += _16170;\n            fa_fog_behind += _16170;\n            fa_fog_behind_k = _15682 * dot(fast::clamp(_16619, float3(0.0), float3(1.0)), float3(0.3333333432674407958984375));\n        }\n        result = lit;\n    }\n    float3 _16187 = result;\n    float3 _16188 = _16187 + _16625;\n    result = _16188;\n    float3 param_90 = _16188;\n    float3 param_91 = in.fa_world_pos;\n    float3 _16194 = fa_shadow_debug(param_90, param_91, fa_vsm_level, fa_vsm_fresh, _3088);\n    result = _16194;\n    float3 param_92 = _16194;\n    result = fa_pv_debug(param_92, fa_pv_cover, fa_pv_info, _1277);\n    bool _16200 = _1277.fa_fog.w > 0.0;\n    bool _16207;\n    if (!_16200)\n    {\n        _16207 = _1277.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _16207 = _16200;\n    }\n    if (_16207)\n    {\n        bool _16223;\n        if (_15542)\n        {\n            _16223 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _16223 = _15542;\n        }\n        float4 _16224;\n        if (_16223)\n        {\n            _16224 = _1277.fa_camera_pos_r;\n        }\n        else\n        {\n            _16224 = _1277.fa_camera_pos;\n        }\n        float3 _16234 = in.fa_world_pos - _16224.xyz;\n        float _16240 = dot(_16234, _1277.fa_fog_c.xyz);\n        bool _16244 = _1277.fa_fog_c.w > 0.5;\n        float _16245;\n        if (_16244)\n        {\n            _16245 = _16240;\n        }\n        else\n        {\n            _16245 = length(_16234);\n        }\n        float _16257 = _16245 - _1277.fa_fog_b.x;\n        if (_16257 > 0.0)\n        {\n            float _16266 = _1277.fa_fog.w * _16257;\n            float tau = _16266 * _16266;\n            if (_1277.fa_fog_b.y > 0.0)\n            {\n                float _16282;\n                if (_16244)\n                {\n                    _16282 = in.fa_world_pos.y - (_1277.fa_fog_c.y * _16240);\n                }\n                else\n                {\n                    bool _16302;\n                    if (_15542)\n                    {\n                        _16302 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _16302 = _15542;\n                    }\n                    float4 _16303;\n                    if (_16302)\n                    {\n                        _16303 = _1277.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _16303 = _1277.fa_camera_pos;\n                    }\n                    _16282 = _16303.y;\n                }\n                float _16322 = mix(_16282, in.fa_world_pos.y, fast::clamp(_1277.fa_fog_b.x / _16245, 0.0, 1.0));\n                float _16326 = in.fa_world_pos.y - _16322;\n                float _16331 = _16322 - _1277.fa_fog_b.z;\n                float _16336 = in.fa_world_pos.y - _1277.fa_fog_b.z;\n                bool _16339 = _16331 <= 0.0;\n                bool _16340 = !_16339;\n                bool _16346;\n                if (_16340)\n                {\n                    _16346 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16346 = _16339;\n                }\n                float _16347;\n                if (_16346)\n                {\n                    _16347 = _1277.fa_fog_b.y;\n                }\n                else\n                {\n                    _16347 = _1277.fa_fog_b.y * exp(-fast::min(_1277.fa_fog_b.w * _16331, 80.0));\n                }\n                bool _16374;\n                if (_16340)\n                {\n                    _16374 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16374 = _16339;\n                }\n                float _16375;\n                if (_16374)\n                {\n                    _16375 = _1277.fa_fog_b.y * _16331;\n                }\n                else\n                {\n                    _16375 = (_1277.fa_fog_b.y * (1.0 - exp(-fast::min(_1277.fa_fog_b.w * _16331, 80.0)))) / _1277.fa_fog_b.w;\n                }\n                bool _16400 = _16336 <= 0.0;\n                bool _16407;\n                if (!_16400)\n                {\n                    _16407 = _1277.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16407 = _16400;\n                }\n                float _16408;\n                if (_16407)\n                {\n                    _16408 = _1277.fa_fog_b.y * _16336;\n                }\n                else\n                {\n                    _16408 = (_1277.fa_fog_b.y * (1.0 - exp(-fast::min(_1277.fa_fog_b.w * _16336, 80.0)))) / _1277.fa_fog_b.w;\n                }\n                float _16435;\n                if (abs(_16326) < 0.001000000047497451305389404296875)\n                {\n                    _16435 = _16347;\n                }\n                else\n                {\n                    _16435 = (_16408 - _16375) / _16326;\n                }\n                tau += (_16257 * fast::max(_16435, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_1277.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_16245 - _1277.fa_retro_b.x) / fast::max(_1277.fa_retro_b.y - _1277.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _1277.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16488 = 1.0 - fa_tr_blend;\n        result /= float3(_16488);\n        _16620 *= _16488;\n    }\n    if (_1277.fa_fg0.x > 0.0)\n    {\n        bool _16529;\n        if (_15542)\n        {\n            _16529 = gl_FragCoord.x >= _1277.fa_stereo_px.x;\n        }\n        else\n        {\n            _16529 = _15542;\n        }\n        float4 _16530;\n        if (_16529)\n        {\n            _16530 = _1277.fa_camera_pos_r;\n        }\n        else\n        {\n            _16530 = _1277.fa_camera_pos;\n        }\n        float4 param_93 = _1277.fa_fg0;\n        float4 param_94 = _1277.fa_fg1;\n        float2 param_95 = (gl_FragCoord.xy - _1277.fa_fg_rect.xy) * _1277.fa_fg_rect.zw;\n        float param_96 = length(in.fa_world_pos - _16530.xyz);\n        float4 _16550 = fa_fog_read(param_93, param_94, param_95, param_96, fa_screen_tex, fa_shadow_smp);\n        result = (((result - fa_fog_behind) * _16550.w) + (_16550.xyz * fast::clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (_1277.fa_retro.x > 0.0)\n    {\n        float3 param_97 = result;\n        float3 _16573 = fa_retro_depth(param_97, _1277, gl_FragCoord);\n        result = _16573;\n    }\n    out.fa_frag_color = float4(result, _16620);\n    return out;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _209 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_209 >> 16) & 255), float((_209 >> 8) & 255), float(_209 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _398;\n    if (h <= (-3))\n    {\n        _398 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _398 = h;\n    }\n    return _398;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _412)\n{\n    int param = int(_412.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex)\n{\n    int _421 = fa_morph_header(fa_anim_header, _412);\n    if (_421 < 0)\n    {\n        return;\n    }\n    int param = _421;\n    float4 _430 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _436 = min(int(_430.x), 64);\n    int _440 = int(_430.y);\n    int _445 = max(int(_430.z), 1);\n    int _449 = int(_430.w);\n    int _452 = _449 & 1;\n    int _453 = 1 + _452;\n    int _457 = _453 + ((_449 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _440)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _496;\n    for (int i = 0; i < _436; i++)\n    {\n        int param_1 = (_421 + 1) + (i >> 1);\n        float4 _491 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _496 = _491.xy;\n        }\n        else\n        {\n            _496 = _491.zw;\n        }\n        int _514 = ((int(_496.x) * _440) + int(gl_VertexIndex)) * _457;\n        int param_2 = _514;\n        int param_3 = _445;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _496.y);\n        if (shading)\n        {\n            if (_452 != 0)\n            {\n                int param_4 = _514 + 1;\n                int param_5 = _445;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _496.y);\n            }\n            if ((_449 & 2) != 0)\n            {\n                int param_6 = _514 + _453;\n                int param_7 = _445;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _496.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _573 = tangent;\n    float3 _575 = _573.xyz + dt;\n    tangent.x = _575.x;\n    tangent.y = _575.y;\n    tangent.z = _575.z;\n    bool _589;\n    if (shading)\n    {\n        _589 = int(_412.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _589 = shading;\n    }\n    if (_589)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_449 & 2) != 0)\n        {\n            float4 _605 = tangent;\n            float4 _607 = tangent;\n            float4 _612 = tangent;\n            float3 _614 = _612.xyz * rsqrt(fast::max(dot(_605.xyz, _607.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _614.x;\n            tangent.y = _614.y;\n            tangent.z = _614.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _412, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _102)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * _102.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _247)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _247.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _102, thread uint& gl_InstanceIndex)\n{\n    bool _110 = _102.fa_stereo.x > 0.5;\n    bool _120;\n    if (_110)\n    {\n        _120 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _120 = _110;\n    }\n    float4x4 _122;\n    if (_120)\n    {\n        _122 = _102.fa_view_proj_r;\n    }\n    else\n    {\n        _122 = _102.fa_view_proj;\n    }\n    return _122;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _102)\n{\n    bool _139 = _102.fa_retro.x > 0.0;\n    bool _146;\n    if (_139)\n    {\n        _146 = p.w > 0.0;\n    }\n    else\n    {\n        _146 = _139;\n    }\n    if (_146)\n    {\n        float2 _159 = float2(_102.fa_retro.x * _102.fa_retro.y, _102.fa_retro.x) * 0.5;\n        float4 _160 = p;\n        float _163 = p.w;\n        float _174 = p.w;\n        float2 _175 = (floor(((_160.xy / float2(_163)) * _159) + float2(0.5)) / _159) * _174;\n        p.x = _175.x;\n        p.y = _175.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _102)\n{\n    float2 _187;\n    if (_102.fa_retro.z > 0.5)\n    {\n        _187 = uv * p.w;\n    }\n    else\n    {\n        _187 = uv;\n    }\n    return _187;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _102, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _247, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _646 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _102);\n    float2 _835 = _646.uv;\n    VertexData param_6 = _646;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _247);\n    _835 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _675 = fa_view_proj_eye(_102, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _675;\n    float4 param_7 = _675;\n    float4 _678 = fa_retro_snap(param_7, _102);\n    clip = _678;\n    float2 param_8 = _835;\n    float4 param_9 = _678;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _102);\n    float inside = 1.0;\n    if (_102.fa_stereo.x > 0.5)\n    {\n        float _697 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _865 = clip;\n        inside = _865.w + (_697 * _865.x);\n        _865.x = (0.5 * _865.x) + ((0.5 * _697) * _865.w);\n        clip = _865;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _102 [[buffer(0)]], constant fa_skin& _412 [[buffer(3)]], constant fa_material_vs& _247 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _412, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _102, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _247, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_98",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_216",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_383",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _224 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_224 >> 16) & 255), float((_224 >> 8) & 255), float(_224 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _660;\n    if (h <= (-3))\n    {\n        _660 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _660 = h;\n    }\n    return _660;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _428)\n{\n    int param = int(_428.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _428, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _680 = fa_morph_header(fa_anim_header, _428);\n    if (_680 < 0)\n    {\n        return;\n    }\n    int param = _680;\n    float4 _689 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _695 = min(int(_689.x), 64);\n    int _699 = int(_689.y);\n    int _704 = max(int(_689.z), 1);\n    int _708 = int(_689.w);\n    int _711 = _708 & 1;\n    int _712 = 1 + _711;\n    int _716 = _712 + ((_708 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _699)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _755;\n    for (int i = 0; i < _695; i++)\n    {\n        int param_1 = (_680 + 1) + (i >> 1);\n        float4 _750 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _755 = _750.xy;\n        }\n        else\n        {\n            _755 = _750.zw;\n        }\n        int _773 = ((int(_755.x) * _699) + int(gl_VertexIndex)) * _716;\n        int param_2 = _773;\n        int param_3 = _704;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _755.y);\n        if (shading)\n        {\n            if (_711 != 0)\n            {\n                int param_4 = _773 + 1;\n                int param_5 = _704;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _755.y);\n            }\n            if ((_708 & 2) != 0)\n            {\n                int param_6 = _773 + _712;\n                int param_7 = _704;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _755.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _832 = tangent;\n    float3 _834 = _832.xyz + dt;\n    tangent.x = _834.x;\n    tangent.y = _834.y;\n    tangent.z = _834.z;\n    bool _848;\n    if (shading)\n    {\n        _848 = int(_428.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _848 = shading;\n    }\n    if (_848)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_708 & 2) != 0)\n        {\n            float4 _864 = tangent;\n            float4 _866 = tangent;\n            float4 _871 = tangent;\n            float3 _873 = _871.xyz * rsqrt(fast::max(dot(_864.xyz, _866.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _873.x;\n            tangent.y = _873.y;\n            tangent.z = _873.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _428, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _428, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _394 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _394) & 65535u);\n    return float((weights[i >> 1] >> _394) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _428)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_428.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _441 = int(_428.fa_skin_layout.x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = as_type<float>(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            float4 _574 = float4(total);\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _118)\n{\n    float3 _297 = cross(model[1].xyz, model[2].xyz);\n    float _301 = (dot(model[0].xyz, _297) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_297 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _301, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _301), texcoord0 * _118.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _262)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _262.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _118, thread uint& gl_InstanceIndex)\n{\n    bool _125 = _118.fa_stereo.x > 0.5;\n    bool _135;\n    if (_125)\n    {\n        _135 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _135 = _125;\n    }\n    float4x4 _137;\n    if (_135)\n    {\n        _137 = _118.fa_view_proj_r;\n    }\n    else\n    {\n        _137 = _118.fa_view_proj;\n    }\n    return _137;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _118)\n{\n    bool _154 = _118.fa_retro.x > 0.0;\n    bool _161;\n    if (_154)\n    {\n        _161 = p.w > 0.0;\n    }\n    else\n    {\n        _161 = _154;\n    }\n    if (_161)\n    {\n        float2 _174 = float2(_118.fa_retro.x * _118.fa_retro.y, _118.fa_retro.x) * 0.5;\n        float4 _175 = p;\n        float _178 = p.w;\n        float _189 = p.w;\n        float2 _190 = (floor(((_175.xy / float2(_178)) * _174) + float2(0.5)) / _174) * _189;\n        p.x = _190.x;\n        p.y = _190.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _118)\n{\n    float2 _202;\n    if (_118.fa_retro.z > 0.5)\n    {\n        _202 = uv * p.w;\n    }\n    else\n    {\n        _202 = uv;\n    }\n    return _202;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _118, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _262, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _905 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _118);\n    float2 _1107 = _905.uv;\n    VertexData param_6 = _905;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _262);\n    _1107 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _934 = fa_view_proj_eye(_118, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _934;\n    float4 param_7 = _934;\n    float4 _937 = fa_retro_snap(param_7, _118);\n    clip = _937;\n    float2 param_8 = _1107;\n    float4 param_9 = _937;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _118);\n    float inside = 1.0;\n    if (_118.fa_stereo.x > 0.5)\n    {\n        float _956 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1149 = clip;\n        inside = _1149.w + (_956 * _1149.x);\n        _1149.x = (0.5 * _1149.x) + ((0.5 * _956) * _1149.w);\n        clip = _1149;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _118 [[buffer(0)]], constant fa_skin& _428 [[buffer(3)]], constant fa_material_vs& _262 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _993 = int(in.fa_inst_m0.w);\n    fa_anim_header = _993;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _428, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _993;\n    float4x4 _1073 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _428);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1073;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _118, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _262, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_114",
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
            "inst_name": "_399",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _669, thread float4& gl_FragCoord)\n{\n    float2 _675;\n    if (_669.fa_retro_b.z > 0.5)\n    {\n        _675 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _675 = uv;\n    }\n    return _675;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _219;\n    if (info.x < 0.0)\n    {\n        _219 = (-1.0) - info.x;\n    }\n    else\n    {\n        _219 = info.x;\n    }\n    int _230 = int(_219);\n    int param = _230 + (level0 >> 1);\n    float4 _237 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _242;\n    if ((level0 & 1) == 0)\n    {\n        _242 = _237.xy;\n    }\n    else\n    {\n        _242 = _237.zw;\n    }\n    float2 _261 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _264 = fract(uv);\n    float2 _279 = fast::min(floor((_264 * _261) * float2(0.0078125)), ceil(_261 * float2(0.0078125)) - float2(1.0));\n    int _295 = (int(_242.x) + (int(_279.y) * int(_242.y))) + int(_279.x);\n    int param_1 = (_230 + 8) + (_295 >> 2);\n    float4 _304 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _307 = _295 & 3;\n    float _311;\n    if (_307 == 0)\n    {\n        _311 = _304.x;\n    }\n    else\n    {\n        float _319;\n        if (_307 == 1)\n        {\n            _319 = _304.y;\n        }\n        else\n        {\n            float _327;\n            if (_307 == 2)\n            {\n                _327 = _304.z;\n            }\n            else\n            {\n                _327 = _304.w;\n            }\n            _319 = _327;\n        }\n        _311 = _319;\n    }\n    float _341 = fast::max(_311 - 1.0, 0.0);\n    float _346 = floor(_341 * 0.000244140625);\n    float _351 = _341 - (_346 * 4096.0);\n    float _356 = floor(_351 * 0.015625);\n    float2 _372 = fast::max(floor(info.yz * exp2(-_346)), float2(1.0));\n    return float4((((float2(_351 - (_356 * 64.0), _356) * 136.0) + float2(4.0)) + fast::clamp((_264 * _372) - (fast::min(floor(_279 * exp2(float(level0) - _346)), ceil(_372 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _372 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _429 = dx * info.yz;\n    float2 _434 = dy * info.yz;\n    float _438 = dot(_429, _429);\n    float _442 = dot(_434, _434);\n    float _464 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _474 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_438, _442), fast::max(_438, _442) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _464);\n    float _477 = floor(_474);\n    weight = _474 - _477;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_477);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_477 + 1.0, _464));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _504 = dx * tap.zw;\n    float2 _509 = dy * tap.zw;\n    float _517 = fast::max(length(_504), length(_509)) * side;\n    float _521;\n    if (_517 > 4.0)\n    {\n        _521 = 4.0 / _517;\n    }\n    else\n    {\n        _521 = 1.0;\n    }\n    return float4(_504 * _521, _509 * _521);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _563 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _569 = fast::min(_563, float2(128.0) - _563);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_569.x, _569.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _651 = fa_linear_to_srgb(param);\n        c = _651;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _659 = fa_srgb_to_linear(param_1);\n            c = _659;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _110;\n    if (bool(i.front_facing))\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = fast::normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = fast::normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (bool(i.front_facing))\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _669, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _702 = dfdx(i.uv);\n    float2 _706 = dfdy(i.uv);\n    float4 base_t;\n    if (_669.fa_vt[0].z > 0.5)\n    {\n        float4 param = _669.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _702;\n        float2 param_3 = _706;\n        float param_4 = _669.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _702;\n        float2 param_9 = _706;\n        float4 param_10 = param_5;\n        float param_11 = _669.fa_vt[0].w;\n        float4 _748 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _702;\n        float2 param_13 = _706;\n        float4 param_14 = param_6;\n        float param_15 = _669.fa_vt[0].w;\n        float4 _759 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_748.xy, _748.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_759.xy, _759.zw)), float4(param_7));\n        if (_669.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _669.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_669.fa_env_horizon.w));\n    }\n    float param_19 = _669.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _818 = fa_tex_fix(param_21, param_22);\n    float4 _1929 = base_t;\n    _1929.x = _818.x;\n    _1929.y = _818.y;\n    _1929.z = _818.z;\n    base_t = _1929;\n    float4 _833 = (_1929 * _669.fa_base_color) * i.vertex_color;\n    float3 _1861 = i.world_normal;\n    float2 _1884 = float2(0.0);\n    if (_669.fa_maps.z > 0.5)\n    {\n        float2 _855 = dfdx(i.uv);\n        float2 _859 = dfdy(i.uv);\n        float4 normal_t;\n        if (_669.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _669.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _855;\n            float2 param_26 = _859;\n            float param_27 = _669.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _855;\n            float2 param_32 = _859;\n            float4 param_33 = param_28;\n            float param_34 = _669.fa_vt[1].w;\n            float4 _898 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _855;\n            float2 param_36 = _859;\n            float4 param_37 = param_29;\n            float param_38 = _669.fa_vt[1].w;\n            float4 _909 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_898.xy, _898.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_909.xy, _909.zw)), float4(param_30));\n            if (_669.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _669.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_669.fa_env_horizon.w));\n        }\n        float param_42 = _669.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _968 = fa_tex_fix(param_44, param_45);\n        float3 m = (_968 * 2.0) - float3(1.0);\n        bool _975 = _669.fa_layers_f.w > 0.5;\n        bool _982;\n        if (_975)\n        {\n            _982 = _669.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _982 = _975;\n        }\n        if (_982)\n        {\n            _1884 = m.xy;\n        }\n        else\n        {\n            float3 _991 = m;\n            float2 _993 = _991.xy * _669.fa_maps.x;\n            float3 _1938 = _991;\n            _1938.x = _993.x;\n            _1938.y = _993.y;\n            m = _1938;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1938;\n            _1861 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1007 = dfdx(i.uv);\n    float2 _1011 = dfdy(i.uv);\n    float4 mrt;\n    if (_669.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _669.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1007;\n        float2 param_51 = _1011;\n        float param_52 = _669.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1007;\n        float2 param_57 = _1011;\n        float4 param_58 = param_53;\n        float param_59 = _669.fa_vt[2].w;\n        float4 _1050 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1007;\n        float2 param_61 = _1011;\n        float4 param_62 = param_54;\n        float param_63 = _669.fa_vt[2].w;\n        float4 _1061 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1050.xy, _1050.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1061.xy, _1061.zw)), float4(param_55));\n        if (_669.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _669.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_669.fa_env_horizon.w));\n    }\n    float param_67 = _669.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1119 = fa_tex_fix(param_69, param_70);\n    float4 _1942 = mrt;\n    _1942.x = _1119.x;\n    _1942.y = _1119.y;\n    _1942.z = _1119.z;\n    mrt = _1942;\n    float2 _1145 = dfdx(i.uv);\n    float2 _1149 = dfdy(i.uv);\n    float4 occ_t;\n    if (_669.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _669.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1145;\n        float2 param_74 = _1149;\n        float param_75 = _669.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1145;\n        float2 param_80 = _1149;\n        float4 param_81 = param_76;\n        float param_82 = _669.fa_vt[3].w;\n        float4 _1188 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1145;\n        float2 param_84 = _1149;\n        float4 param_85 = param_77;\n        float param_86 = _669.fa_vt[3].w;\n        float4 _1199 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1188.xy, _1188.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1199.xy, _1199.zw)), float4(param_78));\n        if (_669.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _669.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_669.fa_env_horizon.w));\n    }\n    float param_90 = _669.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1259 = fa_tex_fix(param_92, param_93);\n    float2 _1271 = dfdx(i.uv);\n    float2 _1275 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_669.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _669.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1271;\n        float2 param_97 = _1275;\n        float param_98 = _669.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1271;\n        float2 param_103 = _1275;\n        float4 param_104 = param_99;\n        float param_105 = _669.fa_vt[4].w;\n        float4 _1314 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1271;\n        float2 param_107 = _1275;\n        float4 param_108 = param_100;\n        float param_109 = _669.fa_vt[4].w;\n        float4 _1325 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1314.xy, _1314.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1325.xy, _1325.zw)), float4(param_101));\n        if (_669.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _669.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_669.fa_env_horizon.w));\n    }\n    if (_669.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _669.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1395 = fa_tex_fix(param_115, param_116);\n    float _1866 = _669.fa_layers_a.x;\n    float _1867 = _669.fa_layers_a.y;\n    float _1870 = _669.fa_layers_a.z;\n    float _1869 = _669.fa_layers_b.w;\n    float _1872 = _669.fa_layers_c.x;\n    if (_669.fa_layers_c.z > 0.5)\n    {\n        if (mod(_669.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1866 *= _1259.y;\n            _1867 *= _1259.z;\n            _1869 *= occ_t.w;\n        }\n        if (_669.fa_layers_c.z > 1.5)\n        {\n            _1870 *= mrt.x;\n            _1872 *= mrt.w;\n        }\n    }\n    return Surface{ _833.xyz, _833.w, _1861, fast::clamp(_669.fa_pbr.x * _1119.z, 0.0, 1.0), fast::clamp(_669.fa_pbr.y * _1119.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_669.fa_maps.y * (_1259.x - 1.0)), _669.fa_emissive.xyz + (_669.fa_model_emissive.xyz * _1395), _1866, _1867, _669.fa_layers_b.xyz, _1869, _1870, _669.fa_layers_a.w, _1872, _669.fa_layers_c.y, _669.fa_layers_d.xyz, _669.fa_tr_a.x, _669.fa_tr_a.y, _669.fa_tr_b.xyz, _669.fa_tr_a.z, _669.fa_layers_e.x, _669.fa_layers_e.y, _669.fa_layers_e.z, _669.fa_layers_f.xyz, _669.fa_layers_e.w, _1884 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread Surface& s, texture2d<float> height, sampler height_smp)\n{\n    s.albedo *= mix(0.5, 1.0, height.sample(height_smp, i.uv).x);\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _669 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> height [[texture(5)]], texture2d<float> fa_light_tex [[texture(6)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler height_smp [[sampler(2)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1732 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1732 = -_1732;\n    }\n    float2 param = in.fa_uv;\n    float2 _1563 = fa_retro_uv(param, _669, gl_FragCoord);\n    bool _1571 = _669.fa_stereo_px.x > 0.0;\n    bool _1579;\n    if (_1571)\n    {\n        _1579 = gl_FragCoord.x >= _669.fa_stereo_px.x;\n    }\n    else\n    {\n        _1579 = _1571;\n    }\n    float4 _1580;\n    if (_1579)\n    {\n        _1580 = _669.fa_camera_pos_r;\n    }\n    else\n    {\n        _1580 = _669.fa_camera_pos;\n    }\n    float3 _1593 = fast::normalize(_1580.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1732, in.fa_world_tangent, _1563, in.fa_vertex_color, _1593, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1732, in.fa_world_tangent, _1563, in.fa_vertex_color, _1593, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _669, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, height, height_smp);\n    float3 _1608 = fast::normalize(param_3.normal);\n    float3 _1623 = fast::normalize(float3(dot(in.fa_pre_r0, _1608), dot(in.fa_pre_r1, _1608), dot(in.fa_pre_r2, _1608)));\n    float _1635 = _1623.z;\n    float2 e = _1623.xy / float2((abs(_1623.x) + abs(_1623.y)) + abs(_1635));\n    if (_1635 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1678 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1685;\n    if (_1678)\n    {\n        _1685 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1685 = _1678;\n    }\n    if (_1685)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_669",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 6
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _230 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_230 >> 16) & 255), float((_230 >> 8) & 255), float(_230 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _423;\n    if (h <= (-3))\n    {\n        _423 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _423 = h;\n    }\n    return _423;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _437)\n{\n    int param = int(_437.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _437, thread uint& gl_VertexIndex)\n{\n    int _446 = fa_morph_header(fa_anim_header, _437);\n    if (_446 < 0)\n    {\n        return;\n    }\n    int param = _446;\n    float4 _455 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _461 = min(int(_455.x), 64);\n    int _465 = int(_455.y);\n    int _470 = max(int(_455.z), 1);\n    int _474 = int(_455.w);\n    int _477 = _474 & 1;\n    int _478 = 1 + _477;\n    int _482 = _478 + ((_474 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _465)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _521;\n    for (int i = 0; i < _461; i++)\n    {\n        int param_1 = (_446 + 1) + (i >> 1);\n        float4 _516 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _521 = _516.xy;\n        }\n        else\n        {\n            _521 = _516.zw;\n        }\n        int _539 = ((int(_521.x) * _465) + int(gl_VertexIndex)) * _482;\n        int param_2 = _539;\n        int param_3 = _470;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _521.y);\n        if (shading)\n        {\n            if (_477 != 0)\n            {\n                int param_4 = _539 + 1;\n                int param_5 = _470;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _521.y);\n            }\n            if ((_474 & 2) != 0)\n            {\n                int param_6 = _539 + _478;\n                int param_7 = _470;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _521.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _598 = tangent;\n    float3 _600 = _598.xyz + dt;\n    tangent.x = _600.x;\n    tangent.y = _600.y;\n    tangent.z = _600.z;\n    bool _614;\n    if (shading)\n    {\n        _614 = int(_437.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _614 = shading;\n    }\n    if (_614)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_474 & 2) != 0)\n        {\n            float4 _630 = tangent;\n            float4 _632 = tangent;\n            float4 _637 = tangent;\n            float3 _639 = _637.xyz * rsqrt(fast::max(dot(_630.xyz, _632.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _639.x;\n            tangent.y = _639.y;\n            tangent.z = _639.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _437, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _437, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _124)\n{\n    return _124.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _124)\n{\n    float3 _308 = cross(model[1].xyz, model[2].xyz);\n    float _312 = (dot(model[0].xyz, _308) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_308 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _312, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _312), texcoord0 * _124.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _273)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _273.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _124, thread uint& gl_InstanceIndex)\n{\n    bool _132 = _124.fa_stereo.x > 0.5;\n    bool _142;\n    if (_132)\n    {\n        _142 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _142 = _132;\n    }\n    float4x4 _144;\n    if (_142)\n    {\n        _144 = _124.fa_view_proj_r;\n    }\n    else\n    {\n        _144 = _124.fa_view_proj;\n    }\n    return _144;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _124)\n{\n    bool _160 = _124.fa_retro.x > 0.0;\n    bool _167;\n    if (_160)\n    {\n        _167 = p.w > 0.0;\n    }\n    else\n    {\n        _167 = _160;\n    }\n    if (_167)\n    {\n        float2 _180 = float2(_124.fa_retro.x * _124.fa_retro.y, _124.fa_retro.x) * 0.5;\n        float4 _181 = p;\n        float _184 = p.w;\n        float _195 = p.w;\n        float2 _196 = (floor(((_181.xy / float2(_184)) * _180) + float2(0.5)) / _180) * _195;\n        p.x = _196.x;\n        p.y = _196.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _124)\n{\n    float2 _208;\n    if (_124.fa_retro.z > 0.5)\n    {\n        _208 = uv * p.w;\n    }\n    else\n    {\n        _208 = uv;\n    }\n    return _208;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _666 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _671 = min(int(_666.x), 64);\n    int _675 = int(_666.y);\n    int _680 = max(int(_666.z), 1);\n    int _684 = int(_666.w);\n    int _692 = (1 + (_684 & 1)) + ((_684 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _675)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _723;\n    for (int i = 0; i < _671; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _718 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _723 = _718.xy;\n        }\n        else\n        {\n            _723 = _718.zw;\n        }\n        int param_2 = ((int(_723.x) * _675) + int(gl_VertexIndex)) * _692;\n        int param_3 = _680;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _723.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _437, thread uint& gl_VertexIndex)\n{\n    int _759 = int(_437.fa_skin_info.z);\n    int hp = _759;\n    int _762;\n    if (_759 == (-2))\n    {\n        _762 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _762 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _762;\n    if (_762 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _437);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _437, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _437, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _124, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _273, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _437, thread uint& gl_VertexIndex, constant fa_vel_params& _874, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _878;\n    if (has_prev)\n    {\n        _878 = _874.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _878 = has_prev;\n    }\n    fa_vtime = fa_time_now(_124);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _893 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _124);\n    float3 _1167 = _893.world_pos;\n    float2 _1170 = _893.uv;\n    VertexData param_6 = _893;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _273);\n    _1167 = param_6.world_pos;\n    _1170 = param_6.uv;\n    float4 _907 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _925 = fa_view_proj_eye(_124, gl_InstanceIndex) * _907;\n    float4 clip = _925;\n    float4 param_7 = _925;\n    float4 _931 = fa_retro_snap(param_7, _124);\n    clip = _931;\n    float2 param_8 = _1170;\n    float4 param_9 = _931;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _124);\n    fa_pre_depth = -(_124.fa_light_vp * float4(_1167, 1.0)).z;\n    fa_pre_r0 = float3(_124.fa_light_vp[0].x, _124.fa_light_vp[1].x, _124.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_124.fa_light_vp[0].y, _124.fa_light_vp[1].y, _124.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_124.fa_light_vp[0].z, _124.fa_light_vp[1].z, _124.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_878)\n    {\n        fa_vtime.x = _874.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _437, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _124);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _273);\n        fa_vel_cur = float3((_874.fa_vel_vp * _907).xyw);\n        fa_vel_prev = float3((_874.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _124 [[buffer(0)]], constant fa_vel_params& _874 [[buffer(2)]], constant fa_skin& _437 [[buffer(3)]], constant fa_material_vs& _273 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _437, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _124, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _273, fa_pal_tex, fa_pal_smp, fa_morph_tex, _437, gl_VertexIndex, _874, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_121",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_243",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_409",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_847",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_669",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 6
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_669",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 6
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _253 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_253 >> 16) & 255), float((_253 >> 8) & 255), float(_253 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _909;\n    if (h <= (-3))\n    {\n        _909 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _909 = h;\n    }\n    return _909;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _461)\n{\n    int param = int(_461.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _461, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _929 = fa_morph_header(fa_anim_header, _461);\n    if (_929 < 0)\n    {\n        return;\n    }\n    int param = _929;\n    float4 _938 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _944 = min(int(_938.x), 64);\n    int _948 = int(_938.y);\n    int _953 = max(int(_938.z), 1);\n    int _957 = int(_938.w);\n    int _960 = _957 & 1;\n    int _961 = 1 + _960;\n    int _965 = _961 + ((_957 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _948)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _1004;\n    for (int i = 0; i < _944; i++)\n    {\n        int param_1 = (_929 + 1) + (i >> 1);\n        float4 _999 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1004 = _999.xy;\n        }\n        else\n        {\n            _1004 = _999.zw;\n        }\n        int _1022 = ((int(_1004.x) * _948) + int(gl_VertexIndex)) * _965;\n        int param_2 = _1022;\n        int param_3 = _953;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1004.y);\n        if (shading)\n        {\n            if (_960 != 0)\n            {\n                int param_4 = _1022 + 1;\n                int param_5 = _953;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _1004.y);\n            }\n            if ((_957 & 2) != 0)\n            {\n                int param_6 = _1022 + _961;\n                int param_7 = _953;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _1004.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1081 = tangent;\n    float3 _1083 = _1081.xyz + dt;\n    tangent.x = _1083.x;\n    tangent.y = _1083.y;\n    tangent.z = _1083.z;\n    bool _1097;\n    if (shading)\n    {\n        _1097 = int(_461.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1097 = shading;\n    }\n    if (_1097)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_957 & 2) != 0)\n        {\n            float4 _1113 = tangent;\n            float4 _1115 = tangent;\n            float4 _1120 = tangent;\n            float3 _1122 = _1120.xyz * rsqrt(fast::max(dot(_1113.xyz, _1115.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1122.x;\n            tangent.y = _1122.y;\n            tangent.z = _1122.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _461, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _461, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _427 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _427) & 65535u);\n    return float((weights[i >> 1] >> _427) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _461)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_461.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _473 = int(_461.fa_skin_layout.x);\n    if (_473 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _490 = as_type<float>(weights[i]);\n            int _503 = base + ((int(joints[i]) + ((_490 < 0.0) ? 256 : 0)) * 3);\n            float _506 = abs(_490);\n            int param = _503;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _506);\n            int param_1 = _503 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _506);\n            int param_2 = _503 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _506);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _473)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _557 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_557 == 0.0)\n            {\n                break;\n            }\n            int _568 = base + (param_6 * 3);\n            total += _557;\n            int param_7 = _568;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _557);\n            int param_8 = _568 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _557);\n            int param_9 = _568 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _557);\n        }\n        if ((_473 < 8) && (total > 0.0))\n        {\n            float4 _606 = float4(total);\n            r0 /= _606;\n            r1 /= _606;\n            r2 /= _606;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _148)\n{\n    return _148.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _148)\n{\n    float3 _331 = cross(model[1].xyz, model[2].xyz);\n    float _335 = (dot(model[0].xyz, _331) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_331 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _335, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _335), texcoord0 * _148.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _296)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _296.lift);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _148, thread uint& gl_InstanceIndex)\n{\n    bool _155 = _148.fa_stereo.x > 0.5;\n    bool _165;\n    if (_155)\n    {\n        _165 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _165 = _155;\n    }\n    float4x4 _167;\n    if (_165)\n    {\n        _167 = _148.fa_view_proj_r;\n    }\n    else\n    {\n        _167 = _148.fa_view_proj;\n    }\n    return _167;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _148)\n{\n    bool _183 = _148.fa_retro.x > 0.0;\n    bool _190;\n    if (_183)\n    {\n        _190 = p.w > 0.0;\n    }\n    else\n    {\n        _190 = _183;\n    }\n    if (_190)\n    {\n        float2 _203 = float2(_148.fa_retro.x * _148.fa_retro.y, _148.fa_retro.x) * 0.5;\n        float4 _204 = p;\n        float _207 = p.w;\n        float _218 = p.w;\n        float2 _219 = (floor(((_204.xy / float2(_207)) * _203) + float2(0.5)) / _203) * _218;\n        p.x = _219.x;\n        p.y = _219.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _148)\n{\n    float2 _231;\n    if (_148.fa_retro.z > 0.5)\n    {\n        _231 = uv * p.w;\n    }\n    else\n    {\n        _231 = uv;\n    }\n    return _231;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _461, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_461.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _691 = int(_461.fa_skin_layout.x);\n    if (_691 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _708 = as_type<float>(weights[i]);\n            int _720 = base + ((int(joints[i]) + ((_708 < 0.0) ? 256 : 0)) * 3);\n            float _723 = abs(_708);\n            int param = _720;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _723);\n            int param_1 = _720 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _723);\n            int param_2 = _720 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _723);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _691)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _774 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_774 == 0.0)\n            {\n                break;\n            }\n            int _785 = base + (param_6 * 3);\n            total += _774;\n            int param_7 = _785;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _774);\n            int param_8 = _785 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _774);\n            int param_9 = _785 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _774);\n        }\n        if ((_691 < 8) && (total > 0.0))\n        {\n            float4 _823 = float4(total);\n            r0 /= _823;\n            r1 /= _823;\n            r2 /= _823;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1149 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1154 = min(int(_1149.x), 64);\n    int _1158 = int(_1149.y);\n    int _1163 = max(int(_1149.z), 1);\n    int _1167 = int(_1149.w);\n    int _1175 = (1 + (_1167 & 1)) + ((_1167 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1158)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1206;\n    for (int i = 0; i < _1154; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1201 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1206 = _1201.xy;\n        }\n        else\n        {\n            _1206 = _1201.zw;\n        }\n        int param_2 = ((int(_1206.x) * _1158) + int(gl_VertexIndex)) * _1175;\n        int param_3 = _1163;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1206.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _461, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1242 = int(_461.fa_skin_info.z);\n    int hp = _1242;\n    int _1245;\n    if (_1242 == (-2))\n    {\n        _1245 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1245 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _1245;\n    if (_1245 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _461);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _461, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1549 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _461, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1549) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _461, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _148, thread uint& gl_InstanceIndex, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _296, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _461, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1352, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1356;\n    if (has_prev)\n    {\n        _1356 = _1352.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1356 = has_prev;\n    }\n    fa_vtime = fa_time_now(_148);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1371 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _148);\n    float3 _1669 = _1371.world_pos;\n    float2 _1672 = _1371.uv;\n    VertexData param_6 = _1371;\n    vertex0(param_6, fa_vs_height, fa_vs_height_smp, _296);\n    _1669 = param_6.world_pos;\n    _1672 = param_6.uv;\n    float4 _1385 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1403 = fa_view_proj_eye(_148, gl_InstanceIndex) * _1385;\n    float4 clip = _1403;\n    float4 param_7 = _1403;\n    float4 _1409 = fa_retro_snap(param_7, _148);\n    clip = _1409;\n    float2 param_8 = _1672;\n    float4 param_9 = _1409;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _148);\n    fa_pre_depth = -(_148.fa_light_vp * float4(_1669, 1.0)).z;\n    fa_pre_r0 = float3(_148.fa_light_vp[0].x, _148.fa_light_vp[1].x, _148.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_148.fa_light_vp[0].y, _148.fa_light_vp[1].y, _148.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_148.fa_light_vp[0].z, _148.fa_light_vp[1].z, _148.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1356)\n    {\n        fa_vtime.x = _1352.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _461, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _148);\n        vertex0(param_16, fa_vs_height, fa_vs_height_smp, _296);\n        fa_vel_cur = float3((_1352.fa_vel_vp * _1385).xyw);\n        fa_vel_prev = float3((_1352.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _148 [[buffer(0)]], constant fa_vel_params& _1352 [[buffer(2)]], constant fa_skin& _461 [[buffer(3)]], constant fa_material_vs& _296 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_prev_pal_tex [[texture(1)]], texture2d<float> fa_pal_tex [[texture(2)]], texture2d<float> fa_morph_tex [[texture(3)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1558 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1558;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _461, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1558;\n    float4x4 _1634 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _461);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1634;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _148, gl_InstanceIndex, fa_vs_height, fa_vs_height_smp, _296, fa_pal_tex, fa_pal_smp, _461, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1352, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_145",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_266",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_433",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1325",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_669",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 6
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "msl_sampler_n": 1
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
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 10,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _90 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_90 >> 16) & 255), float((_90 >> 8) & 255), float(_90 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _292;\n    if (h <= (-3))\n    {\n        _292 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _292 = h;\n    }\n    return _292;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _306)\n{\n    int param = int(_306.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _306, thread uint& gl_VertexIndex)\n{\n    int _315 = fa_morph_header(fa_anim_header, _306);\n    if (_315 < 0)\n    {\n        return;\n    }\n    int param = _315;\n    float4 _324 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _330 = min(int(_324.x), 64);\n    int _334 = int(_324.y);\n    int _339 = max(int(_324.z), 1);\n    int _343 = int(_324.w);\n    int _346 = _343 & 1;\n    int _347 = 1 + _346;\n    int _351 = _347 + ((_343 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _334)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _391;\n    for (int i = 0; i < _330; i++)\n    {\n        int param_1 = (_315 + 1) + (i >> 1);\n        float4 _386 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _391 = _386.xy;\n        }\n        else\n        {\n            _391 = _386.zw;\n        }\n        int _409 = ((int(_391.x) * _334) + int(gl_VertexIndex)) * _351;\n        int param_2 = _409;\n        int param_3 = _339;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _391.y);\n        if (shading)\n        {\n            if (_346 != 0)\n            {\n                int param_4 = _409 + 1;\n                int param_5 = _339;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _391.y);\n            }\n            if ((_343 & 2) != 0)\n            {\n                int param_6 = _409 + _347;\n                int param_7 = _339;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _391.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _468 = tangent;\n    float3 _470 = _468.xyz + dt;\n    tangent.x = _470.x;\n    tangent.y = _470.y;\n    tangent.z = _470.z;\n    bool _484;\n    if (shading)\n    {\n        _484 = int(_306.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _484 = shading;\n    }\n    if (_484)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_343 & 2) != 0)\n        {\n            float4 _500 = tangent;\n            float4 _502 = tangent;\n            float4 _507 = tangent;\n            float3 _509 = _507.xyz * rsqrt(fast::max(dot(_500.xyz, _502.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _509.x;\n            tangent.y = _509.y;\n            tangent.z = _509.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _306, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _306, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _225)\n{\n    float3 _169 = cross(model[1].xyz, model[2].xyz);\n    float _173 = (dot(model[0].xyz, _169) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_169 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _173, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _173), texcoord0 * _225.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _131)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _131.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _225 [[buffer(0)]], constant fa_skin& _306 [[buffer(3)]], constant fa_material_vs& _131 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _306, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _225);\n    vertex0(param_9, fa_vs_height, fa_vs_height_smp, _131);\n    out.gl_Position = _225.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_131",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_225",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_306",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_material_vs\n{\n    float lift;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _288 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _288) & 65535u);\n    return float((weights[i >> 1] >> _288) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _322)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_322.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _335 = int(_322.fa_skin_layout.x);\n    if (_335 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _352 = as_type<float>(weights[i]);\n            int _365 = base + ((int(joints[i]) + ((_352 < 0.0) ? 256 : 0)) * 3);\n            float _368 = abs(_352);\n            int param = _365;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _368);\n            int param_1 = _365 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _368);\n            int param_2 = _365 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _368);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _335)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _419 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_419 == 0.0)\n            {\n                break;\n            }\n            int _430 = base + (param_6 * 3);\n            total += _419;\n            int param_7 = _430;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _419);\n            int param_8 = _430 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _419);\n            int param_9 = _430 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _419);\n        }\n        if ((_335 < 8) && (total > 0.0))\n        {\n            float4 _468 = float4(total);\n            r0 /= _468;\n            r1 /= _468;\n            r2 /= _468;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _106 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_106 >> 16) & 255), float((_106 >> 8) & 255), float(_106 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _554;\n    if (h <= (-3))\n    {\n        _554 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _554 = h;\n    }\n    return _554;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _322)\n{\n    int param = int(_322.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _322, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _574 = fa_morph_header(fa_anim_header, _322);\n    if (_574 < 0)\n    {\n        return;\n    }\n    int param = _574;\n    float4 _583 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _589 = min(int(_583.x), 64);\n    int _593 = int(_583.y);\n    int _598 = max(int(_583.z), 1);\n    int _602 = int(_583.w);\n    int _605 = _602 & 1;\n    int _606 = 1 + _605;\n    int _610 = _606 + ((_602 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _593)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _650;\n    for (int i = 0; i < _589; i++)\n    {\n        int param_1 = (_574 + 1) + (i >> 1);\n        float4 _645 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _650 = _645.xy;\n        }\n        else\n        {\n            _650 = _645.zw;\n        }\n        int _668 = ((int(_650.x) * _593) + int(gl_VertexIndex)) * _610;\n        int param_2 = _668;\n        int param_3 = _598;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _650.y);\n        if (shading)\n        {\n            if (_605 != 0)\n            {\n                int param_4 = _668 + 1;\n                int param_5 = _598;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _650.y);\n            }\n            if ((_602 & 2) != 0)\n            {\n                int param_6 = _668 + _606;\n                int param_7 = _598;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _650.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _727 = tangent;\n    float3 _729 = _727.xyz + dt;\n    tangent.x = _729.x;\n    tangent.y = _729.y;\n    tangent.z = _729.z;\n    bool _743;\n    if (shading)\n    {\n        _743 = int(_322.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _743 = shading;\n    }\n    if (_743)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_602 & 2) != 0)\n        {\n            float4 _759 = tangent;\n            float4 _761 = tangent;\n            float4 _766 = tangent;\n            float3 _768 = _766.xyz * rsqrt(fast::max(dot(_759.xyz, _761.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _768.x;\n            tangent.y = _768.y;\n            tangent.z = _768.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _322, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _322, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _240)\n{\n    float3 _184 = cross(model[1].xyz, model[2].xyz);\n    float _188 = (dot(model[0].xyz, _184) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_184 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _188, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _188), texcoord0 * _240.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, texture2d<float> fa_vs_height, sampler fa_vs_height_smp, constant fa_material_vs& _146)\n{\n    v.world_pos.y += (fa_vs_height.sample(fa_vs_height_smp, v.uv, level(0.0)).x * _146.lift);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _240 [[buffer(0)]], constant fa_skin& _322 [[buffer(3)]], constant fa_material_vs& _146 [[buffer(4)]], texture2d<float> fa_vs_height [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_vs_height_smp [[sampler(6)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _797 = int(in.fa_inst_m0.w);\n    fa_anim_header = _797;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = _797;\n    float4x4 _857 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _322);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _322, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _857;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _240);\n    vertex0(param_12, fa_vs_height, fa_vs_height_smp, _146);\n    out.gl_Position = _240.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_146",
            "msl_buffer_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_240",
            "msl_buffer_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_322",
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
